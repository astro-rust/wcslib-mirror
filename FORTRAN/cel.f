*=======================================================================
*
*   WCSLIB - an implementation of the FITS WCS proposal.
*   Copyright (C) 1995-2002, Mark Calabretta
*
*   This library is free software; you can redistribute it and/or
*   modify it under the terms of the GNU Library General Public
*   License as published by the Free Software Foundation; either
*   version 2 of the License, or (at your option) any later version.
*
*   This library is distributed in the hope that it will be useful,
*   but WITHOUT ANY WARRANTY; without even the implied warranty of
*   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
*   Library General Public License for more details.
*
*   You should have received a copy of the GNU Library General Public
*   License along with this library; if not, write to the Free
*   Software Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
*
*   Correspondence concerning WCSLIB may be directed to:
*      Internet email: mcalabre@atnf.csiro.au
*      Postal address: Dr. Mark Calabretta,
*                      Australia Telescope National Facility,
*                      P.O. Box 76,
*                      Epping, NSW, 2121,
*                      AUSTRALIA
*
*=======================================================================
*
*   FORTRAN routines which implement the FITS World Coordinate System
*   (WCS) convention.
*
*   Summary of routines
*   -------------------
*   These routines are provided as drivers for the lower level spherical
*   coordinate transformation and projection routines.  There are
*   separate driver routines for the forward, CELFWD, and reverse,
*   CELREV, transformations.
*
*   An initialization routine, CELSET, computes intermediate values from
*   the transformation parameters but need not be called explicitly -
*   see the explanation of CEL(5) below.
*
*
*   Initialization routine; CELSET
*   ------------------------------
*   Initializes elements of a CEL array which hold intermediate values.
*   Note that this routine need not be called directly; it will be
*   invoked by CELFWD and CELREV if CEL(5) is zero.
*
*   Given:
*      PCODE    C*3      WCS projection code (see below)
*
*   Given and returned:
*      CEL      D(10)    Spherical coordinate transformation parameters
*                        (see below)
*      PRJ      D(0:20)  Projection parameters (usage is described in
*                        the prologue to "proj.f").
*
*   Returned:
*      IERR     I        Error status
*                           0: Success.
*                           1: Invalid coordinate transformation
*                              parameters.
*                           2: Ill-conditioned coordinate transformation
*                              parameters.
*
*   Forward transformation; CELFWD
*   ------------------------------
*   Compute (X,Y) coordinates in the plane of projection from celestial
*   coordinates (LNG,LAT).
*
*   Given:
*      PCODE    C*3      WCS projection code (see below)
*      LNG,LAT  D        Celestial longitude and latitude of the
*                        projected point, in degrees.
*
*   Given and returned:
*      CEL      D(10)    Spherical coordinate transformation parameters
*                        (see below)
*
*   Returned:
*      PHI,     D        Longitude and latitude in the native coordinate
*      THETA             system of the projection, in degrees.
*
*   Given and returned:
*      PRJ      D(0:20)  Projection parameters (usage is described in
*                        the prologue to "proj.f").
*
*   Returned:
*      X,Y      D        Projected coordinates, "degrees".
*      IERR     I        Error status
*                           0: Success.
*                           1: Invalid coordinate transformation
*                              parameters.
*                           2: Invalid projection parameters.
*                           3: Invalid value of (LNG,LAT).
*
*   Reverse transformation; CELREV
*   ------------------------------
*   Compute the celestial coordinates (LNG,LAT) of the point with
*   projected coordinates (X,Y).
*
*   Given:
*      PCODE    C*3      WCS projection code (see below).
*      X,Y      D        Projected coordinates, "degrees".
*
*   Given and returned:
*      PRJ      D(0:20)  Projection parameters (usage is described in
*                        the prologue to "proj.f").
*
*   Returned:
*      PHI,     D        Longitude and latitude in the native coordinate
*      THETA             system of the projection, in degrees.
*
*   Given and returned:
*      CEL      D(10)    Spherical coordinate transformation parameters
*                        (see below)
*
*   Returned:
*      LNG,LAT  D        Celestial longitude and latitude of the
*                        projected point, in degrees.
*      IERR     I        Error status
*                           0: Success.
*                           1: Invalid coordinate transformation
*                              parameters.
*                           2: Invalid projection parameters.
*                           3: Invalid value of (X,Y).
*
*   Coordinate transformation parameters
*   ------------------------------------
*   The CEL array consists of the following:
*
*      CEL(1:4)
*         The first pair of values should be set to the celestial
*         longitude and latitude (usually right ascension and
*         declination) of the reference point of the projection.  These
*         are given by the CRVALn keywords in FITS.
*
*         The second pair of values are the native longitude and
*         latitude of the pole of the celestial coordinate system which
*         correspond to the FITS keywords LONPOLE and LATPOLE.
*
*         LONPOLE defaults to 0 degrees if the celestial latitude of
*         the reference point of the projection is greater than the
*         native latitude, otherwise 180 degrees.  (This is the
*         condition for the celestial latitude to increase in the same
*         direction as the native latitude at the reference point.)
*         CEL(3) may be set to 999.0 to indicate that the correct
*         default should be substituted.
*
*         In some circumstances the celestial latitude of the native
*         pole may be determined by the first three values only to
*         within a sign and LATPOLE is used to choose between the two
*         solutions.  LATPOLE is set in CEL(4) and the solution closest
*         to this value is used to reset CEL(4).  It is therefore
*         legitimate, for example, to set CEL(4) to 999D0 to choose the
*         more northerly solution - the default if the LATPOLE card is
*         omitted from the FITS header.  For the special case where the
*         reference point of the projection is at native latitude zero,
*         its celestial latitude is zero, and LONPOLE = +/- 90 then the
*         celestial latitude of the native pole is not determined by the
*         first three reference values and LATPOLE specifies it
*         completely.
*
*      CEL(5)
*         If any of CEL(1:4) are set or changed or if PCODE is changed
*         then CEL(5) must be set to zero.  This signals the
*         initialization routine, CELSET, to recompute the index and
*         other intermediaries.  Once it is set PCODE is ignored.
*
*   The remaining elements of the CEL array are maintained by the
*   initialization routines and should not be modified.  This is done
*   for the sake of efficiency and to allow an arbitrary number of
*   contexts to be maintained simultaneously.
*
*      CEL(6:10)
*         Euler angles and associated intermediaries derived from the
*         coordinate reference values.
*
*
*   WCS projection codes
*   --------------------
*   Zenithals/azimuthals:
*      AZP: zenithal/azimuthal perspective
*      TAN: gnomonic
*      STG: stereographic
*      SIN: synthesis (generalized orthographic)
*      ARC: zenithal/azimuthal equidistant
*      ZPN: zenithal/azimuthal polynomial
*      ZEA: zenithal/azimuthal equal area
*      AIR: Airy
*
*   Cylindricals:
*      CYP: cylindrical perspective
*      CEA: cylindrical equal area
*      CAR: Cartesian
*      MER: Mercator
*
*   Pseudo-cylindricals:
*      SFL: Sanson-Flamsteed
*      PAR: parabolic
*      MOL: Mollweide
*
*   Conventional:
*      AIT: Hammer-Aitoff
*
*   Conics:
*      COP: conic perspective
*      COD: conic equidistant
*      COE: conic equal area
*      COO: conic orthomorphic
*
*   Polyconics:
*      BON: Bonne
*      PCO: polyconic
*
*   Quad-cubes:
*      TSC: tangential spherical cube
*      CSC: COBE quadrilateralized spherical cube
*      QSC: quadrilateralized spherical cube
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   $Id: cel.f,v 2.10 2002/04/03 01:24:44 mcalabre Exp $
*=======================================================================
      SUBROUTINE CELSET (PCODE, CEL, PRJ, IERR)
