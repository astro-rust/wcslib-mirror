Make function interface independent of WCSLIB.  E.g. vel vs ra.

*=======================================================================
*
*   PGWCSL draws and labels a celestial coordinate grid.
*
*   Given:
*      AXEN     I(2)     Number of pixels on each axis of the image.
*
*      CTYPE    C(2)*8   Coordinate axis types corresponding to the FITS
*                        CTYPEn header cards.
*
*      CRPIX    D(2)     Coordinate reference pixels corresponding to
*                        the FITS CRPIXn header cards.
*
*      PC       D(2,2)   Linear transformation matrix corresponding to
*                        the FITS PCiiijjj header cards.
*
*      CDELT    D(2)     Coordinate increments corresponding to the
*                        FITS CDELTn header cards.
*
*      CRVAL    D(2)     Coordinate reference values corresponding to
*                        the FITS CRVALn header cards.
*
*      LNGPOL   D        Native longitude and latitude of the pole of
*      LATPOL   D        the celestial coordinate system, corresponding
*                        to the FITS LONGPOLE and LATPOLE header cards.
*
*      PROJP    D(0:9)   Projection parameters corresponding to the FITS
*                        PROJPn header cards.
*
*      GRIDSP   D        Grid spacing, degrees.  If zero, find a
*                        suitable value.
*
*   Returned:
*      IERR     I        Error status
*                           0: Success.
*                           1: Invalid coordinate transformation
*                              parameters.
*                           2: Invalid projection parameters.
*                           3: Invalid world coordinate.
*                           4: Invalid linear transformation parameters.
*
*   Notes
*   -----
*    1)
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   $Id: pgcrvl.f,v 1.1 1996/12/18 06:41:22 mcalabre Exp $
*=======================================================================
      SUBROUTINE PGWCSL (AXEN, CTYPE, CRPIX, PC, CDELT, CRVAL, LNGPOL,
     *   LATPOL, PROJP, GRIDSP, IERR)
*-----------------------------------------------------------------------
      INTEGER   BUFSIZ
      PARAMETER (BUFSIZ = 2048)

      INTEGER   AXEN(2), IERR, ILAT, ILNG, IPIX, JPIX, NLAT, NLNG, NP,
     *          WCS(0:3)
      REAL      WPIX(4), XR(BUFSIZ), YR(BUFSIZ)
      DOUBLE PRECISION CDELT(2), CEL(10), CRPIX(2), CRVAL(2), DLAT,
     *          DLNG, GRID, GRIDSP, IMGCRD(2), LAT(2), LATPOL, LIN(19),
     *          LNG(2), LNGPOL, NCRVAL(2), NTV(10), PC(2,2), PHI,
     *          PIXCRD(2), PRJ(0:20), PROJP(0:9), PRVPHI, THETA, TMP,
     *          WORLD(2)
      CHARACTER CTYPE(2)*8

*     Parameter which controls the number of grid lines.
      INTEGER QUANT
      PARAMETER (QUANT = 12)

*     Number of steps per grid interval.
      INTEGER GSTEP
      PARAMETER (GSTEP = 20)
*-----------------------------------------------------------------------
*  Initialize.
*     Spherical coordinate transformation coefficients.
      CEL(1)  = CRVAL(1)
      CEL(2)  = CRVAL(2)
      CEL(3)  = LNGPOL
      CEL(4)  = LATPOL
      CEL(5)  = 0

*     Spherical projection coefficients.
      PRJ(0)  = PROJP(0)
      PRJ(1)  = PROJP(1)
      PRJ(2)  = PROJP(2)
      PRJ(3)  = PROJP(3)
      PRJ(4)  = PROJP(4)
      PRJ(5)  = PROJP(5)
      PRJ(6)  = PROJP(6)
      PRJ(7)  = PROJP(7)
      PRJ(8)  = PROJP(8)
      PRJ(9)  = PROJP(9)
      PRJ(10) = 0D0
      PRJ(11) = 0D0

*     Linear transformation coefficients.
      LIN(1)  = 0
      LIN(2)  = 2
      LIN(3)  = 2
      LIN(4)  = CRPIX(1)
      LIN(5)  = CRPIX(2)
      LIN(6)  = PC(1,1)
      LIN(7)  = PC(2,1)
      LIN(8)  = PC(1,2)
      LIN(9)  = PC(2,2)
      LIN(10) = CDELT(1)
      LIN(11) = CDELT(2)

*     Deal with WCS initialization errors here.
      CALL WCSSET (2, CTYPE, WCS, IERR)
*     Quick return for now.
      IF (IERR.NE.0) RETURN


