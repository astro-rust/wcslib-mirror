/*============================================================================

    WCSLIB 4.4 - an implementation of the FITS WCS standard.
    Copyright (C) 1995-2008, Mark Calabretta

    This file is part of WCSLIB.

    WCSLIB is free software: you can redistribute it and/or modify it under
    the terms of the GNU Lesser General Public License as published by the
    Free Software Foundation, either version 3 of the License, or (at your
    option) any later version.

    WCSLIB is distributed in the hope that it will be useful, but WITHOUT ANY
    WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
    FOR A PARTICULAR PURPOSE.  See the GNU Lesser General Public License for
    more details.

    You should have received a copy of the GNU Lesser General Public License
    along with WCSLIB.  If not, see <http://www.gnu.org/licenses/>.

    Correspondence concerning WCSLIB may be directed to:
       Internet email: mcalabre@atnf.csiro.au
       Postal address: Dr. Mark Calabretta
                       Australia Telescope National Facility, CSIRO
                       PO Box 76
                       Epping NSW 1710
                       AUSTRALIA

    Author: Mark Calabretta, Australia Telescope National Facility
    http://www.atnf.csiro.au/~mcalabre/index.html
    $Id: sph.h,v 4.3.1.2 2008/04/02 06:17:13 cal103 Exp $
*=============================================================================
*
*   WCSLIB 4.4 - C routines that implement the spherical coordinate
*   transformations used by the FITS World Coordinate System (WCS) standard.
*   Refer to
*
*      "Representations of world coordinates in FITS",
*      Greisen, E.W., & Calabretta, M.R. 2002, A&A, 395, 1061 (Paper I)
*
*      "Representations of celestial coordinates in FITS",
*      Calabretta, M.R., & Greisen, E.W. 2002, A&A, 395, 1077 (Paper II)
*
*   Refer to the README file provided with WCSLIB for an overview of the
*   library.
*
*
*   Summary of the sph routines
*   ---------------------------
*   The WCS spherical coordinate transformations are implemented via separate
*   functions, sphx2s() and sphs2x(), for the transformation in each
*   direction.
*
*   A utility function, sphdpa(), uses these to compute the angular distance
*   and position angle from a given point on the sky to a number of other
*   points.
*
*
*   Rotation in the pixel-to-world direction; sphx2s()
*   --------------------------------------------------
*   sphx2s() transforms native coordinates of a projection to celestial
*   coordinates.
*
*   Given:
*      eul      const double[5]
*                        Euler angles for the transformation:
*                          0: Celestial longitude of the native pole, in
*                             degrees.
*                          1: Celestial colatitude of the native pole, or
*                             native colatitude of the celestial pole, in
*                             degrees.
*                          2: Native longitude of the celestial pole, in
*                             degrees.
*                          3: cos(eul[1])
*                          4: sin(eul[1])
*      nphi,    int
*      ntheta            Vector lengths (see below).
*      spt,sxy  int      Vector strides (see below).
*      phi,     const double[]
*      theta             Longitude and latitude in the native coordinate
*                        system of the projection, in degrees.
*
*   Returned:
*      lng,lat  double[] Celestial longitude and latitude, in degrees.
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*
*
*   Rotation in the world-to-pixel direction; sphs2x()
*   --------------------------------------------------
*   sphs2x() transforms celestial coordinates to the native coordinates of a
*   projection.
*
*   Given:
*      eul      const double[5]
*                        Euler angles for the transformation:
*                          0: Celestial longitude of the native pole, in
*                             degrees.
*                          1: Celestial colatitude of the native pole, or
*                             native colatitude of the celestial pole, in
*                             degrees.
*                          2: Native longitude of the celestial pole, in
*                             degrees.
*                          3: cos(eul[1])
*                          4: sin(eul[1])
*      nlng,    int
*      nlat              Vector lengths (see below).
*      sll,spt  int      Vector strides (see below).
*      lng,lat  const double[]
*                        Celestial longitude and latitude, in degrees.
*
*   Returned:
*      phi,     double[] Longitude and latitude in the native coordinate
*      theta             system of the projection, in degrees.
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*
*
*   Angular distance and position angle; sphdpa()
*   ---------------------------------------------
*   sphdpa() computes the angular distance and generalized position angle
*   (see note 1) from a "reference" point to a number of "field" points on
*   the sphere.  The points must be specified consistently in any spherical
*   coordinate system.
*
*   Given:
*      nfield   int      The number of field points.
*      lng0,
*      lat0     double   Spherical coordinates of the reference point, in
*                        degrees.
*      lng,lat  const double[]
*                        Spherical coordinates of the field points, in
*                        degrees.
*
*   Returned:
*      dist,pa  double[] Angular distance and position angle, in degrees.
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*
*
*   Notes
*   -----
*    1) sphdpa() uses sphs2x() to rotate coordinates so that the reference
*       point is at the north pole of the new system with the north pole of
*       the old system at zero longitude in the new.  The Euler angles
*       required by sphs2x() for this rotation are
*
*            eul[0] =      lng0,
*            eul[1] = 90 - lat0,
*            eul[2] = 0.
*
*       The angular distance and generalized position angle are readily
*       obtained from the longitude and latitude of the field point in the
*       new system.
*
*       It is evident that the coordinate system in which the two points are
*       expressed is irrelevant to the determination of the angular separation
*       between the points.  However, this is not true of the generalized
*       position angle.
*
*       The generalized position angle is here defined as the angle of
*       intersection of the great circle containing the reference and field
*       points with that containing the reference point and the pole.  It has
*       its normal meaning when the the reference and field points are
*       specified in equatorial coordinates (right ascension and declination).
*
*       Interchanging the reference and field points changes the position
*       angle in a non-intuitive way (because the sum of the angles of a
*       spherical triangle normally exceeds 180 degrees).
*
*       The position angle is undefined if the reference and field points are
*       coincident or antipodal.  This may be detected by checking for a
*       distance of 0 or 180 degrees (within rounding tolerance).  sphdpa()
*       will return an arbitrary position angle in such circumstances.
*
*
*   Vector lengths
*   --------------
*   Vector computations provide an opportunity for caching intermediate
*   calculations and this may result in a much greater speedup than simple
*   amortisation of the function call overhead.  Accordingly, the
*   transformation routines are matrix-oriented with input coordinate pairs
*   specified via pairs of vectors (one-dimensional C arrays).
*
*   The following diagram describes the situation for sphs2x() with nlng = 3,
*   and nlat = 3:
*
*                    lng[0]         lng[1]         lng[2]
*                 ------------   ------------   ------------
*      lat[0]  |  phi,theta[0]   phi,theta[1]   phi,theta[2]
*      lat[1]  |  phi,theta[3]   phi,theta[4]   phi,theta[5]
*      lat[2]  |  phi,theta[6]   phi,theta[7]   phi,theta[8]
*
*   In this case the world-to-pixel routine would calculate nlng * nlat = 9
*   (phi,theta) coordinate pairs.  It is the responsibility of the caller to
*   ensure that sufficient space has been allocated in the phi[] and theta[]
*   arrays.
*
*   Vector computation will often be required where neither lng nor lat is
*   constant.  This is accomplished by setting nlat = 0 which is interpreted
*   to mean nlat = nlng but only the matrix diagonal is to be computed.  Thus,
*   for nlng = 3 and nlat = 0 only three (phi,theta) coordinate pairs are
*   computed:
*
*                    lng[0]         lng[1]         lng[2]
*                 ------------   ------------   ------------
*      lat[0]  |  phi,theta[0]
*      lat[1]  |                 phi,theta[1]
*      lat[2]  |                                phi,theta[2]
*
*   Note how this differs from nlng = 3, nlat = 1:
*
*                    lng[0]         lng[1]         lng[2]
*                 ------------   ------------   ------------
*      lat[0]  |  phi,theta[0]   phi,theta[1]   phi,theta[2]
*
*   The situation for sphx2s() is similar; the phi-coordinate (like lng)
*   varies fastest.
*
*
*   Vector strides
*   --------------
*   The vector stride arguments allow the caller to specify that successive
*   elements of a vector are not contiguous in memory.  This applies equally
*   to vectors given to, or returned from a function.  As a simple example
*   consider the following two arrangements in memory of the elements of four
*   (x,y) coordinate pairs together with an unrelated z coordinate element:
*
*      1) x1 x2 x3 x4 y1 y2 y3 y4 z1 z2 z3 z4
*
*      2) x1 y1 z1 x2 y2 z2 x3 y3 z3 x4 y4 z4
*
*   In (1), the address of x[] is x1, its stride is 1, and length 4.
*           the address of y[] is y1, its stride is 1, and length 4.
*
*   In (2), the address of x[] is x1, its stride is 3, and length 4.
*           the address of y[] is y1, its stride is 3, and length 4.
*
*   The lng[] and lat[] arrays are assumed to have the same vector stride,
*   sll, as are the phi[] and theta[] arrays, spt.
*
*   If the vector length is 1 then the stride is ignored and may be set to 0.
*
*===========================================================================*/

#ifndef WCSLIB_SPH
#define WCSLIB_SPH

#ifdef __cplusplus
extern "C" {
#endif


int sphx2s(const double eul[5], int nphi, int ntheta, int spt, int sxy,
           const double phi[], const double theta[],
           double lng[], double lat[]);

int sphs2x(const double eul[5], int nlng, int nlat, int sll , int spt,
           const double lng[], const double lat[],
           double phi[], double theta[]);

int sphdpa(int nfield, double lng0, double lat0,
           const double lng[], const double lat[],
           double dist[], double pa[]);


#ifdef __cplusplus
}
#endif

#endif /* WCSLIB_SPH */
