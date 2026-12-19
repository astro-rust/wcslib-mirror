# Tools for the unofficial WCSLIB release history

Branch `mirror-tools` of https://github.com/astro-rust/wcslib-mirror holds everything needed to rebuild and verify the other two branches from the public WCSLIB release archives at https://www.atnf.csiro.au/computing/software/wcs/wcslib-releases/.
WCSLIB is written by Mark Calabretta (ATNF, CSIRO); this mirror is not maintained or endorsed by him.

| File | Content |
| --- | --- |
| `wcslib_mirror.py` | the only script: `fetch`, `dates`, `build`, `rcs`, `verify`, `update` |
| `SHA256SUMS` | SHA-256 of every archive as imported |
| `release-dates.tsv` | commit date of every archive and where it comes from |
| `notice-main.md`, `notice-rcs.md` | the `.github/README.md` added to `main` and to `rcs-history` |
| `verify.log` | output of the last full verification |

Requirements: Python 3.12 or newer (standard library only) and git. The `rcs` command also needs GNU RCS (`rlog`, `co`). Run Python with `-I` and keep the archive directory separate from the scripts. Nothing inside an archive is ever executed.

## How the history was reconstructed

1. **Archives.** The 132 archives listed on the ATNF release page (WCSLIB 1.0 of 1995 to 8.10 of 2026, including betas and one experimental variant) were downloaded unchanged. Their checksums are in `SHA256SUMS`, and every commit message repeats its archive's name, URL and SHA-256.
2. **Dates.** `dates` takes each release date from the archive's own `CHANGES` file (the section for that version, or for the version a beta belongs to). Where that section has no date, the date comes from `CHANGES` of WCSLIB 8.10, otherwise from the newest file modification time inside the archive. The table is kept in `release-dates.tsv` and never recomputed for archives already imported. Commits are dated at 12:00 UTC on the release date, or at the file time.
3. **`main`.** One commit per stable archive, in version order (2.7.0, the earlier archive of 2.7, comes before 2.7), tagged `v<version>`. The tree is the complete archive: every file, the executable bit and symbolic links, plus `.github/README.md`. The subject is `WCSLIB <version>`. The body is the archive's own CHANGES section for that version, verbatim except that the four sections with Latin-1 characters (4.7, 5.19, 7.7, 7.8) are converted to UTF-8. This holds for 118 of the 132 commits. Six carry the section of the version they belong to: 2.7.0 that of 2.7, and the betas 4.5.5a, 4.5.5b, 8.0.a, 8.0.b and 8.3.a that of 4.5.5, 8.0 or 8.3. Eight archives have no section of their own (1.0, 2.8.1, 2.8.2, 3.0-pre, 4.3.1, 4.3.2, 4.3.3, 8.3_pthreads); their commits carry only a note on where the date comes from. Up to 4.3.3 the C, Fortran and PGSBOX parts had separate CHANGES files, and each section is given with its file name. Trailers `Archive:`, `Source:` and `SHA-256:` close the message. The author is `Mark Calabretta <mcalabre@wcslib.invalid>` and the committer `WCSLIB release import <import@wcslib.invalid>`; the reserved `.invalid` domain avoids republishing or inventing an address.
4. **Betas and variants.** 3.0-pre, 4.5.5a, 4.5.5b, 8.0.a, 8.0.b and 8.3.a are side commits on the preceding stable release. 8.3_pthreads, which the ATNF release page describes as experimental POSIX threads code that was not released publicly, is a side commit on 8.3. Each is reachable only through its tag. 5.0 to 5.2, which CHANGES calls beta releases, were published like stable ones and are on `main`.
5. **Writing.** Trees are streamed into `git fast-import` straight from the archives and never pass through a work tree. File names keep their exact case on case-insensitive file systems, where `FORTRAN/` (to 4.2) and `Fortran/` (from 4.3), or `fscan.f` and `fscan.F` (8.3), would otherwise be confused. The same inputs give the same commit ids.
6. **`rcs-history`** (experimental). `rcs` reads the 263 RCS files shipped in the 8.10 archive, takes all 40,914 revisions in date order and groups those with the same login and log message within 10 minutes into 3,075 commits. Tags `rcs/v<version>` mark release check-ins (log messages starting with `WCSLIB <version>`); the rule is in the docstring of `release_tags` and in the branch's notice. Its own notice lists the limits: no renames, no deleted files, and only files with RCS history.

Rebuild from scratch (about 2 minutes for `main`, 6 minutes for `rcs-history`):

```sh
python3 -I wcslib_mirror.py fetch archives/                 # download missing archives, check SHA256SUMS
python3 -I wcslib_mirror.py build archives/ wcslib-mirror/  # main, v* tags, side commits
python3 -I wcslib_mirror.py rcs archives/ wcslib-mirror/    # rcs-history, rcs/v* tags
```

The commit ids then equal those on GitHub.

## How to verify

```sh
python3 -I wcslib_mirror.py verify archives/ wcslib-mirror/
```

For every `v*` tag, `verify` checks the archive against `SHA256SUMS` and unpacks it afresh with the system `tar`. It then compares every path, file mode, symbolic link and file content (SHA-256 of the bytes) with the tagged tree. The only allowed difference is `.github/README.md`, which must equal `notice-main.md`. It also rejects paths that differ only in letter case. For each `rcs/v*` tag it counts the files identical to the release archive, and those identical apart from the RCS locker name in `$Id$`. The result of the last run is `verify.log`: all 132 release tags identical. WCSLIB 2.4 contains one empty directory, `java/classes/FITSWCS/devlp`, which Git cannot store.

## How a new release is added

```sh
python3 -I wcslib_mirror.py update archives/ wcslib-mirror/
```

`update` reads the ATNF listing and downloads new archives, appending their checksums and dates. It then imports them on top of `main` (or as a side commit for a beta) and verifies every tag. Review `git log` and `verify.log`, commit the changed `SHA256SUMS`, `release-dates.tsv` and `verify.log` to `mirror-tools`, and push `main`, `mirror-tools` and the new tag without force. `rcs-history` is rebuilt from scratch with `rcs` from the newest archive (after deleting the local branch and its `rcs/v*` tags) when the author ships new RCS files. It may then change (it is experimental).

Rules: nothing is ever patched. `main` and the `v*` tags are never rewritten once published. The experimental `rcs-history` branch and its `rcs/v*` tags may be rebuilt and replaced when the conversion improves, and are marked experimental for that reason. An archive whose checksum differs from `SHA256SUMS` stops the import. A release older than the newest one on `main` (for example a late point release of an old series) cannot be appended in version order, and fast-import refuses to rewrite `main`; such an archive is added as a side commit by hand. Editing `notice-main.md` changes every commit id on `main`, so the notice text is fixed.

## Checksums recorded elsewhere

- WCSLIB 8.10: Homebrew's formula commit [`da5f08ec`](https://github.com/Homebrew/homebrew-core/commit/da5f08ec4927571092bccdcc69f6e2a66ead5d57) (2026-09-27 05:56 UTC) records `sha256 447ecb7be9b43798f4d7f10855f3f39f826ad550bc9b330ced4736960fc65289`, and the formula still does. The archive served by ATNF (Last-Modified 2026-09-27 06:04:34 GMT) and the one imported here have `b394d3306da9a52410f056136911496e599b5c48f1cff2f221563697077bbd8d`, as does conda-forge's recipe. The earlier file was not available to compare.
