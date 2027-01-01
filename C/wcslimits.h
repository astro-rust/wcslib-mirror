/*============================================================================
  WCSLIB 8.10 - an implementation of the FITS WCS standard.
  Copyright (C) 1995-2026, Mark Calabretta

  This file is part of WCSLIB.

  WCSLIB is free software: you can redistribute it and/or modify it under the
  terms of the GNU Lesser General Public License as published by the Free
  Software Foundation, either version 3 of the License, or (at your option)
  any later version.

  WCSLIB is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU Lesser General Public License for
  more details.

  You should have received a copy of the GNU Lesser General Public License
  along with WCSLIB.  If not, see http://www.gnu.org/licenses.

  Author: Mark Calabretta, Australia Telescope National Facility, CSIRO.
  http://www.atnf.csiro.au/computing/software/wcs
  $Id: wcslimits.h,v 8.10 2026/09/27 05:44:33 mcalabre Exp $
*=============================================================================
*
* WCSLIB 8.10 - C routines that implement the FITS World Coordinate System
* (WCS) standard.  Refer to the README file provided with WCSLIB for an
* overview of the library.
*
*
* Summary of wcslimits.h
* ----------------------
* Declaration of global variables that set limits for arrays used by WCSLIB.
* The external variables are defined in wcs.c.
*
* Also defines WCSLIB_TABLE_CHECK(), a compile-time check on the number of
* entries in a table.
*
*===========================================================================*/

#ifndef WCSLIB_WCSLIMITS
#define WCSLIB_WCSLIMITS

// Maximum number of image axes, NAXIS.  Limited to 31 by cylfix().
#define NAXMAX 31

// Maximum number of PVi_ma and PSi_ma keywords.  May be changed by wcsnpv().
extern int NPVMAX;
extern int NPSMAX;

// Maximum number of DPja or DQia keywords.  May be changed by disndp().
extern int NDPMAX;

// Stop the compilation if table[], e.g. of status return messages, does not
// have exactly n entries, n being a constant expression.  It declares an array
// type with a negative size in that case, as C99 has no _Static_assert().
#define WCSLIB_TABLE_CHECK(table, n) \
  typedef char table##_has_wrong_number_of_entries \
    [(sizeof(table) == (n)*sizeof((table)[0])) ? 1 : -1]

#endif // WCSLIB_WCSLIMITS
