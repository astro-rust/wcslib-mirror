# WCSLIB 8.10 with fixes

This branch (`fixes`) is WCSLIB 8.10 plus the fixes listed below. They were made by the
[astro-rust](https://github.com/astro-rust) project, not by WCSLIB's author, Mark Calabretta, who has not reviewed them.
Unmodified releases are on `main` and at the `v*` tags. The official home of WCSLIB is
<https://www.atnf.csiro.au/computing/software/wcs/>.

`git diff v8.10..fixes` shows every change. Each fix is one commit. The files named in the table
carry these modifications as of the dates given there, the dates of the commits.

| Date | Files | Fix | Upstream status |
| --- | --- | --- | --- |
| 2027-01-01 | `C/wcshdr.c` | Check the table axis numbers (`PVi_3a`) of `-TAB` axes, skip `PROJPn` parameters there, and reset the struct when `wcstab()` returns an error | not yet reported |
| 2027-01-01 | `C/wcs.c` | Size the work array of `wcssub()` for new axes combined with selection by axis type | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | Let `wcshdo()`, `wcsidx()` and `wcsbdx()` accept a struct trimmed by `wcstrim()` | not yet reported |
| 2027-01-01 | `C/lin.c` | Free the work array of `linp2x()` when a prior distortion returns an error | not yet reported |
| 2027-01-01 | `wcsconfig_tests.h.in` | Compile the test programs on macOS (`_POSIX_C_SOURCE`) | reported 2026-12-19 |
| 2027-01-01 | `configure.ac`, `configure`, `makedefs.in` | Use the archiver of the target when cross-compiling (`AR`) | reported 2026-12-19 |
| 2027-01-01 | `C/GNUmakefile`, `Fortran/GNUmakefile` | Mask addresses of any length when test output is compared | reported 2026-12-19 |
| 2027-01-01 | `C/test/twcs.c` | Compile a test program as C23 | reported 2026-12-19 |
| 2027-01-01 | `C/tab.c` | Reset the work arrays in tabset() on error | not yet reported |
| 2027-01-01 | `C/tab.c` | Require defined values in the index vectors in tabset() | not yet reported |
| 2027-01-01 | `C/tab.c` | Extrapolate below the first index value in tabs2x() | not yet reported |
| 2027-01-01 | `C/tab.c` | Extrapolate above the last index value in tabs2x() | not yet reported |
| 2027-01-01 | `C/tab.c` | Handle intervals of constant coordinate value in tabs2x() | not yet reported |
| 2027-01-01 | `C/tab.c` | Retain the status of each coordinate in tabs2x() | not yet reported |
| 2027-01-01 | `C/tab.c` | Flag coordinates that are not finite in tabx2s() and tabs2x() | not yet reported |
| 2027-01-01 | `C/wcsunits.c` | Fix the offset for ln() to log() in wcsunitse() | not yet reported |
| 2027-01-01 | `C/wcsutrn.l` | Copy long words unchanged in wcsutrne() | not yet reported |
| 2027-01-01 | `C/wcsulex.l` | Limit the length of fractional exponents in wcsulexe() | not yet reported |
| 2027-01-01 | `C/test/tunits.out`, `C/wcsulex.l`, `Fortran/test/tunits.out` | Correct the dimensions of V, F, H, T, G, and Wb in wcsulexe() | not yet reported |
| 2027-01-01 | `C/wcsulex.l` | Read integer exponents as double in wcsulexe() | not yet reported |
| 2027-01-01 | `C/wcsutrn.l` | Translate "ohm" to "Ohm" in wcsutrne() | not yet reported |
| 2027-01-01 | `C/wcsunits.h` | Correct the number of unit types in wcsunits.h | not yet reported |
| 2027-01-01 | `C/spx.c` | Complete two-step spectral conversions when an element is invalid | not yet reported |
| 2027-01-01 | `C/spc.c` | Preserve the status of invalid elements in spcx2s() and spcs2x() | not yet reported |
| 2027-01-01 | `C/spc.c` | Return SPCERR_BAD_SPEC for invalid grism coordinates in spcs2x() | not yet reported |
| 2027-01-01 | `C/spc.c` | Return the status of specx() from spcxpse() | not yet reported |
| 2027-01-01 | `C/spc.c` | Print the algorithm code in error messages of spctype() | not yet reported |
| 2027-01-01 | `C/prj.c` | hpxx2s(): keep a status for each point of a vector in x | not yet reported |
| 2027-01-01 | `C/prj.c` | HPX: apply r0 and the fiducial offset throughout | not yet reported |
| 2027-01-01 | `C/prj.c` | COD: separate the constant of the cone from r0 | not yet reported |
| 2027-01-01 | `C/sph.h` | sph.h: correct which vectors may share storage | not yet reported |
| 2027-01-01 | `C/prj.c` | HPX: choose the southern half-facet from the facet itself | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l` | Read JDREF in wcspih() and wcsbth() | not yet reported |
| 2027-01-01 | `C/wcs.c`, `C/wcs.h` | Convert CRDERia and CSYERia with the units of the axis in wcsset() | not yet reported |
| 2027-01-01 | `C/lin.c` | Release the matrices of an earlier linset() when a struct is set up again | not yet reported |
| 2027-01-01 | `C/wcs.c` | Reset the celestial axis types in wcsset() | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(), obsfix(), unitfix(): pass messages as an argument of "%s" | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): keep long messages within the buffer | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | obsfix(): keep long messages within the buffer | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): do not reuse the time of the preceding date | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): require an MJD in the range of calendar dates | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | obsfix(): return an error for Cartesian coordinates at the geocentre | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | cylfix(): return an error for more than 15 axes | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | wcsfixi(): restore the last error | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | wcspcx(): permute only the axis numbers of PVi_ma and PSi_ma that exist | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | wcspcx(): permute wtbarr::i as an axis number counted from 1 | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | wcspcx(): accept a struct trimmed by wcstrim() | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | unitfix(): report only the units that changed | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcstab(): set wtbarr::i to the image axis number | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | cylfix(): switch off bounds checking of the corners | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsmix(): keep the error messages of the native pole search | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcssptr(): scale CDi_ja | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsccs(): update PVi_3a and PVi_4a of the longitude axis | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsccs(): translate NCP and GLS before changing the reference point | not yet reported |
| 2027-01-01 | `C/wcs.c` | Check the spectral type before using its units in wcsset() | not yet reported |
| 2027-01-01 | `C/wcs.c` | Keep -LOG and -TAB when wcsset() translates an AIPS spectral type | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): return at once if wcsinit() fails | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): free the bookkeeping arrays on early return | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l` | wcspih(), wcsbth(): terminate the header only if keyrecords were removed | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write a proper keycomment for PVi_0a of the longitude axis | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): limit the length of strings with doubled quotes | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write OBSGEO-H | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): correct the unit in the keycomment of RESTWAV | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write AP_ORDER and BP_ORDER only with an inverse polynomial | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l` | wcspih(), wcsbth(), fitshdr(): end a string at the end of its keyrecord | not yet reported |
| 2027-01-01 | `C/wcspih.l` | Assign keywords without alternate code to the primary in wcspih() | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | Count inherited PVi_ma and PSi_ma keywords in wcsbth() | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | Allow for more than 255 PVi_ma or PSi_ma keywords in wcsbth() | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | Find the primary pixel list representation in wcsbth_colax() | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | Size the column arrays for all keywords in wcsbth() | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | Check column numbers before column selection in wcsbth() | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): limit the length of the WATi_m distortion type | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): check the control parameters of WATi_m | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): check the PROJPn parameters of WATi_m | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): read the WATi_m coefficients that follow a zero | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): keep trailing blanks of WATi_m strings | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): translate SIP, DSS, and WATi_m only if a keyvalue is valid | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): provide the two axes that SIP and DSS need | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): allow WATi_m in a header with SIP or DSS keywords | not yet reported |
| 2027-01-01 | `C/dis.c` | disset(): correct the arguments of two error messages | not yet reported |
| 2027-01-01 | `C/dis.c` | disset(): check the numbers in AXIS.jhat, OFFSET.jhat, and SCALE.jhat | not yet reported |
| 2027-01-01 | `C/dis.c` | disset(): reject record fields without a parameter number | not yet reported |
| 2027-01-01 | `C/dis.c` | disset(): check the numbers in Polynomial records | not yet reported |
| 2027-01-01 | `C/dis.c` | disp2x(): evaluate negative and fractional powers of a Polynomial | not yet reported |
| 2027-01-01 | `C/dis.c` | disp2x(): evaluate a Polynomial if one of its variables is zero | not yet reported |
| 2027-01-01 | `C/dis.c` | disp2x(), disx2p(): define the second variable of one-dimensional TPD | not yet reported |
| 2027-01-01 | `C/dis.c`, `C/lin.c` | diswarp(), linwarp(): sample ranges of zero length and single axes | not yet reported |
| 2027-01-01 | `C/lin.c` | linwarp(): allow a null pointer for nsamp | not yet reported |
| 2027-01-01 | `C/test/twcssub.out`, `C/wcs.c` | wcssub(): check the axis map of distortions | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): use the celestial axes in the translation of TPV | not yet reported |
| 2027-01-01 | `C/wcs.c`, `C/wcshdr.c` | wcsset(): apply the default value of PVi_1 for TPV | not yet reported |
| 2027-01-01 | `C/dis.c` | disset(): allow SIP without an inverse polynomial | not yet reported |
| 2027-01-01 | `C/test/twcssub.out`, `C/wcs.c` | wcssub(): allow a distortion that is not present on all axes | not yet reported |
| 2027-01-01 | `C/test/twcssub.out`, `C/wcs.c` | wcssub(): initialize wcserr if the destination has flag == -1 | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): require the distortion of TNX and ZPX | withdrawn 2027-01-01, see "accept TNX and ZPX without a distortion again" |
| 2027-01-01 | `C/lin.c` | matinv(): detect linearly dependent rows | not yet reported |
| 2027-01-01 | `C/dis.c` | dishdo(): skip axes without distortion | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write a TPV distortion on non-celestial axes as TPD | not yet reported |
| 2027-01-01 | `C/wcsutrn.l` | Preserve blanks that denote multiplication in wcsutrne() | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l`, `C/wcsulex.l`, `C/wcsutrn.l` | Use 8-bit scanners for units and headers | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsmix(): restore the world coordinate after the search at a native pole | not yet reported |
| 2027-01-01 | `C/prj.c` | pcox2s(): solve the central meridian directly | not yet reported |
| 2027-01-01 | `C/prj.c` | prjset(): name the projection in messages for missing parameters | not yet reported |
| 2027-01-01 | `C/prj.c` | Quad-cubes: keep y for each point of a vector in x | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): accept any division of MJDREF into two parts | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): return at once if wcsinit() fails | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): ignore WATi_000 | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): reject CD00i00j and PC00i00j with an axis number of zero | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): free the message for an invalid CUNITia | not yet reported |
| 2027-01-01 | `C/prj.c` | cypx2s(): reject points beyond the image of the sphere | not yet reported |
| 2027-01-01 | `C/prj.c` | prj.c: allow for rounding at the poles in deprojections | not yet reported |
| 2027-01-01 | `C/prj.c` | hpxset(): find the parity of H and K without an integer cast | not yet reported |
| 2027-01-01 | `C/prj.c` | COO: treat both poles alike for either sign of sigma | not yet reported |
| 2027-01-01 | `C/prj.c` | cooset(): reject standard parallels at or beyond a pole | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): discard keywords that only resemble ijPCna or ijCDna | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): reject malformed records of DPja and DQia | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l` | wcspih(), wcsbth(): reject only the keyrecord that has a blank keyvalue | not yet reported |
| 2027-01-01 | `C/fitshdr.l` | fitshdr(): accept a null keyvalue without a keycomment | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): discard ijPCna and ijCDna with j = 0 | not yet reported |
| 2027-01-01 | `C/fitshdr.l` | fitshdr(): allow an error or a unit at the end of a keyrecord | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write zero coefficients of a Polynomial distortion | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): use the requested precision for Polynomial distortions | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsccs(): recognize a reference point at a pole of the new system | not yet reported |
| 2027-01-01 | `C/cel.c` | celset(): keep the precision with a fiducial point near a celestial pole | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcssptr(): ignore VELREF for a translation to VELO | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): use the order of each axis for the half cross terms of WATi_m | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write PVi_1 = 0 for a CQDISi = 'TPV' distortion without that term | not yet reported |
| 2027-01-01 | `C/dis.c` | disx2p(): return an error if the iteration diverges to infinity or NaN | not yet reported |
| 2027-01-01 | `C/dis.c` | disp2x(): return an error for a power in a Polynomial that is undefined | not yet reported |
| 2027-01-01 | `C/lin.c` | matinv(): detect rows that are linearly dependent within rounding error | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write TPU, and SIP combined with TPV or another sequent distortion, as TPD | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): check the offset and scale of both variables of TPV on any axes | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | cylfix(): keep the sky position of every pixel | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): reject invalid times | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): do not change MJDREF without a report | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): carry a time that rounds to 24h over to the next day | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): free the errors of the celestial and spectral structs | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): free the previous error before spctype() discards it | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcstab(): check the range of PVi_1a, PVi_2a and PVi_3a | not yet reported |
| 2027-01-01 | `C/dis.c` | dpkeyi(): limit the value to the range of int | not yet reported |
| 2027-01-01 | `C/tab.c` | tabset(): allow for half an index interval in the extrema for M = 1 | not yet reported |
| 2027-01-01 | `C/test/tfitshdr.out`, `C/wcsutil.c` | wcspih(), wcsbth(), fitshdr(): read exponents with the letter D | not yet reported |
| 2027-01-01 | `C/wcsutil.c` | wcsutil_str2double2(): split negative numbers and negative exponents | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): ignore an incomplete DSS plate solution | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcshdr.c`, `C/wcshdr.h`, `C/wcspih.l`, `Fortran/wcshdr.inc`, `Fortran/wcshdr_data.f` | wcspih(), wcsbth(): return a status of their own if wcsinit() fails | not yet reported |
| 2027-01-01 | `C/wcstrig.c` | cosd(), sind(), sincosd(): allow for very large angles | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): ignore values that are not finite in the choice of a format | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l`, `C/wcsutil.c` | wcspih(), wcsbth(), fitshdr(): reject values beyond the range of a double | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): use PROJPn as parameters of TPV and TPU | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write TPV natively only for TAN without parameters | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): read OBSGLn, OBSGBn, and OBSGHn as numbers | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | datfix(): reject dates that do not exist | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | obsfix(): make no change if the geodetic coordinates cannot be determined, such as at the geocentre. Replaces the error of the earlier fix | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): assign DVERRa to the right representation if an alternate is absent | not yet reported |
| 2027-01-01 | `C/dis.c` | disset(): identify the axes of a DSS distortion after wcssub() has changed their order | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): accept TNX and ZPX without a distortion again | none needed, as in 8.10 |
| 2027-01-01 | `C/wcspih.l`, `C/wcshdr.c` | wcspih(): recognize DVERRa; wcshdo(): write it once | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcssub(): keep the total distortion if all distortions are kept | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): skip parameters of an axis that does not exist | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): allow for more than two axes in the translation of DSS | not yet reported |
| 2027-01-01 | `C/spc.c` | spcspxe(), spcxpse(): supply a rest value where the result does not depend on it | not yet reported |
| 2027-01-01 | `C/dis.c` | disx2p(): return DISERR_DEDISTORT if the distortion is not defined | not yet reported |
| 2027-01-01 | `C/dis.c` | disx2p(): do not iterate on an axis without distortion | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsp2s(), wcss2p(): set the status of each coordinate if a distortion fails | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsp2s(): check the range of the CUBEFACE coordinate | not yet reported |
| 2027-01-01 | `C/test/twcsfix.out`, `C/wcsfix.c` | unitfix(): keep the last quote of the message | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsccs(): use the fiducial point given by PVi_1a and PVi_2a | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | celfix(): translate NCP and GLS with a suffix | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcscompare(): allow for tiles that are more than 2^31 pixels apart | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcsset(): allow for a latitude axis without a projection before the others | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): read numbers in WATi_m that are separated by several blanks | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): reject WATi_m of TNX and ZPX that are incomplete or divided within a word | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l` | wcspih(), wcsbth(), fitshdr(): read a keyrecord that contains a newline as 80 characters | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): reject an unknown type of polynomial in WATi_m | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcshdo(): write the parameters of TPV with the keywords for tables | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): reject TNX and ZPX in a header with one axis | not yet reported |
| 2027-01-01 | `C/cel.c` | celset(): choose the same native pole on all platforms if two solutions are equally near LATPOLEa | not yet reported |
| 2027-01-01 | `C/wcs.c` | wcscompare(): match tiles only if the offset is finite | not yet reported |
| 2027-01-01 | `C/wcshdr.c`, `C/wcshdr.h` | wcshdo(): return an error for a table keyword that does not exist | not yet reported |
| 2027-01-01 | `C/tab.c` | tabini(): do not form an address from a null pointer and a zero count | not yet reported |
| 2027-01-01 | `Fortran/test/tdis2.out`, `Fortran/test/tfitshdr.out` | Fortran tests: update the expected output of tdis2 and tfitshdr | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): read the sign of the DSS plate centre if no blank follows it in `PLTDECSN` | not yet reported |
| 2027-01-01 | `C/wcspih.l` | wcspih(): keep the distortion of `CQDISia` and `DQia` if `WATi_m` do not describe TNX or ZPX. Also corrects the earlier fix for `WATi_m` in a header with SIP | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/test/tbth1.out` | wcsbth(): give an inherited `CDi_ja` or `CROTAia` to every image array | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): let the keyword of a column, such as `RFRQna`, override that of the image header, such as `RESTFRQa`, in any order | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | wcsbth(): read all keywords that are always inherited, also after one that is not, such as `DATE-OBS` | not yet reported |
| 2027-01-01 | `C/prj.c` | pcox2s(): solve points with y = 90 or -90 degrees, only x = 0 is the pole there | not yet reported |
| 2027-01-01 | `C/spx.c`, `C/spx.h` | velofreq(), velowave(): return a status for a velocity beyond that of light | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | wcsbdx(): do not form a pointer beyond the first row of the array | not yet reported |
| 2027-01-01 | `C/wcserr.h`, `C/wcsprintf.h`, `C/wcs.c`, and the `*_ERRMSG()` macros of `C/*.c`; `flavours` | Prevention, not a fault of 8.10 by itself: GCC and clang now check the arguments of `wcserr_set()`, `wcsprintf()`, and `wcsfprintf()` against the format, and with `-Wformat-security` report a message that is used as a format. An `int` is passed for the axis number in a message of `wcsset()`; it was `ptrdiff_t` for `%d` | not yet reported |
| 2027-01-01 | `C/wcslimits.h`, the files of `C` with a table of messages, status values, or units, `C/GNUmakefile`, `C/test/twcsfix.out`, `C/test/twcssub.out` | Prevention, not a fault that 8.10 can show: `WCSLIB_TABLE_CHECK()` stops the compilation if one of 25 tables does not have the number of entries that its index allows. It found `fix_linerr[]` in `C/wcsfix.c`, which had no entry for `LINERR_BAD_PARAM`; `cylfix()` cannot reach the entries that were wrong | not yet reported |
| 2027-01-01 | `C/GNUmakefile`, `C/test/fuzzhdr.c` | Prevention, the library is unchanged: `make fuzz` feeds the header parsers and the functions behind them with random variations of the test headers, while AddressSanitizer and UndefinedBehaviorSanitizer watch. It needs clang with libFuzzer and is not part of `make check` | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l`, `C/wcsulex.l`, `C/wcsutrn.l`, `C/fitshdr.l`, `C/tab.c` | Return an error if memory runs out in the scanners, such as `wcsbth()` and `wcsulexe()`, and in `tabs2x()`; they crashed or returned success | not yet reported |
| 2027-01-01 | `C/wcs.c`, `C/wcs.h`, `C/test/twcssub.out` | wcssub(): return an error if `axes` is a null pointer and `*nsub` exceeds the number of axes | not yet reported |
| 2027-01-01 | `C/prj.h` | Name the arguments of `prjs2x()` and its 28 projections as their description and `C/prj.c` do; the strides were declared as `sxy, spt` instead of `spt, sxy`. The order of the arguments is unchanged | not yet reported |

## How the fixes were checked

- Of the 187 changes to the library, 182 have a small standalone program that fails before the change and passes after
  it. It fails with the 8.10 release as well, except for two changes that only repair an earlier one of this branch. For
  three of the 182 the fault shows only with an undefined behaviour sanitizer, at least on some platforms.
- Five have none: a corrected comment in `wcsunits.h`; the names of arguments in `prj.h`; the status in `tabs2x()` and
  `AP_ORDER` in `wcshdo()`, which matter only together with a later change; and the one for TNX and ZPX that was
  withdrawn.
- Not counted are three changes that prevent faults and have no program: the check of the arguments of messages, that of
  the size of tables, and `make fuzz`.
- WCSLIB's own C tests (`make check` without PGPLOT and CFITSIO) pass before and after. The expected output has new
  line numbers in error messages, and corrected values in `tunits.out`, `tfitshdr.out`, `twcsfix.out`, and
  `tbth1.out`.
- The Fortran tests pass before and after (run on macOS). The expected output has corrected values in `tunits.out` and
  `tfitshdr.out`, and a larger `ndpmax` in `tdis2.out`.

## Changes that existing programs may notice

These fixes change results, or which input is accepted, compared with WCSLIB 8.10.

| Subject | Change |
| --- | --- |
| Singular matrices | `PCi_ja` or `CDi_ja` with linearly dependent rows, also within rounding error, are refused; only a row of zeroes was before |
| `wcsprm::lngtyp`, `lattyp` | Reset when `CTYPEia` changes from celestial to linear axes |
| Linear latitude axis | One without a projection, such as `DEC`, may precede a projected pair; `wcsset()` succeeded but every transformation failed |
| TPV | A missing `PVi_1` is 1 instead of 0; the translation also holds for latitude on the first axis; `PROJPn` are used as its parameters |
| TNX, ZPX | Coefficients of `WATi_m` that follow a zero are used; they were read as zero; numbers in `WATi_m` may be separated by several blanks, they gave wrong coordinates, and a string with too many or incomplete numbers is refused; a header in which the type in `WATi_m` cannot be read, for example because it is divided between two keyrecords, is refused, TNX gave coordinates without the distortion; `WATi_m` for one axis only are refused for either axis: with `WAT1_m` only they were before, with `WAT2_m` only the result depended on a variable that was not set, and TNX gave coordinates without the distortion; an unknown type of polynomial is refused |
| SIP | Accepted without the inverse coefficients `AP_p_q` and `BP_p_q`; `WATi_m` in the same header no longer removes the distortion |
| `CQDISia`, `DQia` | Used also if the header has `WATi_m` of another type than TNX or ZPX, such as `wtype=tan`; the distortion was dropped without an error. If the distortion is invalid, such as an unknown type in `CQDISi`, `CQDISi` without `DQi`, or `DQi` without `CQDISi`, then the header is now refused, as it is without `WATi_m`; it used to be accepted without the distortion |
| DSS | Plate solution keywords are ignored unless the solution is complete; correct in a header with more than two axes; `wcssub()` may change the order of the axes; with a third axis, refused if `CDi_ja` are given for the first two axes only, as the matrix is then singular; the coordinates were wrong by more than 100 degrees; `PLTDECSN= '-'` without trailing blanks is south, it was read as north |
| `DVERRa` | Recognized by `wcspih()` and kept by `wcscopy()`; it was always rejected; `DVERR` without a suffix creates the primary representation, as other keywords do, also if the header has alternates only |
| Polynomial distortions | Negative and fractional powers, and terms at a coordinate of zero, are evaluated; an undefined power is an error |
| Inverse of a distortion | An iteration that diverges to NaN is an error; a coordinate for which the distortion is not defined is reported as invalid, the others are computed; an axis without distortion is solved at any distance from the reference value, it gave NaN |
| `stat` of `wcsp2s()` and `wcss2p()` with a distortion | The status of a row no longer depends on the contents of the output arrays; `wcss2p()` adds the axes of a distortion to those found before; world coordinates of a row whose distortion fails are NaN |
| `-TAB` with an index vector | Coordinates just beyond either end of a one-dimensional table are extrapolated, as in the opposite direction |
| `-TAB` parameters | `PVi_3a` must be an axis of the table and may not be repeated |
| HPX | `r0` and a fiducial offset are applied throughout; points on a boundary of facets are no longer rejected for even K |
| COD, COO | COD is correct for any `r0`; COO treats both poles alike and refuses standard parallels at or beyond a pole |
| Quad-cubes (TSC, CSC, QSC) | Correct for several x with the same y on the polar faces |
| `CUBEFACE` | NaN is an invalid face number, it was taken for face 0 on some systems; the status found before for other axes is kept |
| PCO, CYP | The central meridian of PCO is solved; points beyond the image of the sphere in CYP are flagged; both gave NaN; points with y = 90 or -90 degrees in PCO have their own position, all were given that of the pole with status 0; with bounds checking, which is on by default, those outside the map have status 1, for example x = 180 |
| Spectral axes | The status of invalid elements is kept and returned; `VRAD-V2F`, `VOPT-V2W`, and `ZOPT-V2W` without a rest frequency or wavelength are evaluated, every pixel had the value of the reference point; `-LOG` and `-TAB` are kept when an AIPS type is translated; a relativistic velocity greater than that of light gives NaN with an error status, it was NaN with status 0. This changes a documented statement: `spx.h` allowed "velocities greater than the speed of light" without naming a kind, now only radio and optical ones |
| `LATPOLEa` | If two latitudes of the native pole are equally near to it, such as with CAR, `LATPOLE = 0`, and a negative `CRVAL2`, rounding error chose one of them, so the map could be turned by 180 degrees on another platform. Now it is always the one with the minus sign in equation (8) of WCS Paper II, `u - v` in `celset()`, which 8.10 takes if the distances are computed as equal: the northern one if `LONPOLEa` is 180 degrees from `phi_0`, the southern one if it equals `phi_0`. This is a choice, the paper does not treat the case |
| `CRDERia`, `CSYERia` | Converted to degrees or SI units together with the axis |
| Units | Dimensions of V, F, H, T, G, and Wb corrected; `ohm` is translated to `Ohm`, not the reverse; a blank that denotes multiplication is kept; offset of `ln()` to `log()` corrected |
| `JDREF` | Read by `wcspih()` and `wcsbth()`; it was ignored |
| Numbers in headers | `D` exponents are read (`1.5D2` was 1.5); values beyond the range of a double are rejected |
| Newline in a keyrecord | Read as a blank; it ended the keyrecord, and the rest was taken for another one. Other control characters are handled as before |
| Out of memory | `wcspih()`, `wcsbth()`, `fitshdr()`, `wcsulexe()`, `wcsutrne()`, and `tabs2x()` return an error; they crashed or returned success. `wcspih()` and `wcsbth()` then return no structs, and `fitshdr()` sets the pointer to the keywords to null if it cannot start |
| Strings in headers | A string without a closing quote ends with its keyrecord |
| `wcspih()` | Keywords without an alternate code, such as `LONPOLE`, are rejected if there is no primary representation; they went to the first alternate |
| `wcsbth()` | `OBSGLn`, `OBSGBn`, and `OBSGHn` are read as numbers; with `WCSHDR_ALLIMG`, `CDi_ja` and `CROTAia` of the image header apply to all image arrays, only the first array got them, the others a unit matrix; the keyword of a column always overrides its default in the image header, for example `RFRQna` overrides `RESTFRQa`; for a pixel list, and an image array without other image header keywords, the last one in the header was used. `VSOUna` recognizes the default given by `VSOURCEa` by its equal value, so there are two rare cases: `VSOURCE = 0`, `ZSOURCE = 0`, and `VSOU7 = 1E8` give a redshift of 0.41, it was 0; and `VSOU7 = 1E8` before a `VSOURCE` beyond the speed of light gives NaN, it was 0.41; without `WCSHDR_AUXIMG` and `WCSHDR_ALLIMG`, `TIMESYS`, `RESTFRQa`, and the other image header keywords that are always inherited are also read after one that is not, such as `DATE-OBS` or `LONPOLE`; they were ignored |
| `wcsbth()`, matrix of an image array | With `WCSHDR_ALLIMG`, `PCi_ja` takes precedence over `CDi_ja`, and that over `CROTAia`, so its own `ijCDna` is ignored if `PCi_ja` is inherited. This was so for the first image array only, later ones used their own matrix. It is a choice by the letter of notes 3 and 5 in `wcshdr.h` |
| `wcshdo()` | Writes `OBSGEO-H` (was a second `OBSGEO-L`); writes some TPV, TPU, and SIP distortions as TPD; omits parameters of an axis that does not exist |
| `wcsccs()` | Updates `PVi_3a` and `PVi_4a`; uses the fiducial point of `PVi_1a` and `PVi_2a` if a pole is at the native pole or at the fiducial point, where it returned wrong positions or an error; keeps the projection of NCP and GLS; recognizes a reference point at a pole |
| `wcssptr()` | Scales `CDi_ja`; ignores `VELREF` for a translation to VELO |
| `cylfix()` | Keeps the sky position of every pixel; distortions and a non-default fiducial point are an error |
| `celfix()` | Translates NCP and GLS also with a suffix such as `-SIP` |
| `datfix()` | A date without a time no longer takes that of the preceding date; dates that do not exist, invalid times, and an MJD beyond the years 0000 to 9999 are an error; `DATEREF` is correct for any division of `MJDREF` |
| `obsfix()` | No change if the geodetic coordinates cannot be determined from `OBSGEO-[XYZ]`, such as at the geocentre; it gave NaN |
| `unitfix()` | Reports only the units that changed; the message ends with the closing quote |
| `wcshdo()` for tables | Returns status 5 and no header if a keyword would have more than eight characters, for example `PV2_10A` in column 100, or for an axis above 9 of an image array or a column above 999; the keyword was cut and then belonged to another column, parameter, or representation |
| `wcssub()` | With a null pointer for `axes`, a `*nsub` above the number of axes is an error, status 12; it read memory beyond an array |

Astropy's WCS tests (`pytest --pyargs astropy.wcs`, development version 8.2, built with this branch) pass except for
7 of 699: five use a singular matrix, one expects the old celestial axis types, and one compares the text of the
message of `unitfix()`, which now has its closing quote. All 699 pass with WCSLIB 8.10.
