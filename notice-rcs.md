# WCSLIB RCS-derived history (experimental, unofficial)

This branch is converted from the RCS version files (`RCS/*,v`) that Mark Calabretta ships in the WCSLIB 8.10 release archive since WCSLIB 8.5.
It is not maintained or endorsed by the author; the official home of WCSLIB is https://www.atnf.csiro.au/computing/software/wcs/.
The release archives themselves, verified byte for byte, are on branch `main`.

- 40,914 revisions of 263 files, trunk and branches, from 1995-01-25 to 2026-09-27, become 3,075 commits. Revisions with the same RCS login and the same log message less than 10 minutes apart form one commit; each commit lists its RCS revision numbers.
- Log messages are as recorded. Each commit is dated with the check-in time (UTC) of the newest revision in its group, so other revisions in the group may be a few minutes older. The author is Mark Calabretta with the RCS login he used (`mcalabre` to 2004 and from 2013, `cal103` from 2004 to 2013) in a placeholder address `<login>@wcslib.invalid`.
- A file's content at each commit is its newest revision so far, checked out with `co`, so RCS keywords such as `$Id$` are expanded; `$Header$` shows the RCS file's path inside the archive.
- Tags `rcs/v<version>` mark release check-ins: log messages starting with `WCSLIB <version>` (not `... development branch.`) made before the first such check-in of a higher version. Before 4.4 many check-ins of a release cycle are labelled this way; later releases have one large check-in, sometimes followed by stragglers. The tag goes on the candidate whose tree has the most files identical to the release archive (the latest on ties), or on the latest candidate where there is no archive (2.0, 4.5.5, 8.0). There are 110 tags from 2.0 to 8.10.

Limits:

- Only the 263 files with an RCS file are present. Generated files (`configure`, `html/`, `wcslib.pdf`), test data and files without RCS history are not. Release 8.10 has 1,070 files.
- Renames are not recorded: files appear under their 8.10 names (for example `Fortran/` was `FORTRAN/` before 4.3, and some PGSBOX `*.f` files became `*.F` in 8.3).
- Deleted files are not included: the 17 RCS files of discontinued sources (`,x`) carry no deletion date. File modes come from the RCS files, which are all non-executable.
- RCS branches (`x.y.1.n`) and the trunk are merged into one line in date order.
- A tag therefore reproduces only the files that carry RCS history. Files identical to the release archive: `rcs/v8.10` 262 of 263, `rcs/v8.4` 257 of 258, `rcs/v7.4` 234 of 240, `rcs/v6.4` 234 of 239, `rcs/v5.0` 222 of 228, `rcs/v4.5` 183 of 188, `rcs/v4.3` 144 of 148, `rcs/v4.0` 46 of 84, `rcs/v3.0` 23 of 59. At point releases such as 4.4.3 (33 of 188) most files differ from the archive only in the locker name that `$Id$` shows for a locked file (180 of 188 apart from that). The full table is in `verify.log` on branch `mirror-tools`.
