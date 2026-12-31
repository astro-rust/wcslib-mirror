# WCSLIB 8.10 with fixes

This branch (`fixes`) is WCSLIB 8.10 plus the fixes listed below. They were made by the
[astro-rust](https://github.com/astro-rust) project, not by WCSLIB's author, Mark Calabretta, who has not reviewed them.
Unmodified releases are on `main` and at the `v*` tags. The official home of WCSLIB is
<https://www.atnf.csiro.au/computing/software/wcs/>.

`git diff v8.10..fixes` shows every change. Each fix is one commit.

| Files | Fix | Upstream status |
| --- | --- | --- |
| `C/wcshdr.c` | Check the table axis numbers (`PVi_3a`) of `-TAB` axes, skip `PROJPn` parameters there, and reset the struct when `wcstab()` returns an error | not yet reported |
| `C/wcs.c` | Size the work array of `wcssub()` for new axes combined with selection by axis type | not yet reported |
| `C/wcshdr.c` | Let `wcshdo()`, `wcsidx()` and `wcsbdx()` accept a struct trimmed by `wcstrim()` | not yet reported |
| `C/lin.c` | Free the work array of `linp2x()` when a prior distortion returns an error | not yet reported |
| `wcsconfig_tests.h.in` | Compile the test programs on macOS (`_POSIX_C_SOURCE`) | reported 2026-12-19 |
| `configure.ac`, `configure`, `makedefs.in` | Use the archiver of the target when cross-compiling (`AR`) | reported 2026-12-19 |
| `C/GNUmakefile`, `Fortran/GNUmakefile` | Mask addresses of any length when test output is compared | reported 2026-12-19 |
| `C/test/twcs.c` | Compile a test program as C23 | reported 2026-12-19 |
| `C/tab.c` | Reset the work arrays in tabset() on error | not yet reported |
| `C/tab.c` | Require defined values in the index vectors in tabset() | not yet reported |
| `C/tab.c` | Extrapolate below the first index value in tabs2x() | not yet reported |
| `C/tab.c` | Extrapolate above the last index value in tabs2x() | not yet reported |
| `C/tab.c` | Handle intervals of constant coordinate value in tabs2x() | not yet reported |
| `C/tab.c` | Retain the status of each coordinate in tabs2x() | not yet reported |
| `C/tab.c` | Flag coordinates that are not finite in tabx2s() and tabs2x() | not yet reported |
| `C/wcsunits.c` | Fix the offset for ln() to log() in wcsunitse() | not yet reported |
| `C/wcsutrn.l` | Copy long words unchanged in wcsutrne() | not yet reported |
| `C/wcsulex.l` | Limit the length of fractional exponents in wcsulexe() | not yet reported |
| `C/test/tunits.out`, `C/wcsulex.l`, `Fortran/test/tunits.out` | Correct the dimensions of V, F, H, T, G, and Wb in wcsulexe() | not yet reported |
| `C/wcsulex.l` | Read integer exponents as double in wcsulexe() | not yet reported |
| `C/wcsutrn.l` | Translate "ohm" to "Ohm" in wcsutrne() | not yet reported |
| `C/wcsunits.h` | Correct the number of unit types in wcsunits.h | not yet reported |
| `C/spx.c` | Complete two-step spectral conversions when an element is invalid | not yet reported |
| `C/spc.c` | Preserve the status of invalid elements in spcx2s() and spcs2x() | not yet reported |
| `C/spc.c` | Return SPCERR_BAD_SPEC for invalid grism coordinates in spcs2x() | not yet reported |
| `C/spc.c` | Return the status of specx() from spcxpse() | not yet reported |
| `C/spc.c` | Print the algorithm code in error messages of spctype() | not yet reported |
| `C/prj.c` | hpxx2s(): keep a status for each point of a vector in x | not yet reported |
| `C/prj.c` | HPX: apply r0 and the fiducial offset throughout | not yet reported |
| `C/prj.c` | COD: separate the constant of the cone from r0 | not yet reported |
| `C/sph.h` | sph.h: correct which vectors may share storage | not yet reported |
| `C/prj.c` | HPX: choose the southern half-facet from the facet itself | not yet reported |

## How the fixes were checked

- A small standalone program for each fix fails with the 8.10 release and passes with this branch.
- WCSLIB's own C tests (`make check` without PGPLOT and CFITSIO) give the same results before and after.