*  Find longitude and latitude ranges.
*     Coarse search to find approximate ranges.
      LNG(1) =  999D0
      LNG(2) = -999D0
      LAT(1) =  999D0
      LAT(2) = -999D0

*     Decimate the image.
      DO 20 IPIX = 1, AXEN(1), 10
         PIXCRD(1) = DBLE(IPIX)
         DO 10 JPIX = 1, AXEN(2), 10
            PIXCRD(2) = DBLE(JPIX)
            CALL WCSREV (CTYPE, WCS, PIXCRD, LIN, IMGCRD, PRJ, PHI,
     *         THETA, CRVAL, CEL, WORLD, IERR)
            IF (IERR.NE.0) GO TO 10

            IF (WORLD(WCS(1)).LT.LNG(1)) LNG(1) = WORLD(WCS(1))
            IF (WORLD(WCS(1)).GT.LNG(2)) LNG(2) = WORLD(WCS(1))
            IF (WORLD(WCS(2)).LT.LAT(1)) LAT(1) = WORLD(WCS(2))
            IF (WORLD(WCS(2)).GT.LAT(2)) LAT(2) = WORLD(WCS(2))
 10      CONTINUE
 20   CONTINUE

      IF (LAT(1).LT.-90D0) LAT(1) = -90D0
      IF (LAT(2).GT.+90D0) LAT(2) = +90D0

      GRID = GRIDSP
      IF (GRID.EQ.0D0) THEN
*        Choose an appropriate grid spacing.
         DLNG = LNG(2) - LNG(1)
         DLAT = LAT(2) - LAT(1)
         GRID = MIN(DLNG, DLAT)/QUANT
         IF (GRID.GE.1D0) THEN
            IF (GRID.LE.1.5D0) THEN
               GRID = 1D0
            ELSE IF (GRID.LT.3D0) THEN
               GRID = 2D0
            ELSE IF (GRID.LT.7D0) THEN
               GRID = 5D0
            ELSE IF (GRID.LT.12D0) THEN
               GRID = 10D0
            ELSE
               GRID = 15D0
            END IF
         END IF
      END IF

*     Fine tune the end points.
      TMP = AINT(LNG(1)/GRID)*GRID
      IF (TMP.GT.LNG(1)) TMP = TMP - GRID
      LNG(1) = TMP - GRID
      TMP = AINT(LNG(2)/GRID)*GRID
      IF (TMP.LT.LNG(2)) TMP = TMP + GRID
      LNG(2) = TMP + GRID
      
      TMP = AINT(LAT(1)/GRID)*GRID
      IF (TMP.GT.LAT(1)) TMP = TMP - GRID
      LAT(1) = TMP - GRID
      IF (LAT(1).LT.-90D0) LAT(1) = LAT(1) + GRID
      TMP = AINT(LAT(2)/GRID)*GRID
      IF (TMP.LT.LAT(2)) TMP = TMP + GRID
      LAT(2) = TMP + GRID
      IF (LAT(2).GT.+90D0) LAT(2) = LAT(2) - GRID

      DLNG = LNG(2) - LNG(1)
      DLAT = LAT(2) - LAT(1)


*  Draw the grid.
*     Rescale PGPLOT window to pixels.
      CALL PGQWIN (WPIX(1), WPIX(2), WPIX(3), WPIX(4))
      CALL PGSWIN (0.5, AXEN(1)+0.5, 0.5, AXEN(2)+0.5)

*     Draw meridians.
      NLNG = NINT(DLNG/GRID)
      DO 40 ILNG = 0, NLNG
         WORLD(WCS(1)) = LNG(1) + ILNG*GRID

         NP = 0
         NLAT = GSTEP*NINT(DLAT/GRID)
         DO 30 ILAT = 0, NLAT
            WORLD(WCS(2)) = LAT(1) + ILAT*(GRID/GSTEP)
            IF (WORLD(WCS(2)).GT.90D0) WORLD(WCS(2)) = 90D0
            CALL WCSFWD (CTYPE, WCS, WORLD, CRVAL, CEL, PHI, THETA,
     *         PRJ, IMGCRD, LIN, PIXCRD, IERR)
*           Ignore IERR for now.

            IF (NP.GT.0) THEN
               IF (ABS(PHI-PRVPHI).GT.30D0) THEN
*                 Rough truncation for now.
                  IF (NP.GT.1) CALL PGLINE(NP, XR, YR)
                  NP = 0
               END IF
            END IF
            PRVPHI = PHI

            IF (NP.EQ.BUFSIZ) THEN
               CALL PGLINE(NP, XR, YR)
               NP = 1
               XR(1) = XR(BUFSIZ)
               YR(1) = YR(BUFSIZ)
            END IF

            NP = NP + 1
            XR(NP) = PIXCRD(1)
            YR(NP) = PIXCRD(2)
 30      CONTINUE
         CALL PGLINE(NP, XR, YR)
 40   CONTINUE

