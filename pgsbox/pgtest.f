      PROGRAM PGTEST
*=======================================================================
      INTEGER   AXEN(2), GCODE(2), IC, IERR, j, k, WCS(4)
      DOUBLE PRECISION CDELT(2), CROSS(4,256), CRPIX(2), CRVAL(2),
     *          GRID1(0:10), GRID2(0:10), LATPOL, LIN(19), LNGPOL,
     *          NLDPRM(50), PC(2,2), PROJP(0:9)
      CHARACTER CTYPE(2)*8

*     From the prologue of PGWCSL.
      EQUIVALENCE (LIN(4),  CRPIX)
      EQUIVALENCE (LIN(6),  PC)
      EQUIVALENCE (LIN(10), CDELT)
      EQUIVALENCE (NLDPRM(1),  LIN)
      EQUIVALENCE (NLDPRM(20), PROJP)
      EQUIVALENCE (NLDPRM(41), CRVAL)
      EQUIVALENCE (NLDPRM(43), LNGPOL)
      EQUIVALENCE (NLDPRM(44), LATPOL)

      EXTERNAL PGWCSL
      EXTERNAL LNGVEL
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
      CALL PGLAB ('longitude (deg)', 'velocity (m/s)', 'HI line')

      CALL PGSCI (1)
      GRID1(1) = 180D0
      GRID2(1) = 0D0
      GCODE(1) = 2
      GCODE(2) = 2
      IC = 0
      CALL PGCRVL (AXEN, 'A ', GCODE, 0D0, 1, GRID1, 1, GRID2, .FALSE., 
     *   -1, LNGVEL, 1, 1, 7, ' ', 0D0, NLDPRM, 256, IC, CROSS, IERR)

      CALL PGSCI (2)
      GCODE(1) = 1
      GCODE(2) = 2
      CALL PGCRVL (AXEN, 'A ', GCODE, 2D0, 0, 0D0, 0, 0D0, .FALSE.,
     *   21, LNGVEL, 1, 1, 7, ' ', 0D0, NLDPRM, 256, IC, CROSS, IERR)

      write (6, 10) ((cross(j,k), j=1,4), k=1,ic)
 10   format (f5.1,f12.5,f5.1,1p,g15.5,0p)
      write (6, 20) cross(1,ic+1), cross(2,ic+1)
 20   format ('Separability indices: ',2f10.4)

      CALL PGPAGE ()

*-----------------------------------------------------------------------

*     Second example: Conic equal area.  Uses PGWCSL and WCSLIB.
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
      CALL PGLAB ('', '', 'WCS conic equal area projection')

      GCODE(1) = 2
      GCODE(2) = 2

*     Draw celestial grid letting PGCRVL choose the increments.
      CRVAL(1) = 90D0
      CRVAL(2) = 30D0
      LNGPOL = 150D0
      LATPOL = 999D0
 
      CALL PGSCI (2)
      CALL PGSCH (0.5)
      IC = 0
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 0, 0D0, 0, 0D0, .TRUE.,
     *   1221, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

      write (6, 10) ((cross(j,k), j=1,4), k=1,ic)
      write (6, 20) cross(1,ic+1), cross(2,ic+1)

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
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 2, GRID1, 2, GRID2, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)
 
      CALL PGPAGE ()

*-----------------------------------------------------------------------

*     Third example: Polyconic with colour-coded grid.  Uses PGWCSL and
*     WCSLIB for a virtuoso performance.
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

*     These axis labels are contentious.
      CALL PGSCH (1.0)
      CALL PGSCI (1)
      CALL PGBOX ('BC', 0.0, 0, 'BC', 0.0, 0)
      CALL PGLAB ('longitude', 'latitude', 'WCS polyconic projection')

*     Draw celestial grid.
      CRVAL(1) = -28D0
      CRVAL(2) =  40D0
      LNGPOL = -30D0
      LATPOL = 999D0

*     Tick marks every 5 degrees.
      CALL PGSCI (6)
      GCODE(1) = 1
      GCODE(2) = 1
      IC = 0
      CALL PGCRVL (AXEN, 'AA', GCODE, 2D0, 0, 5D0, 0, 5D0, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

*     Primary meridian and equator in yellow.
      GRID1(1) = 0D0
      GRID2(1) = 0D0
      CALL PGSCI (2)
      GCODE(1) = 2
      GCODE(2) = 2
      IC = 0
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 1, GRID1, 1, GRID2, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

*     90 degree meridians and poles in white.
      GRID1(1) =  90D0
      GRID1(2) = 180D0
      GRID1(3) = 270D0
      GRID2(1) = -90D0
      GRID2(2) =  90D0
      CALL PGSCI (3)
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 3, GRID1, 2, GRID2, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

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
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 8, GRID1, 4, GRID2, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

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
      CALL PGSCH (0.7)
      CALL PGSCI (5)
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 8, GRID1, 4, GRID2, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

*     45 degree meridians and parallels in grey.
      GRID1(1) =  45D0
      GRID1(2) = 135D0
      GRID1(3) = 225D0
      GRID1(4) = 315D0
      GRID2(1) = -45D0
      GRID2(2) =  45D0
      CALL PGSCI (6)
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 4, GRID1, 2, GRID2, .TRUE.,
     *   2121, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

      write (6, 10) ((cross(j,k), j=1,4), k=1,ic)
      write (6, 20) cross(1,ic+1), cross(2,ic+1)

*     Native grid in green (delineates boundary).
      GRID1(1) = -180D0
      GRID1(2) =  180D0
      GRID2(1) = -999D0
      CRVAL(1) = 0D0
      CRVAL(2) = 0D0
      LNGPOL = 999D0
      LATPOL = 999D0
      CALL PGSCI (7)
      IC = 0
      CALL PGCRVL (AXEN, 'AA', GCODE, 0D0, 2, GRID1, 1, GRID2, .TRUE.,
     *   -1, PGWCSL, 16, 4, 50, CTYPE, WCS, NLDPRM, 256, IC, CROSS,
     *   IERR)

*-----------------------------------------------------------------------

      CALL PGEND ()


      END
