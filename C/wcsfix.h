/*============================================================================
*
*   WCSLIB - an implementation of the FITS WCS proposal.
*   Copyright (C) 1995-2002, Mark Calabretta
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
*      Postal address: Dr. Mark Calabretta,
*                      Australia Telescope National Facility,
*                      P.O. Box 76,
*                      Epping, NSW, 2121,
*                      AUSTRALIA
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   $Id: wcsfix.h,v 1.1 2002/11/06 00:40:33 mcalabre Exp $
*===========================================================================*/

#ifndef WCSLIB_CYLFIX
#define WCSLIB_CYLFIX

#ifdef __cplusplus
extern "C" {
#endif

#if __STDC__ || defined(__cplusplus)
   int cylfix (const int naxis[2],
               double crpix[2],
               const double pc[2][2],
               const double cdelt[2],
               const char ctype[][9],
               const double projp[10],
               double crval[2],
               double *lonpol,
               const double latpol);

   int cylfix_(const int naxis[2],
               double crpix[2],
               const double pc[2][2],
               const double cdelt[2],
               const char ctype[][8],
               const double projp[10],
               double crval[2],
               double *lonpol,
               const double *latpol);

#else
   int cylfix(), cylfix_();
#endif

#ifdef __cplusplus
};
#endif

#endif /* WCSLIB_CYLFIX */
