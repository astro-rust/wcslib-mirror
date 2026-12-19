"""Rebuild and verify the unofficial WCSLIB release-history repository.

Commands (run with ``python3 -I wcslib_mirror.py <command> ...``):

  fetch   ARCHIVES                 download the archives listed in SHA256SUMS that
                                   are missing and check them; report new ones
  dates   ARCHIVES                 derive release-dates.tsv from the archives
  build   ARCHIVES REPO            import every archive onto `main` (tags v<version>)
  rcs     ARCHIVES REPO [VERSION]  convert the RCS files of one archive (default:
                                   the newest) into branch `rcs-history`
  verify  ARCHIVES REPO            compare every tag byte for byte with its archive
  update  ARCHIVES REPO            fetch, add new archives from ATNF, extend
                                   SHA256SUMS and release-dates.tsv, build, verify

ARCHIVES is a directory with the release archives exactly as downloaded from
https://www.atnf.csiro.au/computing/software/wcs/wcslib-releases/. The inputs
that define the result live next to this script: SHA256SUMS (one line per
archive), release-dates.tsv (commit date per archive), notice-main.md and
notice-rcs.md (the `.github/README.md` of the two branches).

Python standard library and git only; `rcs` also needs GNU RCS (rlog, co).
Archives are read as data with tarfile or extracted by tar into a temporary
directory; nothing inside them is executed. Trees are written with
git fast-import, never through a work tree, so file names keep their exact
case on case-insensitive file systems. The same inputs give the same commit
ids. fast-import refuses to move a branch backwards, so an existing history is
never rewritten.
"""

import hashlib
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCE = "https://www.atnf.csiro.au/computing/software/wcs/wcslib-releases/"
AUTHOR = "Mark Calabretta <mcalabre@wcslib.invalid>"
COMMITTER = "WCSLIB release import <import@wcslib.invalid>"
NOTICE_PATH = ".github/README.md"
ARCHIVE_RE = re.compile(r"^wcslib-(.+)\.tar\.(gz|bz2|xz)$")
SIDE_RE = re.compile(r"(?:(?<=\d)[ab]|\.a|\.b|-pre|_pthreads)$")
HEADER_RE = re.compile(r"^(?:WCSLIB|PGSBOX) version (\S+)[^\n(]*(?:\((\d{4})/(\d\d)/(\d\d)\))?")


# ---------------------------------------------------------------- inputs

def version_of(fname):
    m = ARCHIVE_RE.match(fname)
    if not m:
        sys.exit(f"not a WCSLIB archive name: {fname}")
    return m.group(1)


def vkey(v):
    """Sort key: numeric parts, trailing .0 ignored (2.7.0 sorts with 2.7)."""
    parts = [int(p) for p in re.findall(r"\d+", re.sub(r"[ab]$|\.a$|\.b$|-pre$|_pthreads$", "", v))]
    while len(parts) > 2 and parts[-1] == 0:
        parts.pop()
    return parts


def read_sums():
    sums = {}
    for line in (HERE / "SHA256SUMS").read_text().splitlines():
        digest, fname = line.split()
        sums[fname] = digest
    return sums


def write_sums(sums):
    names = sorted(sums, key=lambda n: (vkey(version_of(n)), n))
    (HERE / "SHA256SUMS").write_text("".join(f"{sums[n]}  {n}\n" for n in names))


def read_dates():
    path = HERE / "release-dates.tsv"
    rows = {}
    if path.exists():
        for line in path.read_text().splitlines()[1:]:
            v, date, source = line.split("\t")
            rows[v] = (date, source)
    return rows


def write_dates(rows):
    lines = ["version\tdate\tsource"]
    lines += [f"{v}\t{d}\t{s}" for v, (d, s) in sorted(rows.items(), key=lambda r: (vkey(r[0]), r[0]))]
    (HERE / "release-dates.tsv").write_text("\n".join(lines) + "\n")


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def check_archives(archives, sums):
    for fname, digest in sums.items():
        got = sha256(archives / fname)
        if got != digest:
            sys.exit(f"{fname}: SHA-256 {got} differs from SHA256SUMS {digest}; not importing")


# ---------------------------------------------------------------- archives

