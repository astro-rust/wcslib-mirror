/*============================================================================
*
*   PGSBOX - a non-linear coordinate axis plotter for PGPLOT.
*   Copyright (C) 1997-2002, Mark Calabretta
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
*   Correspondence concerning PGSBOX may be directed to:
*      Internet email: mcalabre@atnf.csiro.au
*      Postal address: Dr. Mark Calabretta,
*                      Australia Telescope National Facility,
*                      P.O. Box 76,
*                      Epping, NSW, 2121,
*                      AUSTRALIA
*
*=============================================================================
*
*   cylfix() fixes WCS FITS header cards for malformed cylindrical projections
*   that suffer from the problem described in Sect. 7.3.4 of "Representations
*   of Celestial Coordinates in FITS" by Calabretta & Greisen, 2002.
*
*   Given:
*      naxis[2] const int
*                        Image axis lengths.
*
*   Given and returned:
*      crpix[2] double   Coordinate reference pixels.
*
*   Given:
*      pc[2][2] const double
*                        Linear transformation matrix elements.
*      cdelt[2] const double
*                        Axis scales.
*      ctype[2][9]
*               const char
*                        Coordinate type.
*      projp[10]
*               const double
*                        Projection parameters.
*
*   Given and returned:
*      crval[2] double   Coordinate reference values, deg.
*      lonpol   double   Native longitude of the celestial pole.
*
*   Given:
*      latpol   const double
*                        Native latitude  of the celestial pole.
*
*   Function return value:
*               int      Error status
*                          -1: No change required (not an error).
*                           0: Success.
*                           1: Celestial transformation error.
*
*
*   Notes
*   -----
*    1) A FORTRAN wrapper, cylfix_(), is supplied with this C routine.  It
*       should be called with a CHARACTER CTYPE(2)*8 variable for the ctype
*       argument.
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   $Id: wcsfix.c,v 1.2 2002/11/06 06:47:52 mcalabre Exp $
*===========================================================================*/

#include <string.h>
#include <sph.h>
#include <wcs.h>

int cylfix(naxis, crpix, pc, cdelt, ctype, projp, crval, lonpol, latpol)

const int    naxis[2];
double       crpix[2];
const double pc[2][2];
const double cdelt[2];
const char   ctype[][9];
const double projp[10];
double       crval[2];
double       *lonpol;
const double latpol;

{
   int    ix, iy, j;
   double img[2], phi, phi0, phimax, phimin, pix[2], theta, world[2], x[2],
          y[2];
   char   pcode[4];
   struct linprm lin;
   struct prjprm prj;
   struct celprm cel;
   struct wcsprm wcs;
   static char cyls[] = "-CYP-CEA-CAR-MER";

   /* Check that we have a cylindrical projection. */
   strncpy(pcode, &ctype[0][4], 4);
   if (strncmp(pcode, &ctype[1][4], 4)) return -1;
   if (strncmp(pcode, cyls,    4) &&
       strncmp(pcode, cyls+4,  4) &&
       strncmp(pcode, cyls+8,  4) &&
       strncmp(pcode, cyls+12, 4)) return -1;


   /* Compute the native longitude in each corner of the image. */
   x[0] = 0.5;
   x[1] = naxis[0] + 0.5;
   y[0] = 0.5;
   y[1] = naxis[1] + 0.5;

   wcs.flag  = 0;
   lin.flag  = 0;
   lin.naxis = 2;
   lin.crpix = crpix;
   lin.pc    = (double *)pc;
   lin.cdelt = (double *)cdelt;

   for (j = 0; j < 10; prj.p[j] = projp[j], j++);
   prj.r0 = 0.0;
   prj.flag = 0;

   cel.ref[0] =   0.0;
   cel.ref[1] =   0.0;
   cel.ref[2] = 999.0;
   cel.ref[3] = 999.0;
   cel.flag   = 0;

   phimin =  1.0e99;
   phimax = -1.0e99;
   for (iy = 0; iy < 2; iy++) {
      for (ix = 0; ix < 2; ix++) {
         pix[0] = x[ix];
         pix[1] = y[iy];
         if (wcsrev(ctype, &wcs, pix, &lin, img, &prj, &phi, &theta, cel.ref,
                    &cel, world) == 0) {
            if (phi < phimin) phimin = phi;
            if (phi > phimax) phimax = phi;
         }
      }
   }

   if (phimin > phimax) return 1;

   /* Any changes needed? */
   if (phimin >= -180.0 && phimax <= 180.0) return -1;


   /* Compute the new reference pixel coordinates. */
   phi0 = (phimin + phimax) / 2.0;

   if (prjfwd(phi0, 0.0, &prj, x, y)) {
      return 1;
   }

   img[wcs.lng] = x[0];
   img[wcs.lat] = y[0];
   if (linfwd(img, &lin, pix)) {
      return 1;
   }


   /* Compute celestial coordinates at the new reference pixel. */
   cel.ref[0] = crval[wcs.lng];
   cel.ref[1] = crval[wcs.lat];
   cel.ref[2] = *lonpol;
   cel.ref[3] = latpol;
   cel.flag   = 0;
   if (wcsrev(ctype, &wcs, pix, &lin, img, &prj, &phi, &theta, cel.ref, &cel,
              world)) {
      return 1;
   }

   /* Compute native coordinates of the celestial pole. */
   if (sphfwd(0.0, 90.0, cel.euler, &phi, &theta)) return 1;

   crpix[0] = pix[0];
   crpix[1] = pix[1];
   crval[0] = world[0];
   crval[1] = world[1];
   *lonpol  = phi - phi0;

   return 0;
}

/*--------------------------------------------------------------------------*/

int cylfix_(naxis, crpix, pc, cdelt, ctype, projp, crval, lonpol, latpol)

const int    naxis[2];
double       crpix[2];
const double pc[2][2];
const double cdelt[2];
const char   ctype[][8];
const double projp[10];
double       crval[2];
double       *lonpol;
const double *latpol;

{
   char ctypes[2][9];
   double pcs[2][2];

   /* Null-terminate the strings. */
   strncpy(&ctypes[0][0], &ctype[0][0], 8);
   strncpy(&ctypes[1][0], &ctype[1][0], 8);
   ctypes[0][8] = '\0';
   ctypes[1][8] = '\0';

   /* Transpose column-major to row-major order. */
   pcs[0][0] = pc[0][0];
   pcs[0][1] = pc[1][0];
   pcs[1][0] = pc[0][1];
   pcs[1][1] = pc[1][1];

   return cylfix(naxis, crpix, pcs, cdelt, ctypes, projp, crval, lonpol,
                 *latpol);
}
