      PROGRAM PGTEST
*=======================================================================
      INTEGER   AXEN(2), GCODE(2), IC, IERR, j, k, WCS(4)
      DOUBLE PRECISION CDELT(2), CROSS(4,256), CRPIX(2), CRVAL(2),
     *          GRID1(0:10), GRID2(0:10), LATPOL, LIN(19), LNGPOL,
     *          NLDPRM(50), PC(2,2), PROJP(0:9)
      CHARACTER CTYPE(2)*8, IDENTS(3)*80

*     From the prologue of PGWCSL.
      EQUIVALENCE (LIN(4),  CRPIX)
      EQUIVALENCE (LIN(6),  PC)
      EQUIVALENCE (LIN(10), CDELT)
      EQUIVALENCE (NLDPRM(1),  LIN)
      EQUIVALENCE (NLDPRM(20), PROJP)
      EQUIVALENCE (NLDPRM(41), CRVAL)
      EQUIVALENCE (NLDPRM(43), LNGPOL)
      EQUIVALENCE (NLDPRM(44), LATPOL)

      EXTERNAL LNGVEL
      EXTERNAL RADAR
      EXTERNAL PGWCSL
*-----------------------------------------------------------------------
*     Uncomment the following two lines to raise SIGFPE on floating
*     point exceptions for the Sun FORTRAN compiler.  This signal can
*     be caught within 'dbx' by issuing the command "catch FPE".
*#include <f77_floatingpoint.h>
*      call ieee_handler ('set', 'common', SIGFPE_ABORT)
*-----------------------------------------------------------------------
*     Setup.
      AXEN(1) = 512
      AXEN(2) = 512

      CALL PGBEG (0, '/xwindow', 1, 1)
      CALL PGSCR (0, 0.00, 0.00, 0.00)
      CALL PGSCR (1, 1.00, 1.00, 1.00)
      CALL PGSCR (2, 1.00, 1.00, 0.00)
      CALL PGSCR (3, 1.00, 1.00, 1.00)
      CALL PGSCR (4, 0.50, 0.50, 0.80)
      CALL PGSCR (5, 0.80, 0.50, 0.50)
      CALL PGSCR (6, 0.70, 0.70, 0.70)
      CALL PGSCR (7, 0.30, 0.50, 0.30)

      CALL PGASK (.TRUE.)
      CALL PGVSTD ()
      CALL PGWNAD (0.0, 1.0, 0.0, 1.0)
      CALL PGPAGE ()

*-----------------------------------------------------------------------

*     First example: longitude-velocity map.  The y-axis is regularly
*     spaced in frequency but is to be labelled as a true relativistic
*     velocity.  Uses subroutine LNGVEL.

*     Reference pixel coordinates.
      NLDPRM(1) = 1D0
      NLDPRM(2) = 256D0

*     Reference pixel values.
      NLDPRM(3) = 0D0
      NLDPRM(4) = 1.420D9

*     Coordinate increments.
      NLDPRM(5) = 360D0/(AXEN(1)-1)
      NLDPRM(6) = 4D6

*     Rest frequency.
      NLDPRM(7) = 1.420D9

      CALL PGSCH (1.0)
      CALL PGSCI (1)
      CALL PGBOX ('BC', 0.0, 0, 'BC', 0.0, 0)

      CALL PGSCI (1)

      IDENTS(1) = 'longitude (deg)'
      IDENTS(2) = 'velocity (m/s)'
      IDENTS(3) = 'HI line'
      GRID1(1) = 180D0
      GRID2(1) = 0D0
      GCODE(1) = 2
      GCODE(2) = 2
      IC = 0
      CALL PGCRVL (AXEN, IDENTS, 'C ', GCODE, 0D0, 1, GRID1, 1, GRID2,
     *   .FALSE.,  -1, LNGVEL, 1, 1, 7, ' ', 0, NLDPRM, 256, IC,
     *   CROSS, IERR)

      CALL PGSCI (2)
      GCODE(1) = 1
      GCODE(2) = 2
      CALL PGCRVL (AXEN, IDENTS, 'C ', GCODE, 2D0, 0, 0D0, 0, 0D0,
     *   .FALSE., 0, LNGVEL, 1, 1, 7, ' ', 0D0, NLDPRM, 256, IC, CROSS,
     *   IERR)

*     write (6, 10) ((cross(j,k), j=1,4), k=1,ic)
*10   format (f5.1,f12.5,f5.1,1p,g15.5,0p)
*     write (6, 20) cross(1,ic+1), cross(2,ic+1)
*20   format ('Separability indices: ',2f10.4)

      CALL PGPAGE ()

*-----------------------------------------------------------------------
 