class Archive:
    """Regular files and symlinks of one archive, read without extracting."""

    def __init__(self, path):
        self.path = path
        self.files = {}  # relative path -> (git mode, bytes)
        self.empty_dirs = []
        self.newest_mtime = 0
        with tarfile.open(path) as t:
            members = t.getmembers()
            tops = {m.name.lstrip("./").split("/")[0] for m in members}
            if len(tops) != 1:
                sys.exit(f"{path.name}: expected one top-level directory, found {sorted(tops)}")
            byname = {m.name: m for m in members}
            dirs, parents = set(), set()
            for m in members:
                rel = "/".join(m.name.lstrip("./").split("/")[1:]).rstrip("/")
                if not rel:
                    continue
                if any(p in ("", ".", "..") for p in rel.split("/")) or "\n" in rel or '"' in rel:
                    sys.exit(f"{path.name}: unsupported path {m.name!r}")
                if m.isdir():
                    dirs.add(rel)
                    continue
                parents.update("/".join(rel.split("/")[:i]) for i in range(1, rel.count("/") + 1))
                if m.issym():
                    self.files[rel] = ("120000", m.linkname.encode())
                elif m.islnk():
                    target = byname[m.linkname]
                    self.files[rel] = (mode_of(target), t.extractfile(target).read())
                elif m.isreg():
                    self.files[rel] = (mode_of(m), t.extractfile(m).read())
                    self.newest_mtime = max(self.newest_mtime, m.mtime)
                else:
                    sys.exit(f"{path.name}: unsupported member type {m.name!r}")
            self.empty_dirs = sorted(d for d in dirs if d not in parents)

    def changes_files(self):
        names = [p for p in self.files if p.split("/")[-1] == "CHANGES"]
        return sorted(names, key=lambda p: (p.count("/"), p.lower()))


def mode_of(member):
    return "100755" if member.mode & 0o100 else "100644"


def decode(data):
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        return data.decode("latin-1")


def sections(text):
    """Split a CHANGES file into (version, date or None, section text)."""
    out, cur = [], None
    for line in text.splitlines():
        m = HEADER_RE.match(line)
        if m:
            cur = [m.group(1), "-".join(m.group(2, 3, 4)) if m.group(2) else None, [line]]
            out.append(cur)
        elif cur:
            cur[2].append(line)
    return [(v, d, "\n".join(lines).rstrip()) for v, d, lines in out]


def same_version(a, b):
    return vkey(a) == vkey(b) and re.sub(r"\.0$", "", a) == re.sub(r"\.0$", "", b)


def own_sections(archive, v):
    """Sections for version v in the archive's own CHANGES files.

    A beta archive (4.5.5a, 8.0.b, 8.3.a) uses the section of the version it
    is a beta of; the _pthreads variant has no section of its own.
    """
    if v.endswith("_pthreads"):
        return []
    want = re.sub(r"(?<=\d)[ab]$|\.a$|\.b$|-pre$", "", v)
    found = []
    for path in archive.changes_files():
        for sv, sd, text in sections(decode(archive.files[path][1])):
            if same_version(sv, want):
                found.append((path, sd, text))
                break
    return found


# ---------------------------------------------------------------- dates

def derive_date(archive, v, newest_changes):
    for _, sd, _ in own_sections(archive, v):
        if sd:
            return sd, "own-changes"
    for sv, sd, _ in newest_changes[1]:
        if sd and sv == v:
            return sd, f"changes-{newest_changes[0]}"
    stamp = datetime.fromtimestamp(archive.newest_mtime, timezone.utc)
    return stamp.strftime("%Y-%m-%dT%H:%M:%SZ"), "file-mtime"


def newest_changes(archives, sums):
    stable = [version_of(f) for f in sums if not SIDE_RE.search(version_of(f))]
    newest = max(stable, key=vkey)
    fname = next(f for f in sums if version_of(f) == newest)
    a = Archive(archives / fname)
    top = [p for p in a.changes_files() if "/" not in p]
    return newest, sections(decode(a.files[top[0]][1])) if top else []


def cmd_dates(archives, only_missing=False):
    sums = read_sums()
    rows = read_dates() if only_missing else {}
    nc = None
    for fname in sorted(sums):
        v = version_of(fname)
        if v in rows:
            continue
        nc = nc or newest_changes(archives, sums)
        rows[v] = derive_date(Archive(archives / fname), v, nc)
        print(v, *rows[v])
    write_dates(rows)


# ---------------------------------------------------------------- fast-import

