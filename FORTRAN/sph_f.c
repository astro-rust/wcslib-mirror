/*============================================================================
*
*   WCSLIB 3.5 - an implementation of the FITS WCS convention.
*   Copyright (C) 1995-2004, Mark Calabretta
*
*   This library is free software; you can redistribute it and/or modify it
*   under the terms of the GNU Library General Public License as published
*   by the Free Software Foundation; either version 2 of the License, or (at
*   your option) any later version.
*
*   This library is distributed in the hope that it will be useful, but
*   WITHOUT ANY WARRANTY; without even the implied warranty of
*   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU Library
*   General Public License for more details.
*
*   You should have received a copy of the GNU Library General Public License
*   along with this library; if not, write to the Free Software Foundation,
*   Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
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
*   $Id: sph_f.c,v 3.5 2004/06/28 05:01:15 mcalabre Exp $
*===========================================================================*/

#include <sph.h>

/*--------------------------------------------------------------------------*/

int sphx2s_(eul, nphi, ntheta, spt, sll, phi, theta, lng, lat)

const double eul[5];
const int *nphi, *ntheta, *spt, *sll;
const double phi[], theta[];
double lng[], lat[];

{
   return sphx2s(eul, *nphi, *ntheta, *spt, *sll, phi, theta, lng, lat);
}

/*--------------------------------------------------------------------------*/

int sphs2x_(eul, nlng, nlat, sll, spt, lng, lat, phi, theta)

const double eul[5];
const int *nlat, *nlng, *sll, *spt;
const double lat[], lng[];
double phi[], theta[];

{
   return sphs2x(eul, *nlng, *nlat, *sll, *spt, lng, lat, phi, theta);
}
