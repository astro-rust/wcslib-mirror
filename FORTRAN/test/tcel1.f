*=======================================================================
*
*   WCSLIB 3.5 - an implementation of the FITS WCS convention.
*   Copyright (C) 1995-2004, Mark Calabretta
*
*   This program is free software; you can redistribute it and/or modify
*   it under the terms of the GNU General Public License as published by
*   the Free Software Foundation; either version 2 of the License, or
*   (at your option) any later version.
*
*   This program is distributed in the hope that it will be useful, but
*   WITHOUT ANY WARRANTY; without even the implied warranty of
*   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
*   General Public License for more details.
*
*   You should have received a copy of the GNU General Public License
*   along with this library; if not, write to the Free Software
*   Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
*
*   Correspondence concerning WCSLIB may be directed to:
*      Internet email: mcalabre@atnf.csiro.au
*      Postal address: Dr. Mark Calabretta
*                      Australia Telescope National Facility, CSIRO
*                      PO Box 76
*                      Epping NSW 1710
*                      AUSTRALIA
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   http://www.atnf.csiro.au/~mcalabre/index.html
*   $Id: tcel1.f,v 3.5 2004/06/28 04:50:48 mcalabre Exp $
*=======================================================================

      PROGRAM TCEL1
*-----------------------------------------------------------------------
*
*   tcel1 tests the spherical projection driver routines supplied with
*   WCSLIB by drawing native and celestial coordinate graticules for
*   Bonne's projection.
*
*-----------------------------------------------------------------------
      INTEGER   CI, CRVAL1, CRVAL2, ILAT, ILNG, J, K, LATPOL, LNGPOL,
     :          STAT(361), STATUS
      REAL      XR(512), YR(512)
      DOUBLE PRECISION LAT(181), LNG(361), PHI(361), REF(4), THETA(361),
     :          X(361), Y(361)
      CHARACTER TEXT*72

      INCLUDE 'cel.inc'
      INCLUDE 'prj.inc'
      INTEGER   CEL(CELLEN)
      INTEGER   PRJ(PRJLEN)
*-----------------------------------------------------------------------
      WRITE (6, 10)
 10   FORMAT (/,'Testing WCSLIB celestial coordinate transformation ',
     :          'routines',/,
     :          '---------------------------------------------------',
     :          '--------')

*     Initialize.
      STATUS = CELINI (CEL)

*     Set up Bonne's projection with conformal latitude at +35.
      STATUS = CELGET (CEL, CEL_PRJ, PRJ)
      STATUS = PRJPUT (PRJ, PRJ_CODE, 'BON', 0)
      STATUS = PRJPUT (PRJ, PRJ_PV, 35D0, 1)
      STATUS = CELPUT (CEL, CEL_PRJ, PRJ)

*     PGPLOT initialization.
      CALL PGBEG (0, '/xwindow', 1, 1)

*     Define pen colours.
      CALL PGSCR (0, 0.00, 0.00, 0.00)
      CALL PGSCR (1, 1.00, 1.00, 0.00)
      CALL PGSCR (2, 1.00, 1.00, 1.00)
      CALL PGSCR (3, 0.50, 0.50, 0.80)
      CALL PGSCR (4, 0.80, 0.50, 0.50)
      CALL PGSCR (5, 0.80, 0.80, 0.80)
      CALL PGSCR (6, 0.50, 0.50, 0.80)
      CALL PGSCR (7, 0.80, 0.50, 0.50)
      CALL PGSCR (8, 0.30, 0.50, 0.30)

*     Define PGPLOT viewport.
      CALL PGENV (-180.0, 180.0, -90.0, 140.0, 1, -2)

*     Loop over CRVAL1, CRVAL2, LONPOLE and LATPOLE.
      CRVAL1 = -180
      DO 180 CRVAL2 = -90, 90, 30
         DO 170 LNGPOL = -180, 180, 30
            DO 160 LATPOL = -1, 1, 2
*              For the celestial graticule, set the celestial
*              coordinates of the reference point of the projection
*              (which for Bonne's projection is at the intersection of
*              the native equator and prime meridian), the native
*              longitude of the celestial pole, and extra information
*              needed to determine the celestial latitude of the native
*              pole.  These correspond to FITS keywords CRVAL1, CRVAL2,
*              LONPOLE, and LATPOLE.
               STATUS = CELPUT (CEL, CEL_FLAG, 0, 0)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(CRVAL1), 1)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(CRVAL2), 2)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(LNGPOL), 3)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(LATPOL), 4)