*-----------------------------------------------------------------------
      LOGICAL   DOPHIP
      INTEGER   IERR
      DOUBLE PRECISION CLAT0, CPHIP, CTHE0, LATP, LATP1, LATP2, PHI0,
     *          PRJ(0:20), SLAT0, SPHIP, STHE0, THETA0, CEL(10), TOL, U,
     *          V, X, Y, Z
      CHARACTER PCODE*3

      DOUBLE PRECISION ACOSD, ATAN2D, COSD, SIND

      PARAMETER (TOL = 1D-10)
*-----------------------------------------------------------------------
*     Initialize the projection driver routines.
      CALL PRJSET (PCODE, PRJ, PHI0, THETA0, IERR)
      IF (IERR.NE.0) THEN
         RETURN
      END IF
      CEL(5) = PRJ(11)

*     Set default for native longitude of the celestial pole?
      DOPHIP = CEL(3).EQ.999D0

*     Compute celestial coordinates of the native pole.
      IF (THETA0.EQ.90D0) THEN
*        Reference point is at the native pole.
         IF (DOPHIP) THEN
*           Set default for longitude of the celestial pole.
            CEL(3) = 180D0
         END IF

         LATP = CEL(2)
         CEL(4) = LATP

         CEL(6) = CEL(1)
         CEL(7) = 90D0 - LATP

      ELSE
*        Reference point away from the native pole.

         IF (DOPHIP) THEN
*           Set default for longitude of the celestial pole.
            IF (CEL(2).LT.THETA0) THEN
               CEL(3) = 180D0
            ELSE
               CEL(3) = 0D0
            END IF
         END IF

         CLAT0 = COSD(CEL(2))
         SLAT0 = SIND(CEL(2))
         CPHIP = COSD(CEL(3))
         SPHIP = SIND(CEL(3))
         CTHE0 = COSD(THETA0)
         STHE0 = SIND(THETA0)

         X = CTHE0*CPHIP
         Y = STHE0
         Z = SQRT(X*X + Y*Y)
         IF (Z.EQ.0D0) THEN
            IF (SLAT0.NE.0D0) THEN
               IERR = 1
               RETURN
            END IF