class FastImport:
    def __init__(self, repo):
        self.proc = subprocess.Popen(["git", "-C", str(repo), "fast-import", "--quiet", "--done"],
                                     stdin=subprocess.PIPE)
        self.marks = {}  # git blob id -> mark
        self.next = 1

    def write(self, data):
        self.proc.stdin.write(data)

    def blob(self, data):
        oid = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
        if oid not in self.marks:
            self.marks[oid] = self.next
            self.write(b"blob\nmark :%d\ndata %d\n" % (self.next, len(data)) + data + b"\n")
            self.next += 1
        return self.marks[oid]

    def mark(self):
        self.next += 1
        return self.next - 1

    def commit(self, ref, author, committer, when, message, parent, files, deleteall=True):
        """files: {path: (mode, bytes)}. Returns the commit's mark."""
        refs = {path: (mode, self.blob(data)) for path, (mode, data) in sorted(files.items())}
        mark = self.mark()
        msg = message.encode()
        self.write(f"commit {ref}\nmark :{mark}\nauthor {author} {when}\n"
                   f"committer {committer} {when}\n".encode())
        self.write(b"data %d\n" % len(msg) + msg + b"\n")
        if parent:
            self.write(f"from :{parent}\n".encode())
        if deleteall:
            self.write(b"deleteall\n")
        for path, (mode, bm) in refs.items():
            self.write(f"M {mode} :{bm} {path}\n".encode())
        self.write(b"\n")
        return mark

    def tag(self, name, mark):
        self.write(f"reset refs/tags/{name}\nfrom :{mark}\n\n".encode())

    def close(self):
        self.write(b"done\n")
        self.proc.stdin.close()
        if self.proc.wait():
            sys.exit("git fast-import failed (an existing branch would have moved backwards?)")


def git(repo, *args, **kw):
    return subprocess.run(["git", "-C", str(repo), *args], check=True, capture_output=True,
                          text=True, **kw).stdout


def init_repo(repo):
    if not (repo / ".git").exists() and not (repo / "HEAD").exists():
        repo.mkdir(parents=True, exist_ok=True)
        git(repo, "init", "-q", "-b", "main")
    git(repo, "config", "core.ignorecase", "false")


def timestamp(date):
    if "T" in date:
        dt = datetime.strptime(date, "%Y-%m-%dT%H:%M:%SZ")
    else:
        dt = datetime.strptime(date + "T12:00:00", "%Y-%m-%dT%H:%M:%S")
    return f"{int(dt.replace(tzinfo=timezone.utc).timestamp())} +0000"


# ---------------------------------------------------------------- build

def newest_mtime(path):
    with tarfile.open(path) as t:
        return max(m.mtime for m in t.getmembers() if m.isreg())


def release_plan(sums, archives):
    """(main versions in order, {side version: parent version}, {version: file name}).

    Main is in version order; versions that compare equal (2.7.0 and 2.7) are
    ordered by the newest file modification time inside their archives.
    """
    versions = {version_of(f): f for f in sums}
    stable = [v for v in versions if not SIDE_RE.search(v)]
    ties = {v for v in stable if sum(vkey(s) == vkey(v) for s in stable) > 1}
    order = {v: newest_mtime(archives / versions[v]) if v in ties else 0 for v in stable}
    stable.sort(key=lambda v: (vkey(v), order[v]))
    side = {}
    for v in versions:
        if not SIDE_RE.search(v):
            continue
        if v.endswith("_pthreads"):
            base = v[: -len("_pthreads")]
            side[v] = base
        else:
            base = vkey(v)
            side[v] = [s for s in stable if vkey(s) < base][-1]
    return stable, side, versions


def message(v, fname, digest, archive, date_row):
    parts = [f"WCSLIB {v}"]
    found = own_sections(archive, v)
    for path, _, text in found:
        parts.append(text if len(found) == 1 else f"From {path}:\n\n{text}")
    notes = []
    date, source = date_row
    if source.startswith("changes-"):
        notes.append(f"Release date from the CHANGES file of WCSLIB {source[len('changes-'):]}.")
    elif source == "file-mtime":
        notes.append("CHANGES gives no release date for this archive; the date is the newest\n"
                     "file modification time inside the archive.")
    if archive.empty_dirs:
        notes.append("Empty directories in the archive, which Git cannot hold: "
                     + ", ".join(archive.empty_dirs) + ".")
    if notes:
        parts.append("\n".join(notes))
    parts.append(f"Archive: {fname}\nSource: {SOURCE}{fname}\nSHA-256: {digest}")
    return "\n\n".join(parts) + "\n"