*     Second example: azimuth-frequency scan.  This sort of output
*     might be obtained from an antenna which scans in azimuth with a
*     receiver which scans simultaneously in frequency.  It illustrates
*     the use of cyclic axes.  Subroutine RADAR returns the azimuth in
*     the range 0 - 720 degrees but PGCRVL is set to normalize this to
*     two cycles of 0 - 360 degrees.

*     Reference pixel coordinates.
      NLDPRM(1) = 0.5D0
      NLDPRM(2) = 0.5D0
 
*     Reference pixel values.
      NLDPRM(3) = 0D0
      NLDPRM(4) = 1420D0
 
*     Coordinate increments.
      NLDPRM(5) = 720D0/(AXEN(1)+1)
      NLDPRM(6) = 1D0

*     Rate of change of NLDPRM(4) with x-pixel.
      NLDPRM(7) = -1D0
 
      CALL PGSCH (1.0)
      CALL PGSCI (1)
      CALL PGBOX ('BC', 0.0, 0, 'BC', 0.0, 0)
 
      CALL PGSCI (1)
 
      IDENTS(1) = 'azimuth (deg)'
      IDENTS(2) = 'frequency (MHz)'
      IDENTS(3) = 'Radar scan'
      GRID1(1) = 0D0
      GRID2(1) = 0D0
      GCODE(1) = 2
      GCODE(2) = 2
      IC = 0
      CALL PGCRVL (AXEN, IDENTS, 'A ', GCODE, 0D0, 0, GRID1, 0, GRID2,
     *   .FALSE., 0, RADAR, 1, 1, 7, ' ', 0, NLDPRM, 256, IC, CROSS,
     *   IERR)
*     2021

      CALL PGPAGE ()

*-----------------------------------------------------------------------

*     Third example: A simple SIN projection using PGWCSL and WCSLIB
*     to demonstrate sexagesimal axis labelling.
      CTYPE(1) = 'RA---SIN'
      CTYPE(2) = 'DEC--SIN'
 
      CRPIX(1) = 256D0
      CRPIX(2) = 256D0
 
      PC(1,1) = 1D0
      PC(1,2) = 0D0
      PC(2,1) = 0D0
      PC(2,2) = 1D0
 
      CDELT(1) = -1D0/360D0
      CDELT(2) =  1D0/360D0

      CRVAL(1) =   0D0
      CRVAL(2) = -85D0
      LNGPOL = 999D0
      LATPOL = 999D0

*     Set parameters for an NCP projection.
      PROJP(1)  = 0D0
      PROJP(2)  = COSD(CRVAL(2))/SIND(CRVAL(2))

      IDENTS(1) = 'Right ascension'
      IDENTS(2) = 'Declination'
      IDENTS(3) = 'WCS SIN projection'
      GCODE(1) = 2
      GCODE(2) = 2
 
*     Draw celestial grid letting PGCRVL choose the increments.
      CALL PGSCI (7)
      CALL PGSCH (0.8)
      IC = 0
      CALL PGBOX ('BC', 0.0, 0, 'BC', 0.0, 0)
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 0, 0D0, 0, 0D0,
     *   .FALSE., 0, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)
 
      CALL PGPAGE ()

*-----------------------------------------------------------------------

*     Fourth example: Conic equal area.  Uses PGWCSL and WCSLIB.
*     This demonstrates some of the nasty things that can happen with
*     general curvilinear coordinate systems.
      CTYPE(1) = 'RA---COE'
      CTYPE(2) = 'DEC--COE'
 
      CRPIX(1) = 256D0
      CRPIX(2) = 256D0
 
      PC(1,1) = 1D0
      PC(1,2) = 0D0
      PC(2,1) = 0D0
      PC(2,2) = 1D0
 
      CDELT(1) = -1D0/3D0
      CDELT(2) =  1D0/3D0
 
*     Middle latitude and offset from standard parallels.
      PROJP(1)  = 60D0
      PROJP(2)  = 15D0

      CALL PGSCH (1.0)
      CALL PGSCI (1)
      CALL PGBOX ('BC', 0.0, 0, 'BC', 0.0, 0)

      IDENTS(1) = 'longitude (deg)'
      IDENTS(2) = 'latitude (deg)'
      IDENTS(3) = 'WCS conic equal area projection'
      GCODE(1) = 2
      GCODE(2) = 2

*     Draw celestial grid letting PGCRVL choose the increments.
      CRVAL(1) = 90D0
      CRVAL(2) = 30D0
      LNGPOL = 150D0
      LATPOL = 999D0
 
      CALL PGSCI (2)
      CALL PGSCH (0.8)
      IC = 0
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 0, 0D0, 0, 0D0,
     *   .TRUE., 0, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     Native grid in green (delineates boundary).
      CRVAL(1) =  0D0
      CRVAL(2) = 60D0
      LNGPOL = 999D0
      LATPOL = 999D0
 
      GRID1(1) = -180D0
      GRID1(2) =  180D0
      GRID2(1) =  -90D0
      GRID2(2) =   90D0
      CALL PGSCI (7)
      IC = 0
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 2, GRID1, 2, GRID2,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)
 
      CALL PGPAGE ()

