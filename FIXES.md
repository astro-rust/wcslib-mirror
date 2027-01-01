# WCSLIB 8.10 with fixes

This branch (`fixes`) is WCSLIB 8.10 plus the fixes listed below. The AI coding agents
Claude and Codex wrote the fixes for [astro-rust](https://github.com/astro-rust).
We ran WCSLIB's tests on this branch. No human, including WCSLIB's author Mark
Calabretta, has reviewed the full patch set.

Unmodified releases are on `main` and at the `v*` tags. The official home of WCSLIB is
<https://www.atnf.csiro.au/computing/software/wcs/>.

`git diff v8.10..fixes` shows every change. Each fix is one commit. The files named in the table
carry these modifications as of the dates given there, the dates of the commits. Each fix in the table links to the
commit that made it. A commit cannot contain its own id, so the links of a batch are added afterwards, by a commit
named "FIXES.md: link the fixes to their commits".

| Date | Files | Fix | Upstream status |
| --- | --- | --- | --- |
| 2027-01-01 | `C/wcshdr.c` | [Check the table axis numbers (`PVi_3a`) of `-TAB` axes, skip `PROJPn` parameters there, and reset the struct when `wcstab()` returns an error](https://github.com/astro-rust/wcslib-mirror/commit/f4ec37bcb) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [Size the work array of `wcssub()` for new axes combined with selection by axis type](https://github.com/astro-rust/wcslib-mirror/commit/558ffcec4) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [Let `wcshdo()`, `wcsidx()` and `wcsbdx()` accept a struct trimmed by `wcstrim()`](https://github.com/astro-rust/wcslib-mirror/commit/42e2f21c1) | not yet reported |
| 2027-01-01 | `C/lin.c` | [Free the work array of `linp2x()` when a prior distortion returns an error](https://github.com/astro-rust/wcslib-mirror/commit/51942e054) | not yet reported |
| 2027-01-01 | `wcsconfig_tests.h.in` | [Compile the test programs on macOS (`_POSIX_C_SOURCE`)](https://github.com/astro-rust/wcslib-mirror/commit/c6bb6029a) | reported 2026-12-19 |
| 2027-01-01 | `configure.ac`, `configure`, `makedefs.in` | [Use the archiver of the target when cross-compiling (`AR`)](https://github.com/astro-rust/wcslib-mirror/commit/694b4a6bf) | reported 2026-12-19 |
| 2027-01-01 | `C/GNUmakefile`, `Fortran/GNUmakefile` | [Mask addresses of any length when test output is compared](https://github.com/astro-rust/wcslib-mirror/commit/aea06901c) | reported 2026-12-19 |
| 2027-01-01 | `C/test/twcs.c` | [Compile a test program as C23](https://github.com/astro-rust/wcslib-mirror/commit/2e7560991) | reported 2026-12-19 |
| 2027-01-01 | `C/tab.c` | [Reset the work arrays in tabset() on error](https://github.com/astro-rust/wcslib-mirror/commit/a674200f5) | not yet reported |
| 2027-01-01 | `C/tab.c` | [Require defined values in the index vectors in tabset()](https://github.com/astro-rust/wcslib-mirror/commit/6992eb6b3) | not yet reported |
| 2027-01-01 | `C/tab.c` | [Extrapolate below the first index value in tabs2x()](https://github.com/astro-rust/wcslib-mirror/commit/d63152c9a) | not yet reported |
| 2027-01-01 | `C/tab.c` | [Extrapolate above the last index value in tabs2x()](https://github.com/astro-rust/wcslib-mirror/commit/f7fdd7cc8) | not yet reported |
| 2027-01-01 | `C/tab.c` | [Handle intervals of constant coordinate value in tabs2x()](https://github.com/astro-rust/wcslib-mirror/commit/36de01ab2) | not yet reported |
| 2027-01-01 | `C/tab.c` | [Retain the status of each coordinate in tabs2x()](https://github.com/astro-rust/wcslib-mirror/commit/d7fdfbd0b) | not yet reported |
| 2027-01-01 | `C/tab.c` | [Flag coordinates that are not finite in tabx2s() and tabs2x()](https://github.com/astro-rust/wcslib-mirror/commit/d171f989a) | not yet reported |
| 2027-01-01 | `C/wcsunits.c` | [Fix the offset for ln() to log() in wcsunitse()](https://github.com/astro-rust/wcslib-mirror/commit/3a609cc82) | not yet reported |
| 2027-01-01 | `C/wcsutrn.l` | [Copy long words unchanged in wcsutrne()](https://github.com/astro-rust/wcslib-mirror/commit/0c446dd15) | not yet reported |
| 2027-01-01 | `C/wcsulex.l` | [Limit the length of fractional exponents in wcsulexe()](https://github.com/astro-rust/wcslib-mirror/commit/2296f20de) | not yet reported |
| 2027-01-01 | `C/test/tunits.out`, `C/wcsulex.l`, `Fortran/test/tunits.out` | [Correct the dimensions of V, F, H, T, G, and Wb in wcsulexe()](https://github.com/astro-rust/wcslib-mirror/commit/3fda20016) | not yet reported |
| 2027-01-01 | `C/wcsulex.l` | [Read integer exponents as double in wcsulexe()](https://github.com/astro-rust/wcslib-mirror/commit/45d7da58a) | not yet reported |
| 2027-01-01 | `C/wcsutrn.l` | [Translate "ohm" to "Ohm" in wcsutrne()](https://github.com/astro-rust/wcslib-mirror/commit/013453563) | not yet reported |
| 2027-01-01 | `C/wcsunits.h` | [Correct the number of unit types in wcsunits.h](https://github.com/astro-rust/wcslib-mirror/commit/994e049d4) | not yet reported |
| 2027-01-01 | `C/spx.c` | [Complete two-step spectral conversions when an element is invalid](https://github.com/astro-rust/wcslib-mirror/commit/af77e8b80) | not yet reported |
| 2027-01-01 | `C/spc.c` | [Preserve the status of invalid elements in spcx2s() and spcs2x()](https://github.com/astro-rust/wcslib-mirror/commit/77b4a2791) | not yet reported |
| 2027-01-01 | `C/spc.c` | [Return SPCERR_BAD_SPEC for invalid grism coordinates in spcs2x()](https://github.com/astro-rust/wcslib-mirror/commit/4fcb372da) | not yet reported |
| 2027-01-01 | `C/spc.c` | [Return the status of specx() from spcxpse()](https://github.com/astro-rust/wcslib-mirror/commit/701c4a26c) | not yet reported |
| 2027-01-01 | `C/spc.c` | [Print the algorithm code in error messages of spctype()](https://github.com/astro-rust/wcslib-mirror/commit/1c9307049) | not yet reported |
| 2027-01-01 | `C/prj.c` | [hpxx2s(): keep a status for each point of a vector in x](https://github.com/astro-rust/wcslib-mirror/commit/90847096f) | not yet reported |
| 2027-01-01 | `C/prj.c` | [HPX: apply r0 and the fiducial offset throughout](https://github.com/astro-rust/wcslib-mirror/commit/51810eb10) | not yet reported |
| 2027-01-01 | `C/prj.c` | [COD: separate the constant of the cone from r0](https://github.com/astro-rust/wcslib-mirror/commit/c8355c5c7) | not yet reported |
| 2027-01-01 | `C/sph.h` | [sph.h: correct which vectors may share storage](https://github.com/astro-rust/wcslib-mirror/commit/35b08678d) | not yet reported |
| 2027-01-01 | `C/prj.c` | [HPX: choose the southern half-facet from the facet itself](https://github.com/astro-rust/wcslib-mirror/commit/0158fa576) | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l` | [Read JDREF in wcspih() and wcsbth()](https://github.com/astro-rust/wcslib-mirror/commit/6719de5f2) | not yet reported |
| 2027-01-01 | `C/wcs.c`, `C/wcs.h` | [Convert CRDERia and CSYERia with the units of the axis in wcsset()](https://github.com/astro-rust/wcslib-mirror/commit/cb479cbd1) | not yet reported |
| 2027-01-01 | `C/lin.c` | [Release the matrices of an earlier linset() when a struct is set up again](https://github.com/astro-rust/wcslib-mirror/commit/d712327de) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [Reset the celestial axis types in wcsset()](https://github.com/astro-rust/wcslib-mirror/commit/fdc3e8748) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(), obsfix(), unitfix(): pass messages as an argument of "%s"](https://github.com/astro-rust/wcslib-mirror/commit/530ac3a17) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): keep long messages within the buffer](https://github.com/astro-rust/wcslib-mirror/commit/c78583995) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [obsfix(): keep long messages within the buffer](https://github.com/astro-rust/wcslib-mirror/commit/3ce296ad4) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): do not reuse the time of the preceding date](https://github.com/astro-rust/wcslib-mirror/commit/826b56835) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): require an MJD in the range of calendar dates](https://github.com/astro-rust/wcslib-mirror/commit/20ef6d096) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [obsfix(): return an error for Cartesian coordinates at the geocentre](https://github.com/astro-rust/wcslib-mirror/commit/ee02260f5) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [cylfix(): return an error for more than 15 axes](https://github.com/astro-rust/wcslib-mirror/commit/aef438171) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [wcsfixi(): restore the last error](https://github.com/astro-rust/wcslib-mirror/commit/297c2e2a3) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [wcspcx(): permute only the axis numbers of PVi_ma and PSi_ma that exist](https://github.com/astro-rust/wcslib-mirror/commit/7a9c1b06b) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [wcspcx(): permute wtbarr::i as an axis number counted from 1](https://github.com/astro-rust/wcslib-mirror/commit/9720ac6fc) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [wcspcx(): accept a struct trimmed by wcstrim()](https://github.com/astro-rust/wcslib-mirror/commit/dbd38b285) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [unitfix(): report only the units that changed](https://github.com/astro-rust/wcslib-mirror/commit/4aa97030e) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcstab(): set wtbarr::i to the image axis number](https://github.com/astro-rust/wcslib-mirror/commit/200b0f1ce) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [cylfix(): switch off bounds checking of the corners](https://github.com/astro-rust/wcslib-mirror/commit/49b40d7c4) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsmix(): keep the error messages of the native pole search](https://github.com/astro-rust/wcslib-mirror/commit/df57235bf) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcssptr(): scale CDi_ja](https://github.com/astro-rust/wcslib-mirror/commit/d9ecaf7d9) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsccs(): update PVi_3a and PVi_4a of the longitude axis](https://github.com/astro-rust/wcslib-mirror/commit/202f602ad) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsccs(): translate NCP and GLS before changing the reference point](https://github.com/astro-rust/wcslib-mirror/commit/454ffe59c) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [Check the spectral type before using its units in wcsset()](https://github.com/astro-rust/wcslib-mirror/commit/1f75067f7) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [Keep -LOG and -TAB when wcsset() translates an AIPS spectral type](https://github.com/astro-rust/wcslib-mirror/commit/547dbf5f3) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): return at once if wcsinit() fails](https://github.com/astro-rust/wcslib-mirror/commit/4687699da) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): free the bookkeeping arrays on early return](https://github.com/astro-rust/wcslib-mirror/commit/c0867f8e6) | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l` | [wcspih(), wcsbth(): terminate the header only if keyrecords were removed](https://github.com/astro-rust/wcslib-mirror/commit/7a87e79e1) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write a proper keycomment for PVi_0a of the longitude axis](https://github.com/astro-rust/wcslib-mirror/commit/fefcd183f) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): limit the length of strings with doubled quotes](https://github.com/astro-rust/wcslib-mirror/commit/e63eca4c7) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write OBSGEO-H](https://github.com/astro-rust/wcslib-mirror/commit/9854027d8) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): correct the unit in the keycomment of RESTWAV](https://github.com/astro-rust/wcslib-mirror/commit/dfdbb1e8c) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write AP_ORDER and BP_ORDER only with an inverse polynomial](https://github.com/astro-rust/wcslib-mirror/commit/c4529ce4c) | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l` | [wcspih(), wcsbth(), fitshdr(): end a string at the end of its keyrecord](https://github.com/astro-rust/wcslib-mirror/commit/62ce58486) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [Assign keywords without alternate code to the primary in wcspih()](https://github.com/astro-rust/wcslib-mirror/commit/f313198ef) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [Count inherited PVi_ma and PSi_ma keywords in wcsbth()](https://github.com/astro-rust/wcslib-mirror/commit/e127e1f6a) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [Allow for more than 255 PVi_ma or PSi_ma keywords in wcsbth()](https://github.com/astro-rust/wcslib-mirror/commit/3cc815cb2) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [Find the primary pixel list representation in wcsbth_colax()](https://github.com/astro-rust/wcslib-mirror/commit/50f10c12f) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [Size the column arrays for all keywords in wcsbth()](https://github.com/astro-rust/wcslib-mirror/commit/918679526) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [Check column numbers before column selection in wcsbth()](https://github.com/astro-rust/wcslib-mirror/commit/200e6487e) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): limit the length of the WATi_m distortion type](https://github.com/astro-rust/wcslib-mirror/commit/579edb13c) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): check the control parameters of WATi_m](https://github.com/astro-rust/wcslib-mirror/commit/0fa2ae447) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): check the PROJPn parameters of WATi_m](https://github.com/astro-rust/wcslib-mirror/commit/0f06b7d56) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): read the WATi_m coefficients that follow a zero](https://github.com/astro-rust/wcslib-mirror/commit/8845e5467) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): keep trailing blanks of WATi_m strings](https://github.com/astro-rust/wcslib-mirror/commit/5d08ca26a) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): translate SIP, DSS, and WATi_m only if a keyvalue is valid](https://github.com/astro-rust/wcslib-mirror/commit/4e008f487) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): provide the two axes that SIP and DSS need](https://github.com/astro-rust/wcslib-mirror/commit/04052f265) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): allow WATi_m in a header with SIP or DSS keywords](https://github.com/astro-rust/wcslib-mirror/commit/aebfb2125) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disset(): correct the arguments of two error messages](https://github.com/astro-rust/wcslib-mirror/commit/fd29f791b) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disset(): check the numbers in AXIS.jhat, OFFSET.jhat, and SCALE.jhat](https://github.com/astro-rust/wcslib-mirror/commit/8b191b29f) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disset(): reject record fields without a parameter number](https://github.com/astro-rust/wcslib-mirror/commit/7cfd3b803) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disset(): check the numbers in Polynomial records](https://github.com/astro-rust/wcslib-mirror/commit/1af91bcaa) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disp2x(): evaluate negative and fractional powers of a Polynomial](https://github.com/astro-rust/wcslib-mirror/commit/cde90ce9e) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disp2x(): evaluate a Polynomial if one of its variables is zero](https://github.com/astro-rust/wcslib-mirror/commit/4b10b3843) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disp2x(), disx2p(): define the second variable of one-dimensional TPD](https://github.com/astro-rust/wcslib-mirror/commit/228185bf2) | not yet reported |
| 2027-01-01 | `C/dis.c`, `C/lin.c` | [diswarp(), linwarp(): sample ranges of zero length and single axes](https://github.com/astro-rust/wcslib-mirror/commit/3b5e11e0d) | not yet reported |
| 2027-01-01 | `C/lin.c` | [linwarp(): allow a null pointer for nsamp](https://github.com/astro-rust/wcslib-mirror/commit/f4aae8ad6) | not yet reported |
| 2027-01-01 | `C/test/twcssub.out`, `C/wcs.c` | [wcssub(): check the axis map of distortions](https://github.com/astro-rust/wcslib-mirror/commit/3cdcb86ae) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): use the celestial axes in the translation of TPV](https://github.com/astro-rust/wcslib-mirror/commit/f7e65a42d) | not yet reported |
| 2027-01-01 | `C/wcs.c`, `C/wcshdr.c` | [wcsset(): apply the default value of PVi_1 for TPV](https://github.com/astro-rust/wcslib-mirror/commit/54e88f454) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disset(): allow SIP without an inverse polynomial](https://github.com/astro-rust/wcslib-mirror/commit/7ee3806c7) | not yet reported |
| 2027-01-01 | `C/test/twcssub.out`, `C/wcs.c` | [wcssub(): allow a distortion that is not present on all axes](https://github.com/astro-rust/wcslib-mirror/commit/249f54db3) | not yet reported |
| 2027-01-01 | `C/test/twcssub.out`, `C/wcs.c` | [wcssub(): initialize wcserr if the destination has flag == -1](https://github.com/astro-rust/wcslib-mirror/commit/4735ff0f5) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): require the distortion of TNX and ZPX](https://github.com/astro-rust/wcslib-mirror/commit/504eae624) | withdrawn 2027-01-01, see "accept TNX and ZPX without a distortion again" |
| 2027-01-01 | `C/lin.c` | [matinv(): detect linearly dependent rows](https://github.com/astro-rust/wcslib-mirror/commit/c387298f1) | not yet reported |
| 2027-01-01 | `C/dis.c` | [dishdo(): skip axes without distortion](https://github.com/astro-rust/wcslib-mirror/commit/0130f9200) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write a TPV distortion on non-celestial axes as TPD](https://github.com/astro-rust/wcslib-mirror/commit/6189e0841) | not yet reported |
| 2027-01-01 | `C/wcsutrn.l` | [Preserve blanks that denote multiplication in wcsutrne()](https://github.com/astro-rust/wcslib-mirror/commit/ebbaedd83) | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l`, `C/wcsulex.l`, `C/wcsutrn.l` | [Use 8-bit scanners for units and headers](https://github.com/astro-rust/wcslib-mirror/commit/9595e6b51) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsmix(): restore the world coordinate after the search at a native pole](https://github.com/astro-rust/wcslib-mirror/commit/17981f8aa) | not yet reported |
| 2027-01-01 | `C/prj.c` | [pcox2s(): solve the central meridian directly](https://github.com/astro-rust/wcslib-mirror/commit/90f6ddba7) | not yet reported |
| 2027-01-01 | `C/prj.c` | [prjset(): name the projection in messages for missing parameters](https://github.com/astro-rust/wcslib-mirror/commit/f7a111eb8) | not yet reported |
| 2027-01-01 | `C/prj.c` | [Quad-cubes: keep y for each point of a vector in x](https://github.com/astro-rust/wcslib-mirror/commit/a2f35117c) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): accept any division of MJDREF into two parts](https://github.com/astro-rust/wcslib-mirror/commit/d9e6dd5da) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): return at once if wcsinit() fails](https://github.com/astro-rust/wcslib-mirror/commit/8c985c9f5) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): ignore WATi_000](https://github.com/astro-rust/wcslib-mirror/commit/49de3c0ac) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): reject CD00i00j and PC00i00j with an axis number of zero](https://github.com/astro-rust/wcslib-mirror/commit/a5f581a86) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): free the message for an invalid CUNITia](https://github.com/astro-rust/wcslib-mirror/commit/440a55c0c) | not yet reported |
| 2027-01-01 | `C/prj.c` | [cypx2s(): reject points beyond the image of the sphere](https://github.com/astro-rust/wcslib-mirror/commit/55f4deb05) | not yet reported |
| 2027-01-01 | `C/prj.c` | [prj.c: allow for rounding at the poles in deprojections](https://github.com/astro-rust/wcslib-mirror/commit/77104718c) | not yet reported |
| 2027-01-01 | `C/prj.c` | [hpxset(): find the parity of H and K without an integer cast](https://github.com/astro-rust/wcslib-mirror/commit/469288765) | not yet reported |
| 2027-01-01 | `C/prj.c` | [COO: treat both poles alike for either sign of sigma](https://github.com/astro-rust/wcslib-mirror/commit/9412af1bf) | not yet reported |
| 2027-01-01 | `C/prj.c` | [cooset(): reject standard parallels at or beyond a pole](https://github.com/astro-rust/wcslib-mirror/commit/9c46961eb) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): discard keywords that only resemble ijPCna or ijCDna](https://github.com/astro-rust/wcslib-mirror/commit/2523552c3) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): reject malformed records of DPja and DQia](https://github.com/astro-rust/wcslib-mirror/commit/3b3f120ed) | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l` | [wcspih(), wcsbth(): reject only the keyrecord that has a blank keyvalue](https://github.com/astro-rust/wcslib-mirror/commit/0dff99549) | not yet reported |
| 2027-01-01 | `C/fitshdr.l` | [fitshdr(): accept a null keyvalue without a keycomment](https://github.com/astro-rust/wcslib-mirror/commit/4384bebc4) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): discard ijPCna and ijCDna with j = 0](https://github.com/astro-rust/wcslib-mirror/commit/4e00b0ada) | not yet reported |
| 2027-01-01 | `C/fitshdr.l` | [fitshdr(): allow an error or a unit at the end of a keyrecord](https://github.com/astro-rust/wcslib-mirror/commit/907441667) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write zero coefficients of a Polynomial distortion](https://github.com/astro-rust/wcslib-mirror/commit/9538a3fe6) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): use the requested precision for Polynomial distortions](https://github.com/astro-rust/wcslib-mirror/commit/58daaabf4) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsccs(): recognize a reference point at a pole of the new system](https://github.com/astro-rust/wcslib-mirror/commit/575a3626f) | not yet reported |
| 2027-01-01 | `C/cel.c` | [celset(): keep the precision with a fiducial point near a celestial pole](https://github.com/astro-rust/wcslib-mirror/commit/0aabd1131) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcssptr(): ignore VELREF for a translation to VELO](https://github.com/astro-rust/wcslib-mirror/commit/482859825) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): use the order of each axis for the half cross terms of WATi_m](https://github.com/astro-rust/wcslib-mirror/commit/dda8f1515) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write PVi_1 = 0 for a CQDISi = 'TPV' distortion without that term](https://github.com/astro-rust/wcslib-mirror/commit/146f95ab4) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disx2p(): return an error if the iteration diverges to infinity or NaN](https://github.com/astro-rust/wcslib-mirror/commit/c4e87d9e8) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disp2x(): return an error for a power in a Polynomial that is undefined](https://github.com/astro-rust/wcslib-mirror/commit/ade7e11c0) | not yet reported |
| 2027-01-01 | `C/lin.c` | [matinv(): detect rows that are linearly dependent within rounding error](https://github.com/astro-rust/wcslib-mirror/commit/80947e01c) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write TPU, and SIP combined with TPV or another sequent distortion, as TPD](https://github.com/astro-rust/wcslib-mirror/commit/0a02dec95) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): check the offset and scale of both variables of TPV on any axes](https://github.com/astro-rust/wcslib-mirror/commit/8bba5f95d) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [cylfix(): keep the sky position of every pixel](https://github.com/astro-rust/wcslib-mirror/commit/331ac8598) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): reject invalid times](https://github.com/astro-rust/wcslib-mirror/commit/d4199f261) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): do not change MJDREF without a report](https://github.com/astro-rust/wcslib-mirror/commit/fe05078db) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): carry a time that rounds to 24h over to the next day](https://github.com/astro-rust/wcslib-mirror/commit/b5753e93c) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): free the errors of the celestial and spectral structs](https://github.com/astro-rust/wcslib-mirror/commit/b79b2f02a) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): free the previous error before spctype() discards it](https://github.com/astro-rust/wcslib-mirror/commit/1bd3894cf) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcstab(): check the range of PVi_1a, PVi_2a and PVi_3a](https://github.com/astro-rust/wcslib-mirror/commit/45a87fb24) | not yet reported |
| 2027-01-01 | `C/dis.c` | [dpkeyi(): limit the value to the range of int](https://github.com/astro-rust/wcslib-mirror/commit/ac4c77d49) | not yet reported |
| 2027-01-01 | `C/tab.c` | [tabset(): allow for half an index interval in the extrema for M = 1](https://github.com/astro-rust/wcslib-mirror/commit/578d85346) | not yet reported |
| 2027-01-01 | `C/test/tfitshdr.out`, `C/wcsutil.c` | [wcspih(), wcsbth(), fitshdr(): read exponents with the letter D](https://github.com/astro-rust/wcslib-mirror/commit/fa051a849) | not yet reported |
| 2027-01-01 | `C/wcsutil.c` | [wcsutil_str2double2(): split negative numbers and negative exponents](https://github.com/astro-rust/wcslib-mirror/commit/dc7cf19c7) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): ignore an incomplete DSS plate solution](https://github.com/astro-rust/wcslib-mirror/commit/13523923c) | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcshdr.c`, `C/wcshdr.h`, `C/wcspih.l`, `Fortran/wcshdr.inc`, `Fortran/wcshdr_data.f` | [wcspih(), wcsbth(): return a status of their own if wcsinit() fails](https://github.com/astro-rust/wcslib-mirror/commit/a4caf6899) | not yet reported |
| 2027-01-01 | `C/wcstrig.c` | [cosd(), sind(), sincosd(): allow for very large angles](https://github.com/astro-rust/wcslib-mirror/commit/2cd32e7bc) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): ignore values that are not finite in the choice of a format](https://github.com/astro-rust/wcslib-mirror/commit/5cb0f83c8) | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l`, `C/wcsutil.c` | [wcspih(), wcsbth(), fitshdr(): reject values beyond the range of a double](https://github.com/astro-rust/wcslib-mirror/commit/10a5eef31) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): use PROJPn as parameters of TPV and TPU](https://github.com/astro-rust/wcslib-mirror/commit/3feb6f7d3) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write TPV natively only for TAN without parameters](https://github.com/astro-rust/wcslib-mirror/commit/b2f2d10f3) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): read OBSGLn, OBSGBn, and OBSGHn as numbers](https://github.com/astro-rust/wcslib-mirror/commit/eec61fb0f) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [datfix(): reject dates that do not exist](https://github.com/astro-rust/wcslib-mirror/commit/bca8f47dd) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [obsfix(): make no change if the geodetic coordinates cannot be determined, such as at the geocentre. Replaces the error of the earlier fix](https://github.com/astro-rust/wcslib-mirror/commit/7a1d04980) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): assign DVERRa to the right representation if an alternate is absent](https://github.com/astro-rust/wcslib-mirror/commit/ad59b8218) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disset(): identify the axes of a DSS distortion after wcssub() has changed their order](https://github.com/astro-rust/wcslib-mirror/commit/1574db02d) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): accept TNX and ZPX without a distortion again](https://github.com/astro-rust/wcslib-mirror/commit/87c5d4fa7) | none needed, as in 8.10 |
| 2027-01-01 | `C/wcspih.l`, `C/wcshdr.c` | [wcspih(): recognize DVERRa; wcshdo(): write it once](https://github.com/astro-rust/wcslib-mirror/commit/3b3c8c0cd) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcssub(): keep the total distortion if all distortions are kept](https://github.com/astro-rust/wcslib-mirror/commit/4adb949a2) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): skip parameters of an axis that does not exist](https://github.com/astro-rust/wcslib-mirror/commit/918f00cc3) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): allow for more than two axes in the translation of DSS](https://github.com/astro-rust/wcslib-mirror/commit/4037da8ed) | not yet reported |
| 2027-01-01 | `C/spc.c` | [spcspxe(), spcxpse(): supply a rest value where the result does not depend on it](https://github.com/astro-rust/wcslib-mirror/commit/e8f05c519) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disx2p(): return DISERR_DEDISTORT if the distortion is not defined](https://github.com/astro-rust/wcslib-mirror/commit/73855d601) | not yet reported |
| 2027-01-01 | `C/dis.c` | [disx2p(): do not iterate on an axis without distortion](https://github.com/astro-rust/wcslib-mirror/commit/754dcf1cc) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsp2s(), wcss2p(): set the status of each coordinate if a distortion fails](https://github.com/astro-rust/wcslib-mirror/commit/a65e356cd) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsp2s(): check the range of the CUBEFACE coordinate](https://github.com/astro-rust/wcslib-mirror/commit/00d9d5afe) | not yet reported |
| 2027-01-01 | `C/test/twcsfix.out`, `C/wcsfix.c` | [unitfix(): keep the last quote of the message](https://github.com/astro-rust/wcslib-mirror/commit/84e211ccf) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsccs(): use the fiducial point given by PVi_1a and PVi_2a](https://github.com/astro-rust/wcslib-mirror/commit/775964561) | not yet reported |
| 2027-01-01 | `C/wcsfix.c` | [celfix(): translate NCP and GLS with a suffix](https://github.com/astro-rust/wcslib-mirror/commit/6d869b423) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcscompare(): allow for tiles that are more than 2^31 pixels apart](https://github.com/astro-rust/wcslib-mirror/commit/07f5a25db) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcsset(): allow for a latitude axis without a projection before the others](https://github.com/astro-rust/wcslib-mirror/commit/600a99e6f) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): read numbers in WATi_m that are separated by several blanks](https://github.com/astro-rust/wcslib-mirror/commit/b269f44fd) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): reject WATi_m of TNX and ZPX that are incomplete or divided within a word](https://github.com/astro-rust/wcslib-mirror/commit/dfab03697) | not yet reported |
| 2027-01-01 | `C/fitshdr.l`, `C/wcsbth.l`, `C/wcspih.l` | [wcspih(), wcsbth(), fitshdr(): read a keyrecord that contains a newline as 80 characters](https://github.com/astro-rust/wcslib-mirror/commit/0c5224df4) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): reject an unknown type of polynomial in WATi_m](https://github.com/astro-rust/wcslib-mirror/commit/dcbd9fcd3) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): write the parameters of TPV with the keywords for tables](https://github.com/astro-rust/wcslib-mirror/commit/ae4fa3cdf) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): reject TNX and ZPX in a header with one axis](https://github.com/astro-rust/wcslib-mirror/commit/dab29d122) | not yet reported |
| 2027-01-01 | `C/cel.c` | [celset(): choose the same native pole on all platforms if two solutions are equally near LATPOLEa](https://github.com/astro-rust/wcslib-mirror/commit/c002b4ce8) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [wcscompare(): match tiles only if the offset is finite](https://github.com/astro-rust/wcslib-mirror/commit/bc3e7a18a) | not yet reported |
| 2027-01-01 | `C/wcshdr.c`, `C/wcshdr.h` | [wcshdo(): return an error for a table keyword that does not exist](https://github.com/astro-rust/wcslib-mirror/commit/73a5fbe9c) | not yet reported |
| 2027-01-01 | `C/tab.c` | [tabini(): do not form an address from a null pointer and a zero count](https://github.com/astro-rust/wcslib-mirror/commit/ec5ce0322) | not yet reported |
| 2027-01-01 | `Fortran/test/tdis2.out`, `Fortran/test/tfitshdr.out` | [Fortran tests: update the expected output of tdis2 and tfitshdr](https://github.com/astro-rust/wcslib-mirror/commit/fce92ee8b) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): read the sign of the DSS plate centre if no blank follows it in `PLTDECSN`](https://github.com/astro-rust/wcslib-mirror/commit/577da99f0) | not yet reported |
| 2027-01-01 | `C/wcspih.l` | [wcspih(): keep the distortion of `CQDISia` and `DQia` if `WATi_m` do not describe TNX or ZPX. Also corrects the earlier fix for `WATi_m` in a header with SIP](https://github.com/astro-rust/wcslib-mirror/commit/23830249a) | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/test/tbth1.out` | [wcsbth(): give an inherited `CDi_ja` or `CROTAia` to every image array](https://github.com/astro-rust/wcslib-mirror/commit/79beb6b5a) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): let the keyword of a column, such as `RFRQna`, override that of the image header, such as `RESTFRQa`, in any order](https://github.com/astro-rust/wcslib-mirror/commit/ff8bab364) | not yet reported |
| 2027-01-01 | `C/wcsbth.l` | [wcsbth(): read all keywords that are always inherited, also after one that is not, such as `DATE-OBS`](https://github.com/astro-rust/wcslib-mirror/commit/7e4b62cf3) | not yet reported |
| 2027-01-01 | `C/prj.c` | [pcox2s(): solve points with y = 90 or -90 degrees, only x = 0 is the pole there](https://github.com/astro-rust/wcslib-mirror/commit/ab1644b3e) | not yet reported |
| 2027-01-01 | `C/spx.c`, `C/spx.h` | [velofreq(), velowave(): return a status for a velocity beyond that of light](https://github.com/astro-rust/wcslib-mirror/commit/956826103) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcsbdx(): do not form a pointer beyond the first row of the array](https://github.com/astro-rust/wcslib-mirror/commit/024f87013) | not yet reported |
| 2027-01-01 | `C/wcserr.h`, `C/wcsprintf.h`, `C/wcs.c`, and the `*_ERRMSG()` macros of `C/*.c`; `flavours` | [Prevention, not a fault of 8.10 by itself: GCC and clang now check the arguments of `wcserr_set()`, `wcsprintf()`, and `wcsfprintf()` against the format, and with `-Wformat-security` report a message that is used as a format. An `int` is passed for the axis number in a message of `wcsset()`; it was `ptrdiff_t` for `%d`](https://github.com/astro-rust/wcslib-mirror/commit/3eeb969b3) | not yet reported |
| 2027-01-01 | `C/wcslimits.h`, the files of `C` with a table of messages, status values, or units, `C/GNUmakefile`, `C/test/twcsfix.out`, `C/test/twcssub.out` | [Prevention, not a fault that 8.10 can show: `WCSLIB_TABLE_CHECK()` stops the compilation if one of 25 tables does not have the number of entries that its index allows. It found `fix_linerr[]` in `C/wcsfix.c`, which had no entry for `LINERR_BAD_PARAM`; `cylfix()` cannot reach the entries that were wrong](https://github.com/astro-rust/wcslib-mirror/commit/893f10658) | not yet reported |
| 2027-01-01 | `C/GNUmakefile`, `C/test/fuzzhdr.c` | [Prevention, the library is unchanged: `make fuzz` feeds the header parsers and the functions behind them with random variations of the test headers, while AddressSanitizer and UndefinedBehaviorSanitizer watch. It needs clang with libFuzzer and is not part of `make check`](https://github.com/astro-rust/wcslib-mirror/commit/1116c4b34) | not yet reported |
| 2027-01-01 | `C/wcsbth.l`, `C/wcspih.l`, `C/wcsulex.l`, `C/wcsutrn.l`, `C/fitshdr.l`, `C/tab.c` | [Return an error if memory runs out in the scanners, such as `wcsbth()` and `wcsulexe()`, and in `tabs2x()`; they crashed or returned success](https://github.com/astro-rust/wcslib-mirror/commit/7d62c7478) | not yet reported |
| 2027-01-01 | `C/wcs.c`, `C/wcs.h`, `C/test/twcssub.out` | [wcssub(): return an error if `axes` is a null pointer and `*nsub` exceeds the number of axes](https://github.com/astro-rust/wcslib-mirror/commit/968510477) | not yet reported |
| 2027-01-01 | `C/prj.h` | [Name the arguments of `prjs2x()` and its 28 projections as their description and `C/prj.c` do; the strides were declared as `sxy, spt` instead of `spt, sxy`. The order of the arguments is unchanged](https://github.com/astro-rust/wcslib-mirror/commit/1982579bc) | not yet reported |
| 2027-01-01 | `C/wcs.c` | [`wcss2p()` derives the cube face from the sky position in any axis order](https://github.com/astro-rust/wcslib-mirror/commit/e440946e5) | not yet reported |
| 2027-01-01 | `C/prj.c` | [`xphs2x()` uses the same normalized longitude for the facet and its offset](https://github.com/astro-rust/wcslib-mirror/commit/2a81659b7) | not yet reported |
| 2027-01-01 | `GNUmakefile` | [`make check` and `make tests` report failures in any test subdirectory](https://github.com/astro-rust/wcslib-mirror/commit/92b0a4bad) | not yet reported |
| 2027-01-01 | `C/dis.c`, `C/lin.c` | [diswarp(), linwarp(): sample the start only for a grid size of one](https://github.com/astro-rust/wcslib-mirror/commit/2ee082a7f) | not yet reported |
| 2027-01-01 | `C/dis.c`, `C/lin.c` | [diswarp(), linwarp(): compute the RMS deviation around a running mean](https://github.com/astro-rust/wcslib-mirror/commit/12de5c88c) | not yet reported |
| 2027-01-01 | `C/wcshdr.c` | [wcshdo(): use native SIP or TPV only when both axes use that distortion](https://github.com/astro-rust/wcslib-mirror/commit/95737e07e) | not yet reported |
| 2027-01-01 | `C/wcshdr.c`, `C/wcshdr.h` | [wcshdo(): refuse a table header that would lose a distortion](https://github.com/astro-rust/wcslib-mirror/commit/50f420566) | not yet reported |
| 2027-01-01 | `C/wcsutil.c` | [tabcmp(), wcscompare(): distinguish a missing coordinate from a number at positive tolerance](https://github.com/astro-rust/wcslib-mirror/commit/fd87161da) | not yet reported |

## How the fixes were checked

The program counts below cover the changes through `9e2b5a672`. Each of the eight later changes through
`fd87161da` has a separate before-and-after check.

- Of the 187 changes to the library, 182 have a small standalone program that fails before the change and passes after
  it. It fails with the 8.10 release as well, except for two changes that only repair an earlier one of this branch. For
  three of the 182 the fault shows only with an undefined behaviour sanitizer, at least on some platforms.
- Five have none: a corrected comment in `wcsunits.h`; the names of arguments in `prj.h`; the status in `tabs2x()` and
  `AP_ORDER` in `wcshdo()`, which matter only together with a later change; and the one for TNX and ZPX that was
  withdrawn.
- Not counted are three changes that prevent faults and have no program: the check of the arguments of messages, that of
  the size of tables, and `make fuzz`.
- WCSLIB's C tests passed at `9e2b5a672` (`make check` without PGPLOT and CFITSIO). The expected output has new
  line numbers in error messages and corrected values in `tunits.out`, `tfitshdr.out`, `twcsfix.out`, and `tbth1.out`.
- On macOS the Fortran tests passed with 8.10 and at `9e2b5a672`. The expected output has corrected values in
  `tunits.out` and `tfitshdr.out`, and a larger `ndpmax` in `tdis2.out`.
- Header comparison: one driver runs about 242,000 FITS headers (collected, written for the test, and generated variants,
  valid and damaged) through WCSLIB 8.10 and this branch. Every header whose result differs is attributed to the commits
  that cause it. At `ec5ce0322`, no header that 8.10 handles crashes or times out on the branch. Between `264d898bf` and
  `024f87013`, 25,827 of 242,053 headers differ, all accounted for; for 24,008 of them only the list of rejected
  keyrecords does.
- Reference evaluation: at `ec5ce0322`, 7,079 changed headers had no other reference. They were compared with the FITS
  standard and the documentation, with 8.10 on an equal header in the simplest form, and with an evaluation written from
  the FITS WCS papers and the distortion conventions that shares no code with WCSLIB. 6,678 agree. For 5,039 of them
  that evaluation confirms all positions; for the others the agreement rests on 8.10 with the equal header, or on the
  status or the contents of the struct alone. Five cases were undecided at `ec5ce0322`. At `024f87013` the
  rest frequency agreed with the reference, leaving four variants of one test case without a conclusive result.
- Fuzzing: `make fuzz` (`1116c4b34`) feeds random variations of headers to `wcspih()`, `wcsbth()`, `fitshdr()`, and the
  functions behind them, built with AddressSanitizer and UndefinedBehaviorSanitizer. It starts from the headers in
  `C/test/*.keyrec`. In 10 minutes from those and 1,275 headers of the standalone programs (about 198,000 inputs), the
  branch at `264d898bf` did not stop (three processes, Clang 23.1.8 of LLVM, macOS on arm64).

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
| `CUBEFACE` | `wcss2p()` selects the same face in all axis orders. NaN is an invalid face number, it was taken for face 0 on some systems; the status found before for other axes is kept |
| PCO, CYP | The central meridian of PCO is solved; points beyond the image of the sphere in CYP are flagged; both gave NaN; points with y = 90 or -90 degrees in PCO have their own position, all were given that of the pole with status 0; with bounds checking, which is on by default, those outside the map have status 1, for example x = 180 |
| Spectral axes | The status of invalid elements is kept and returned; `VRAD-V2F`, `VOPT-V2W`, and `ZOPT-V2W` without a rest frequency or wavelength are evaluated, every pixel had the value of the reference point; `-LOG` and `-TAB` are kept when an AIPS type is translated; a relativistic velocity greater than that of light gives NaN with an error status, it was NaN with status 0. This changes a documented statement: `spx.h` allowed "velocities greater than the speed of light" without naming a kind, now only radio and optical ones |
| `LATPOLEa` | If two latitudes of the native pole are equally near to it, such as with CAR, `LATPOLE = 0`, and a negative `CRVAL2`, rounding error chose one of them, so the map could be turned by 180 degrees on another platform. Now it is always the one with the minus sign in equation (8) of WCS Paper II, `u - v` in `celset()`, which 8.10 takes if the distances are computed as equal: the northern one if `LONPOLEa` is 180 degrees from `phi_0`, the southern one if it equals `phi_0`. This is a choice, the paper does not treat the case |
| `CRDERia`, `CSYERia` | Converted to degrees or SI units together with the axis |
| Units | Dimensions of V, F, H, T, G, and Wb corrected; `ohm` is translated to `Ohm`, not the reverse; a blank that denotes multiplication is kept; offset of `ln()` to `log()` corrected |
| `JDREF` | Read by `wcspih()` and `wcsbth()`; it was ignored |
| Numbers in headers | `D` exponents are read (`1.5D2` was 1.5); values beyond the range of a double are rejected |
| Newline in a keyrecord | Read as a blank; it ended the keyrecord, and the rest was taken for another one. Other control characters are handled as before |
| Out of memory | `wcspih()`, `wcsbth()`, `fitshdr()`, `wcsulexe()`, `wcsutrne()`, and `tabs2x()` return an error if one of their own allocations fails; they crashed or returned success. `wcspih()` and `wcsbth()` then return no structs, except that `wcspih()` may return them if it fails on `WATi_m`; `fitshdr()` sets the pointer to the keywords to null if it cannot start. Functions that they call are not covered: `wcstab()`, which both header parsers call for `-TAB` axes, can still crash |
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
| `wcshdo()` for tables with a distortion | Returns status 5 and no header unless the distortion can be written as native TPV. Other distortions were written with image keywords that `wcsbth()` ignores |
| `wcshdo()` for tables | Returns status 5 and no header if a keyword would have more than eight characters, for example `PV2_10A` in column 100, or for an axis above 9 of an image array or a column above 999; the keyword was cut and then belonged to another column, parameter, or representation |
| `wcssub()` | With a null pointer for `axes`, a `*nsub` above the number of axes is an error, status 12; it read memory beyond an array |

Astropy's WCS tests (`pytest --pyargs astropy.wcs`, development version 8.2, built with `ec5ce0322`) pass except for
7 of 699: five use a singular matrix, one expects the old celestial axis types, and one compares the text of the
message of `unitfix()`, which now has its closing quote. All 699 pass with WCSLIB 8.10.