def cmd_build(archives, repo):
    sums, dates = read_sums(), read_dates()
    check_archives(archives, sums)
    missing = [version_of(f) for f in sums if version_of(f) not in dates]
    if missing:
        sys.exit(f"release-dates.tsv has no row for {missing}; run `dates` first")
    notice = (HERE / "notice-main.md").read_bytes()
    stable, side, versions = release_plan(sums, archives)
    init_repo(repo)
    fi = FastImport(repo)
    marks, prev = {}, None
    for v in stable + sorted(side, key=lambda s: (vkey(s), s)):
        fname = versions[v]
        a = Archive(archives / fname)
        if any(p == ".github" or p.startswith(".github/") for p in a.files):
            sys.exit(f"{fname} contains .github/, which would clash with the notice")
        files = dict(a.files)
        files[NOTICE_PATH] = ("100644", notice)
        when = timestamp(dates[v][0])
        msg = message(v, fname, sums[fname], a, dates[v])
        if v in side:
            mark = fi.commit(f"refs/tags/v{v}", AUTHOR, COMMITTER, when, msg, marks[side[v]], files)
        else:
            mark = fi.commit("refs/heads/main", AUTHOR, COMMITTER, when, msg, prev, files)
            fi.tag(f"v{v}", mark)
            prev = mark
        marks[v] = mark
        print(f"v{v}\t{dates[v][0]}\t{'side of v' + side[v] if v in side else 'main'}", flush=True)
    fi.close()


# ---------------------------------------------------------------- rcs-history

def rlog(vfile):
    out = subprocess.run(["rlog", str(vfile)], capture_output=True, check=True).stdout
    out = decode(out)
    revs = []
    for block in out.split("----------------------------\n")[1:]:
        lines = block.split("\n")
        rev = re.match(r"revision (\S+)", lines[0]).group(1)
        d = re.match(r"date: (\S+ \S+);\s+author: ([^;]+);", lines[1])
        msg = "\n".join(l for l in lines[2:] if not l.startswith("branches:"))
        msg = msg.split("=" * 77)[0].strip()
        ts = datetime.strptime(d.group(1), "%Y/%m/%d %H:%M:%S").replace(tzinfo=timezone.utc)
        revs.append((ts, rev, d.group(2), msg))
    return revs


RELEASE_RE = re.compile(r"WCSLIB (\d+(?:\.\d+)*)(?=$|[:\s])")


def release_tags(repo, releases, commits):
    """Choose the commit for each tag rcs/v<version>.

    Release check-ins are those whose first log line starts with
    "WCSLIB <version>" (alone, or followed by ":" or text), except
    "WCSLIB <version> development branch.". Before 4.4 the author labelled
    every check-in of a release cycle this way; later releases have one large
    "WCSLIB <version>" check-in, sometimes followed by stragglers. Candidates
    for a version are its release check-ins made before the first release
    check-in of any higher version. Of these, the tag marks the one whose tree
    has the most files identical to the release archive (tag v<version> on
    main; the latest on ties); without a release archive, the latest one.
    """
    first_of = {}
    for k, v in releases:
        first_of.setdefault(v, k)
    cands = {}
    for k, v in releases:
        later = [first_of[w] for w in first_of if vkey(w) > vkey(v)]
        if not later or k < min(later):
            cands.setdefault(v, []).append(commits[k])
    have = set(git(repo, "tag", "-l", "v*").split())
    best = {}
    for v, shas in cands.items():
        if f"v{v}" not in have:
            best[v] = shas[-1]
            continue
        rel = tree(repo, f"v{v}")
        score = lambda sha: sum(1 for p, (_, oid) in tree(repo, sha).items()
                                if p != NOTICE_PATH and p in rel and rel[p][1] == oid)
        best[v] = max(reversed(shas), key=score)
    return best