*-----------------------------------------------------------------------

*     Fifth example: Polyconic with colour-coded grid.  Uses PGWCSL and
*     WCSLIB for a virtuoso performance.  This example illustrates
*     basic management of the axis-crossing table.
      CTYPE(1) = 'RA---PCO'
      CTYPE(2) = 'DEC--PCO'

      CRPIX(1) = 192D0
      CRPIX(2) = 640D0

*     Rotate 30 degrees, just because it's Friday.
      PC(1,1) =  COSD(30D0)
      PC(1,2) =  SIND(30D0)
      PC(2,1) = -SIND(30D0)
      PC(2,2) =  COSD(30D0)

      CDELT(1) = -1D0/5D0
      CDELT(2) =  1D0/5D0

      CALL PGSCH (1.0)
      CALL PGSCI (1)
      CALL PGBOX ('BC', 0.0, 0, 'BC', 0.0, 0)

*     Draw celestial grid.
      CRVAL(1) = 332D0
      CRVAL(2) =  40D0
      LNGPOL = -30D0
      LATPOL = 999D0

      IDENTS(1) = 'longitude (deg)'
      IDENTS(2) = 'latitude (deg)'
      IDENTS(3) = 'WCS polyconic projection'

*     Tick marks every 5 degrees.
      CALL PGSCI (6)
      GCODE(1) = 1
      GCODE(2) = 1
      IC = 0
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, -2D0, 0, 5D0, 0, 5D0,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     Resetting the table index to zero causes information about the
*     tick marks to be discarded.
      IC = 0

*     Primary meridian and equator in yellow.
      GRID1(1) = 0D0
      GRID2(1) = 0D0
      CALL PGSCI (2)
      GCODE(1) = 2
      GCODE(2) = 2
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 1, GRID1, 1, GRID2,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     At this point the axis-crossing table will have entries for the
*     primary meridian and equator.  Labelling was deferred in the
*     previous call, and the table is passed intact on the second call
*     to accumulate further axis-crossings.

*     90 degree meridians and poles in white.
      GRID1(1) =  90D0
      GRID1(2) = 180D0
      GRID1(3) = 270D0
      GRID2(1) = -90D0
      GRID2(2) =  90D0
      CALL PGSCI (3)
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 3, GRID1, 2, GRID2,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     First set of 15 degree meridians and parallels in blue.
      GRID1(1) =  15D0
      GRID1(2) =  60D0
      GRID1(3) = 105D0
      GRID1(4) = 150D0
      GRID1(5) = 195D0
      GRID1(6) = 240D0
      GRID1(7) = 285D0
      GRID1(8) = 330D0
      GRID2(1) = -75D0
      GRID2(2) = -30D0
      GRID2(3) =  15D0
      GRID2(4) =  60D0
      CALL PGSCI (4)
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 8, GRID1, 4, GRID2,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     Second set of 15 degree meridians and parallels in red.
      GRID1(1) =  30D0
      GRID1(2) =  75D0
      GRID1(3) = 120D0
      GRID1(4) = 165D0
      GRID1(5) = 210D0
      GRID1(6) = 255D0
      GRID1(7) = 300D0
      GRID1(8) = 345D0
      GRID2(1) = -60D0
      GRID2(2) = -15D0
      GRID2(3) =  30D0
      GRID2(4) =  75D0
      CALL PGSCH (0.9)
      CALL PGSCI (5)
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 8, GRID1, 4, GRID2,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     The axis-crossing table has now accumulated information for all of
*     the preceding meridians and parallels but no labels have been
*     produced.  It will acquire information for the the next set of
*     meridians and parallels before being processed by this call to
*     PGCRVL which finally produces the labels.  It will zero the table
*     index on return.

*     45 degree meridians and parallels in grey.
      GRID1(1) =  45D0
      GRID1(2) = 135D0
      GRID1(3) = 225D0
      GRID1(4) = 315D0
      GRID2(1) = -45D0
      GRID2(2) =  45D0
      CALL PGSCI (6)
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 4, GRID1, 2, GRID2,
     *   .TRUE., 2333, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*     Native grid in green (delineates boundary).
      GRID1(1) = -180D0
      GRID1(2) =  180D0
      GRID2(1) = -999D0
      CRVAL(1) = 0D0
      CRVAL(2) = 0D0
      LNGPOL = 999D0
      LATPOL = 999D0
      CALL PGSCI (7)
      CALL PGCRVL (AXEN, IDENTS, 'AB', GCODE, 0D0, 2, GRID1, 1, GRID2,
     *   .TRUE., -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC,
     *   CROSS, IERR)

*-----------------------------------------------------------------------

      CALL PGEND ()


      END