*     Draw parallels.
      NLAT = NINT(DLAT/GRID)
      DO 60 ILAT = 0, NLAT
         WORLD(WCS(2)) = LAT(1) + ILAT*GRID
 
         NP = 0
         NLNG = GSTEP*NINT(DLNG/GRID)
         DO 50 ILNG = 0, NLNG
            WORLD(WCS(1)) = LNG(1) + ILNG*(GRID/GSTEP)
            CALL WCSFWD (CTYPE, WCS, WORLD, CRVAL, CEL, PHI, THETA,
     *         PRJ, IMGCRD, LIN, PIXCRD, IERR)
*           Ignore IERR for now.
 
            IF (NP.GT.0) THEN
               IF (ABS(PHI-PRVPHI).GT.30D0) THEN
*                 Rough truncation for now.
                  IF (NP.GT.1) CALL PGLINE(NP, XR, YR)
                  NP = 0
               END IF
            END IF
            PRVPHI = PHI

            IF (NP.EQ.BUFSIZ) THEN
               CALL PGLINE(NP, XR, YR)
               NP = 1
               XR(1) = XR(BUFSIZ)
               YR(1) = YR(BUFSIZ)
            END IF
 
            NP = NP + 1
            XR(NP) = PIXCRD(1)
            YR(NP) = PIXCRD(2)
 50      CONTINUE
         CALL PGLINE(NP, XR, YR)
 60   CONTINUE


*  Draw the map boundary.
*     Get parameters for native coordinates.
      PIXCRD(1) = CRPIX(1)
      PIXCRD(2) = CRPIX(2)
      CALL WCSREV (CTYPE, WCS, PIXCRD, LIN, IMGCRD, PRJ, PHI, THETA,
     *   CRVAL, CEL, WORLD, IERR)
      NCRVAL(1) = PHI
      NCRVAL(2) = THETA

*     Assume non-zenithal for now.
      NTV(1) = 0D0
      NTV(2) = 0D0
      NTV(3) = 999D0
      NTV(4) = 999D0
      NTV(5) = 0D0

*     Draw the outer meridians.
      DO 80 ILNG = -180, 180, 360
         WORLD(WCS(1)) = DBLE(ILNG)
 
         NP = 0
         NLAT = GSTEP*NINT(180D0/GRID)
         DO 70 ILAT = 0, NLAT
            WORLD(WCS(2)) = -90D0 + ILAT*(GRID/GSTEP)
            IF (WORLD(WCS(2)).GT.90D0) WORLD(WCS(2)) = 90D0
            CALL WCSFWD (CTYPE, WCS, WORLD, NCRVAL, NTV, PHI, THETA,
     *         PRJ, IMGCRD, LIN, PIXCRD, IERR)
*           Ignore IERR for now.
 
            IF (NP.EQ.BUFSIZ) THEN
               CALL PGLINE(NP, XR, YR)
               NP = 1
               XR(1) = XR(BUFSIZ)
               YR(1) = YR(BUFSIZ)
            END IF
 
            NP = NP + 1
            XR(NP) = PIXCRD(1)
            YR(NP) = PIXCRD(2)
 70      CONTINUE
         CALL PGLINE(NP, XR, YR)
 80   CONTINUE

*     Draw poles.
      DO 100 ILAT = -90, 90, 180
         WORLD(WCS(2)) = DBLE(ILAT)
 
         NP = 0
         NLNG = GSTEP*NINT(360D0/GRID)
         DO 90 ILNG = 0, NLNG
            WORLD(WCS(1)) = LNG(1) + ILNG*(GRID/GSTEP)
            CALL WCSFWD (CTYPE, WCS, WORLD, NCRVAL, NTV, PHI, THETA,
     *         PRJ, IMGCRD, LIN, PIXCRD, IERR)
*           Ignore IERR for now.
 
            IF (NP.EQ.BUFSIZ) THEN
               CALL PGLINE(NP, XR, YR)
               NP = 1
               XR(1) = XR(BUFSIZ)
               YR(1) = YR(BUFSIZ)
            END IF
 
            NP = NP + 1
            XR(NP) = PIXCRD(1)
            YR(NP) = PIXCRD(2)
 90      CONTINUE
         CALL PGLINE(NP, XR, YR)
 100  CONTINUE


*  Clean up.
*     Restore PGPLOT window scale.
      CALL PGSWIN (WPIX(1), WPIX(2), WPIX(3), WPIX(4))

      RETURN
      END