def cmd_rcs(archives, repo, version=None):
    if not shutil.which("rlog") or not shutil.which("co"):
        sys.exit("GNU RCS (rlog, co) is needed for the rcs command")
    sums = read_sums()
    stable, _, versions = release_plan(sums, archives)
    version = version or stable[-1]
    fname = versions[version]
    if sha256(archives / fname) != sums[fname]:
        sys.exit(f"{fname}: checksum mismatch")
    notice = (HERE / "notice-rcs.md").read_bytes()
    with tempfile.TemporaryDirectory() as tmp:
        with tarfile.open(archives / fname) as t:
            t.extractall(tmp, filter="data")
        (src,) = list(Path(tmp).iterdir())
        items = []
        for vf in sorted(src.rglob("*,v")):
            rel = (vf.relative_to(src).parent.parent / vf.name[:-2]).as_posix()
            mode = "100755" if vf.stat().st_mode & 0o100 else "100644"
            for ts, rev, author, msg in rlog(vf):
                items.append((ts, rel, rev, author, msg, vf, mode))
        items.sort(key=lambda x: (x[0], x[1], x[2]))
        nfiles = len({it[1] for it in items})

        # co expands $Header$ and $Source$ with the absolute path of the RCS file.
        # Strip the temporary directory so they read "C/flexed/RCS/wcspih.c,v".
        prefixes = sorted({f"{d}/".encode() for d in (str(src), os.path.realpath(src),
                                                       "/private" + str(src))}, key=len, reverse=True)

        def checkout(it):
            data = subprocess.run(["co", "-q", "-p", f"-r{it[2]}", str(it[5])],
                                  capture_output=True, check=True).stdout
            for prefix in prefixes:
                data = data.replace(prefix, b"")
            if tmp.encode() in data or os.path.realpath(tmp).encode() in data:
                sys.exit(f"temporary path left in {it[1]} {it[2]}")
            return data

        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(8) as ex:
            blobs = list(ex.map(checkout, items))

    groups, cur = [], None
    for it, blob in zip(items, blobs):
        ts, path, rev, author, msg, _, mode = it
        if cur and cur["author"] == author and cur["msg"] == msg and (ts - cur["last"]).total_seconds() < 600:
            cur["files"][path] = (mode, blob)
            cur["revs"].append((path, rev))
            cur["last"] = ts
        else:
            cur = {"author": author, "msg": msg, "last": ts, "files": {path: (mode, blob)},
                   "revs": [(path, rev)]}
            groups.append(cur)

    init_repo(repo)
    fi = FastImport(repo)
    ref = "refs/heads/rcs-history"
    first = timestamp(items[0][0].strftime("%Y-%m-%dT%H:%M:%SZ"))
    root_msg = ("Add notice for the RCS-derived history\n\n"
                f"Converted from the RCS files in {fname}\nSource: {SOURCE}{fname}\n"
                f"SHA-256: {sums[fname]}\n")
    prev = fi.commit(ref, COMMITTER, COMMITTER, first, root_msg, None,
                     {NOTICE_PATH: ("100644", notice)})
    if subprocess.run(["git", "-C", str(repo), "rev-parse", "-q", "--verify", ref],
                      capture_output=True).returncode == 0:
        sys.exit(f"{ref} exists; rcs-history is rebuilt from scratch, delete it and its rcs/v* tags first")
    releases = []  # (group index, version)
    for k, g in enumerate(groups):
        when = timestamp(g["last"].strftime("%Y-%m-%dT%H:%M:%SZ"))
        who = f"Mark Calabretta <{g['author']}@wcslib.invalid>"
        revs = "\n".join(f"  {p} {r}" for p, r in sorted(g["revs"]))
        msg = (g["msg"] or "(empty RCS log message)") + f"\n\nRCS revisions:\n{revs}\n"
        prev = fi.commit(ref, who, COMMITTER, when, msg, prev, g["files"], deleteall=False)
        first = g["msg"].split("\n")[0]
        m = RELEASE_RE.match(first)
        if m and "development branch" not in first.lower():
            releases.append((k, m.group(1)))
    fi.close()
    commits = git(repo, "rev-list", "--reverse", ref).split()[1:]  # skip the notice commit
    best = release_tags(repo, releases, commits)
    for v, sha in best.items():
        git(repo, "update-ref", f"refs/tags/rcs/v{v}", sha)
    print(f"files={nfiles} revisions={len(items)} commits={len(groups)} "
          f"first={items[0][0]:%Y-%m-%d} last={items[-1][0]:%Y-%m-%d} release-tags={len(best)}")
    for v in sorted(best, key=vkey):
        print(f"rcs/v{v} {best[v][:12]}")


