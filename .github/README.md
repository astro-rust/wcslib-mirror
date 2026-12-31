# WCSLIB release history (unofficial, read-only)

> This branch, `fixes`, is not a release: it is WCSLIB 8.10 with changes by the astro-rust project. See [FIXES.md](../FIXES.md).

The official home of WCSLIB is https://www.atnf.csiro.au/computing/software/wcs/

WCSLIB is a C library, with Fortran wrappers and the PGSBOX plotting routine, that implements the FITS World Coordinate System (WCS) standard.
It is written by Mark Calabretta, Australia Telescope National Facility (ATNF), CSIRO.
Current releases are licensed under the GNU LGPL, version 3 or later (see `COPYING` and `COPYING.LESSER`). Earlier releases carried other GNU licences (the Library GPL and the GPL, version 2); each tag carries the licence files and notices of its own release.

- **`main`**: one commit per release archive from https://www.atnf.csiro.au/computing/software/wcs/wcslib-releases/, in version order, tagged `v<version>`. Each commit holds the complete unpacked archive; its message gives the release's CHANGES section and the archive's name, URL and SHA-256. Beta and experimental archives are tags on side commits. ATNF states that the 2.1 and 2.2 archives were later reconstructed from the RCS files.
- **`rcs-history`** (experimental): per-change history converted from the RCS files shipped in WCSLIB 8.10, tagged `rcs/v<version>`.
- **`mirror-tools`**: the scripts, checksums and release dates that rebuild and verify everything from the public archives.

Every tag is checked byte for byte, including file modes and symbolic links, against its archive. The only added file is this notice.
Nothing here is ever patched; updates only import new releases.

This repository is not maintained or endorsed by the author.
This is an unofficial mirror on GitHub to make it easier to read and search the code including the code history.
