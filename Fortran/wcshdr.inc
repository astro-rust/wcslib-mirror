*=======================================================================
*
*   WCSLIB 3.6 - an implementation of the FITS WCS convention.
*   Copyright (C) 1995-2004, Mark Calabretta
*
*   This library is free software; you can redistribute it and/or modify
*   it under the terms of the GNU Library General Public License as
*   published by the Free Software Foundation; either version 2 of the
*   License, or (at your option) any later version.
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
*      Postal address: Dr. Mark Calabretta
*                      Australia Telescope National Facility, CSIRO
*                      PO Box 76
*                      Epping NSW 1710
*                      AUSTRALIA
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   http://www.atnf.csiro.au/~mcalabre/index.html
*   $Id: wcshdr.inc,v 3.6 2004/08/25 06:03:18 cal103 Exp $
*=======================================================================

*     Functions.
      INTEGER   WCSPIH, WCSVCOPY, WCSVFREE

*     Flag bits for the RELAX argument.
      INTEGER   WCSHDR_all, WCSHDR_reject, WCSHDR_CD00i00j,
     :          WCSHDR_CROTAia, WCSHDR_EPOCHa, WCSHDR_PC00i00j,
     :          WCSHDR_PROJPn, WCSHDR_VELREFa, WCSHDR_VSOURCEa

      PARAMETER (WCSHDR_all      =   1)
      PARAMETER (WCSHDR_reject   =   2)
      PARAMETER (WCSHDR_CROTAia  =   4)
      PARAMETER (WCSHDR_EPOCHa   =   8)
      PARAMETER (WCSHDR_VELREFa  =  16)
      PARAMETER (WCSHDR_CD00i00j =  32)
      PARAMETER (WCSHDR_PC00i00j =  64)
      PARAMETER (WCSHDR_PROJPn   = 128)
      PARAMETER (WCSHDR_VSOURCEa = 256)