*              Skip invalid values of LONPOLE.
               STATUS = CELSET (CEL)
               IF (STATUS.NE.0) GO TO 160

*              Skip redundant values of LATPOLE.
               STATUS = CELGET (CEL, CEL_REF, REF)
               IF (LATPOL.EQ.1 .AND. ABS(REF(4)).LT.0.1D0) GO TO 160

*              Buffer PGPLOT output.
               CALL PGBBUF ()
               CALL PGERAS ()

*              Write a descriptive title.
               TEXT = 'Bonne''s projection (BON) - 15 degree graticule'
               WRITE (6, '(/,A)') TEXT
               CALL PGTEXT (-180.0, -100.0, TEXT)

               WRITE (TEXT, 20) REF(1), REF(2)
 20            FORMAT ('centred on celestial coordinates (',F7.2,
     :                 ',', F6.2,')')
               WRITE (6, '(A)') TEXT
               CALL PGTEXT (-180.0, -110.0, TEXT)

               WRITE (TEXT, 30) REF(3), REF(4)
 30            FORMAT ('with north celestial pole at native ',
     :            'coordinates (',F7.2,',',F7.2,')')
               WRITE (6, '(A)') TEXT
               CALL PGTEXT (-180.0, -120.0, TEXT)


*              Draw the native graticule faintly in the background.
               CALL PGSCI (8)

*              Reference angles for the native graticule.
               STATUS = CELPUT (CEL, CEL_FLAG, 0, 0)
               STATUS = CELPUT (CEL, CEL_REF,   0D0, 1)
               STATUS = CELPUT (CEL, CEL_REF,   0D0, 2)
               STATUS = CELPUT (CEL, CEL_REF, 999D0, 3)
               STATUS = CELPUT (CEL, CEL_REF, 999D0, 4)

*              Draw native meridians of longitude.
               ILAT = -90
               DO 40 J = 1, 181
                  LAT(J) = DBLE(ILAT)
                  ILAT = ILAT + 1
 40            CONTINUE

               DO 60 ILNG = -180, 180, 15
                  LNG(1) = DBLE(ILNG)
                  IF (ILNG.EQ.-180) LNG(1) = -179.99D0
                  IF (ILNG.EQ.+180) LNG(1) = +179.99D0

*                 Dash the longitude of the celestial pole.
                  IF (MOD(ILNG-LNGPOL,360).EQ.0) THEN
                     CALL PGSLS (2)
                     CALL PGSLW (5)
                  END IF

                  STATUS = CELS2X (CEL, 1, 181, 1, 1, LNG, LAT, PHI,
     :                             THETA, X, Y, STAT)

                  K = 0
                  DO 50 J = 1, 181
                     IF (STAT(J).NE.0) THEN
                        IF (K.GT.1) CALL PGLINE (K, XR, YR)
                        K = 0
                        GO TO 50
                     END IF

                     K = K + 1
                     XR(K) = -X(J)
                     YR(K) =  Y(J)
 50               CONTINUE

                  CALL PGLINE (K, XR, YR)
                  CALL PGSLS (1)
                  CALL PGSLW (1)
 60            CONTINUE

*              Draw native parallels of latitude.
               LNG(1)   = -179.99D0
               LNG(361) = +179.99D0
               ILNG = -179
               DO 70 J = 2, 360
                  LNG(J) = DBLE(ILNG)
                  ILNG = ILNG + 1
 70            CONTINUE

               DO 90 ILAT = -90, 90, 15
                  LAT(1) = DBLE(ILAT)

                  STATUS = CELS2X (CEL, 361, 1, 1, 1, LNG, LAT, PHI,
     :                             THETA, X, Y, STAT)

                  K = 0
                  DO 80 J = 1, 361
                     IF (STAT(J).NE.0) THEN
                        IF (K.GT.1) CALL PGLINE (K, XR, YR)
                        K = 0
                        GO TO 80
                     END IF

                     K = K + 1
                     XR(K) = -X(J)
                     YR(K) =  Y(J)
 80               CONTINUE

                  CALL PGLINE (K, XR, YR)
 90            CONTINUE


*              Draw a colour-coded celestial coordinate graticule.
               CI = 1