*           LATP determined by LATPOLE in this case.
            LATP = CEL(4)
         ELSE
            IF (ABS(SLAT0/Z).GT.1D0) THEN
               IERR = 1
               RETURN
            END IF

            U = ATAN2D(Y, X)
            V = ACOSD(SLAT0/Z)

            LATP1 = U + V
            IF (LATP1.GT.180D0) THEN
               LATP1 = LATP1 - 360D0
            ELSE IF (LATP1.LT.-180D0) THEN
               LATP1 = LATP1 + 360D0
            END IF

            LATP2 = U - V
            IF (LATP2.GT.180D0) THEN
               LATP2 = LATP2 - 360D0
            ELSE IF (LATP2.LT.-180D0) THEN
               LATP2 = LATP2 + 360D0
            END IF

            IF (ABS(CEL(4)-LATP1).LT.ABS(CEL(4)-LATP2)) THEN
               IF (ABS(LATP1).LT.90D0+TOL) THEN
                  LATP = LATP1
               ELSE
                  LATP = LATP2
               END IF
            ELSE
               IF (ABS(LATP2).LT.90D0+TOL) THEN
                  LATP = LATP2
               ELSE
                  LATP = LATP1
               END IF
            END IF

            CEL(4) = LATP
         END IF

         CEL(7) = 90D0 - LATP

         Z = COSD(LATP)*CLAT0
         IF (ABS(Z).LT.TOL) THEN
            IF (ABS(CLAT0).LT.TOL) THEN
*              Celestial pole at the reference point.
               CEL(6) = CEL(1)
               CEL(7) = 90D0 - THETA0
            ELSE IF (LATP.GT.0D0) THEN
*              Celestial pole at the native north pole.
               CEL(6) = CEL(1) + CEL(3) - 180D0
               CEL(7) = 0D0
            ELSE IF (LATP.LT.0D0) THEN
*              Celestial pole at the native south pole.
               CEL(6) = CEL(1) - CEL(3)
               CEL(7) = 180D0
            END IF
         ELSE
            X = (STHE0 - SIND(LATP)*SLAT0)/Z
            Y =  SPHIP*CTHE0/CLAT0
            IF (X.EQ.0D0 .AND. Y.EQ.0D0) THEN
               IERR = 1
               RETURN
            END IF

            CEL(6) = CEL(1) - ATAN2D(Y,X)
         END IF

*        Make CEL(6) the same sign as CEL(1).
         IF (CEL(1).GE.0D0) THEN
            IF (CEL(6).LT.0D0) CEL(6) = CEL(6) + 360D0
         ELSE
            IF (CEL(6).GT.0D0) CEL(6) = CEL(6) - 360D0
         END IF
      END IF

      CEL(8)  = CEL(3)
      CEL(9)  = COSD(CEL(7))
      CEL(10) = SIND(CEL(7))

*     Check for ill-conditioned parameters.
      IF (ABS(LATP).GT.90D0+TOL) THEN
         IERR = 2
         RETURN
      END IF

      IERR = 0
      RETURN
      END

*-----------------------------------------------------------------------
      SUBROUTINE CELFWD (PCODE, LNG, LAT, CEL, PHI, THETA, PRJ, X, Y,
     *   IERR)
*-----------------------------------------------------------------------
      INTEGER   IERR
      DOUBLE PRECISION LAT, LNG, PHI, PRJ(0:20), CEL(10), THETA, X, Y
      CHARACTER PCODE*3
*-----------------------------------------------------------------------
      IF (CEL(5).EQ.0D0) THEN
         CALL CELSET (PCODE, CEL, PRJ, IERR)
         IF (IERR.NE.0) RETURN
      END IF

*     Compute native coordinates.
      CALL SPHFWD (LNG, LAT, CEL(6), PHI, THETA, IERR)

*     Apply projection formulae.
      CALL PRJFWD (PHI, THETA, PRJ, X, Y, IERR)
      IF (IERR.EQ.1) THEN
         IERR = 2
      ELSE IF (IERR.EQ.2) THEN
         IERR = 3
      END IF

      RETURN
      END

*-----------------------------------------------------------------------
      SUBROUTINE CELREV (PCODE, X, Y, PRJ, PHI, THETA, CEL, LNG, LAT,
     *   IERR)
*-----------------------------------------------------------------------
      INTEGER   IERR
      DOUBLE PRECISION LAT, LNG, PHI, PRJ(0:20), THETA, CEL(10), X, Y
      CHARACTER PCODE*3
*-----------------------------------------------------------------------
      IF (CEL(5).EQ.0D0) THEN
         CALL CELSET (PCODE, CEL, PRJ, IERR)
         IF (IERR.NE.0) RETURN
      END IF

*     Apply deprojection formulae.
      CALL PRJREV (X, Y, PRJ, PHI, THETA, IERR)
      IF (IERR.NE.0) THEN
         IF (IERR.EQ.1) THEN
            IERR = 2
         ELSE IF (IERR.EQ.2) THEN
            IERR = 3
         END IF
         RETURN
      END IF

*     Compute celestial coordinates.
      CALL SPHREV (PHI, THETA, CEL(6), LNG, LAT, IERR)

      RETURN
      END