# ---------------------------------------------------------------- verify

def tree(repo, rev):
    out = subprocess.run(["git", "-C", str(repo), "ls-tree", "-r", "-z", "--full-tree", rev],
                         capture_output=True, check=True).stdout
    entries = {}
    for rec in out.split(b"\0"):
        if rec:
            meta, path = rec.split(b"\t", 1)
            mode, _, oid = meta.decode().split()
            entries[path.decode("utf-8", "surrogateescape")] = (mode, oid)
    return entries


class Blobs:
    def __init__(self, repo):
        self.proc = subprocess.Popen(["git", "-C", str(repo), "cat-file", "--batch"],
                                     stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        self.cache = {}

    def data(self, oid):
        self.proc.stdin.write(oid.encode() + b"\n")
        self.proc.stdin.flush()
        size = int(self.proc.stdout.readline().split()[2])
        data = self.proc.stdout.read(size)
        self.proc.stdout.read(1)
        return data

    def sha256(self, oid):
        if oid not in self.cache:
            self.cache[oid] = hashlib.sha256(self.data(oid)).hexdigest()
        return self.cache[oid]


# An RCS keyword expanded from a locked working file names the locker:
# "$Id: cel.c,v 4.4.1.1 2009/08/10 08:52:49 cal103 Exp cal103 $".
LOCKER_RE = re.compile(rb"(\$(?:Id|Header): [^$\n]* Exp) [A-Za-z0-9_]+ \$")


def without_locker(data):
    return LOCKER_RE.sub(rb"\1 $", data)


def unpack_with_tar(archive, dest):
    """Independent of the build: extract with the system tar, walk the files."""
    subprocess.run(["tar", "-xf", str(archive), "-C", str(dest)], check=True)
    (top,) = list(dest.iterdir())
    files, empty = {}, []
    for root, dirs, names in os.walk(top):
        for d in list(dirs):
            p = Path(root) / d
            if p.is_symlink():
                names.append(d)
                dirs.remove(d)
        if not dirs and not names:
            empty.append(Path(root).relative_to(top).as_posix())
        for n in names:
            p = Path(root) / n
            rel = p.relative_to(top).as_posix()
            if p.is_symlink():
                files[rel] = ("120000", hashlib.sha256(os.readlink(p).encode()).hexdigest())
            else:
                mode = "100755" if p.stat().st_mode & 0o100 else "100644"
                files[rel] = (mode, sha256(p))
    return files, empty


def case_clashes(paths):
    seen = {}
    for p in paths:
        parts = p.split("/")
        for i in range(1, len(parts) + 1):
            prefix = "/".join(parts[:i])
            other = seen.setdefault(prefix.lower(), prefix)
            if other != prefix:
                return f"{other} / {prefix}"
    return None


def cmd_verify(archives, repo):
    sums = read_sums()
    check_archives(archives, sums)
    notice = (HERE / "notice-main.md").read_bytes()
    notice_oid = hashlib.sha1(b"blob %d\0" % len(notice) + notice).hexdigest()
    _, side, versions = release_plan(sums, archives)
    blobs = Blobs(repo)
    ok = bad = 0
    for v, fname in sorted(versions.items(), key=lambda r: (vkey(r[0]), r[0])):
        t = tree(repo, f"v{v}")
        problems = []
        if t.pop(NOTICE_PATH, (None, None))[1] != notice_oid:
            problems.append("notice missing or changed")
        extra = [p for p in t if p.startswith(".github/")]
        if extra:
            problems.append(f"unexpected {extra}")
        with tempfile.TemporaryDirectory() as tmp:
            files, empty = unpack_with_tar(archives / fname, Path(tmp))
        for p in sorted(set(files) | set(t)):
            if p not in t:
                problems.append(f"missing {p}")
            elif p not in files:
                problems.append(f"extra {p}")
            elif files[p][0] != t[p][0]:
                problems.append(f"mode {p} {files[p][0]} != {t[p][0]}")
            elif files[p][1] != blobs.sha256(t[p][1]):
                problems.append(f"content {p}")
        clash = case_clashes(list(t) + [NOTICE_PATH])
        if clash:
            problems.append(f"case clash {clash}")
        note = f" (empty directories not representable in Git: {', '.join(empty)})" if empty else ""
        if problems:
            bad += 1
            print(f"DIFF v{v}: {'; '.join(problems[:5])}")
        else:
            ok += 1
            print(f"OK   v{v}: {len(files)} files identical{note}")
    print(f"release tags: {ok} identical, {bad} different, {ok + bad} total")

    rcs_tags = git(repo, "tag", "-l", "rcs/v*").split()
    if rcs_tags:
        rcs_notice = (HERE / "notice-rcs.md").read_bytes()
        rcs_oid = hashlib.sha1(b"blob %d\0" % len(rcs_notice) + rcs_notice).hexdigest()
        print("rcs tags: files identical to the release archive [also identical apart from the RCS locker\n"
              "name in $Id$] / files in the tag / files in the archive")
        for tag in sorted(rcs_tags, key=lambda s: vkey(s[5:])):
            v = tag[len("rcs/v"):]
            t = tree(repo, tag)
            if t.pop(NOTICE_PATH, (None, None))[1] != rcs_oid:
                print(f"{tag}: notice missing or changed")
            clash = case_clashes(list(t))
            if v not in versions:
                print(f"{tag}: {len(t)} files, no release archive {v}" + (f", case clash {clash}" if clash else ""))
                continue
            rel = tree(repo, f"v{v}")
            rel.pop(NOTICE_PATH, None)
            same = sum(1 for p, (_, oid) in t.items() if p in rel and rel[p][1] == oid)
            near = sum(1 for p, (_, oid) in t.items() if p in rel and rel[p][1] != oid
                       and without_locker(blobs.data(oid)) == without_locker(blobs.data(rel[p][1])))
            print(f"{tag}: {same} [{same + near}] / {len(t)} of {len(rel)}"
                  + (f", case clash {clash}" if clash else ""))
    return bad == 0


# ---------------------------------------------------------------- update

def download(name, dest):
    part = dest / (name + ".partial")
    with urllib.request.urlopen(SOURCE + name, timeout=300) as r, open(part, "wb") as f:
        shutil.copyfileobj(r, f)
    return part


def cmd_fetch(archives, add_new=False):
    """Download archives that are missing locally; return the names of new ones."""
    archives.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(SOURCE, timeout=60) as r:
        listing = r.read().decode("latin-1")
    names = sorted(set(re.findall(r'href="(?:\./)?(wcslib-[^"/]+\.tar\.(?:gz|bz2|xz))"', listing)))
    sums = read_sums()
    gone = [n for n in sums if n not in names]
    if gone:
        print("no longer listed at ATNF (kept):", " ".join(gone))
    for n in sums:
        if not (archives / n).exists():
            part = download(n, archives)
            got = sha256(part)
            if got != sums[n]:
                sys.exit(f"{n}: downloaded SHA-256 {got} differs from SHA256SUMS {sums[n]}; "
                         f"kept as {part.name}, nothing imported")
            part.rename(archives / n)
            print("downloaded", n)
    new = [n for n in names if n not in sums]
    for n in new:
        print("new archive at ATNF:", n)
        if add_new:
            part = download(n, archives)
            sums[n] = sha256(part)
            part.rename(archives / n)
            print("downloaded", n, sums[n])
    if add_new and new:
        write_sums(sums)
    return new


def cmd_update(archives, repo):
    new = cmd_fetch(archives, add_new=True)
    if not new:
        print("no new archives")
        return
    cmd_dates(archives, only_missing=True)
    cmd_build(archives, repo)
    if not cmd_verify(archives, repo):
        sys.exit("verification failed")


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in ("fetch", "dates", "build", "rcs", "verify", "update"):
        sys.exit(__doc__)
    cmd, archives = sys.argv[1], Path(sys.argv[2]).resolve()
    repo = Path(sys.argv[3]).resolve() if len(sys.argv) > 3 else None
    if cmd == "fetch":
        cmd_fetch(archives)
    elif cmd == "dates":
        cmd_dates(archives)
    elif cmd == "build":
        cmd_build(archives, repo)
    elif cmd == "rcs":
        cmd_rcs(archives, repo, sys.argv[4] if len(sys.argv) > 4 else None)
    elif cmd == "verify":
        sys.exit(0 if cmd_verify(archives, repo) else 1)
    elif cmd == "update":
        cmd_update(archives, repo)


if __name__ == "__main__":
    main()