*              Reference angles for the celestial graticule.
               STATUS = CELPUT (CEL, CEL_FLAG, 0, 0)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(CRVAL1), 1)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(CRVAL2), 2)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(LNGPOL), 3)
               STATUS = CELPUT (CEL, CEL_REF, DBLE(LATPOL), 4)

*              Draw celestial meridians of longitude.
               ILAT = -90
               DO 100 J = 1, 181
                  LAT(J) = DBLE(ILAT)
                  ILAT = ILAT + 1
 100            CONTINUE

               DO 120 ILNG = -180, 180, 15
                  LNG(1) = DBLE(ILNG)

                  CI = CI + 1
                  IF (CI.GT.7) CI = 2
                  IF (ILNG.EQ.0) THEN
                     CALL PGSCI (1)
                  ELSE
                     CALL PGSCI (CI)
                  END IF

*                 Dash the reference longitude.
                  IF (MOD(ILNG-CRVAL1,360).EQ.0) THEN
                     CALL PGSLS (2)
                     CALL PGSLW (5)
                  END IF

                  STATUS = CELS2X (CEL, 1, 181, 1, 1, LNG, LAT, PHI,
     :                             THETA, X, Y, STAT)

                  K = 0
                  DO 110 J = 1, 181
                     IF (STAT(J).NE.0) THEN
                        IF (K.GT.1) CALL PGLINE (K, XR, YR)
                        K = 0
                        GO TO 110
                     END IF

*                    Test for discontinuities.
                     IF (J.GT.0) THEN
                        IF (ABS(X(J) - X(J-1)).GT.4D0 .OR.
     :                      ABS(Y(J) - Y(J-1)).GT.4D0) THEN
                           IF (K.GT.1) CALL PGLINE (K, XR, YR)
                           K = 0
                        END IF
                     END IF

                     K = K + 1
                     XR(K) = -X(J)
                     YR(K) =  Y(J)
 110              CONTINUE

                  CALL PGLINE (K, XR, YR)
                  CALL PGSLS (1)
                  CALL PGSLW (1)
 120           CONTINUE

*              Draw celestial parallels of latitude.
               ILNG = -180
               DO 130 J = 1, 361
                  LNG(J) = DBLE(ILNG)
                  ILNG = ILNG + 1
 130           CONTINUE

               CI = 1
               DO 150 ILAT = -90, 90, 15
                  LAT(1) = DBLE(ILAT)

                  CI = CI + 1
                  IF (CI.GT.7) CI = 2
                  IF (ILAT.EQ.0) THEN
                     CALL PGSCI (1)
                  ELSE
                     CALL PGSCI (CI)
                  END IF

*                 Dash the reference latitude.
                  IF (ILAT.EQ.CRVAL2) THEN
                     CALL PGSLS (2)
                     CALL PGSLW (5)
                  END IF

                  STATUS = CELS2X (CEL, 361, 1, 1, 1, LNG, LAT, PHI,
     :                             THETA, X, Y, STAT)

                  K = 0
                  DO 140 J = 1, 361
                     IF (STAT(J).NE.0) THEN
                        IF (K.GT.1) CALL PGLINE (K, XR, YR)
                        K = 0
                        GO TO 140
                     END IF

*                    Test for discontinuities.
                     IF (J.GT.0) THEN
                        IF (ABS(X(J) - X(J-1)).GT.4D0 .OR.
     :                      ABS(Y(J) - Y(J-1)).GT.4D0) THEN
                           IF (K.GT.1) CALL PGLINE (K, XR, YR)
                           K = 0
                        END IF
                     END IF

                     K = K + 1
                     XR(K) = -X(J)
                     YR(K) =  Y(J)
 140              CONTINUE

                  CALL PGLINE (K, XR, YR)
                  CALL PGSLS (1)
                  CALL PGSLW (1)
 150           CONTINUE

*              Flush PGPLOT buffer.
               CALL PGEBUF ()

*              Cycle through celestial longitudes.
               CRVAL1 = CRVAL1 + 15
               IF (CRVAL1.GT.180) CRVAL1 = -180

*              Skip boring celestial latitudes.
               IF (CRVAL2.EQ.0) GO TO 180
 160        CONTINUE
 170     CONTINUE
 180  CONTINUE

      CALL PGASK (0)
      CALL PGEND


      END
