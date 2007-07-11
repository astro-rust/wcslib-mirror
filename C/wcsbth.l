/*============================================================================
*
*   WCSLIB 4.3 - an implementation of the FITS WCS standard.
*   Copyright (C) 1995-2007, Mark Calabretta
*
*   WCSLIB is free software; you can redistribute it and/or modify it under
*   the terms of the GNU General Public License as published by the Free
*   Software Foundation; either version 2 of the License, or (at your option)
*   any later version.
*
*   WCSLIB is distributed in the hope that it will be useful, but WITHOUT ANY
*   WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
*   FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
*   details.
*
*   You should have received a copy of the GNU General Public License along
*   with WCSLIB; if not, write to the Free Software Foundation, Inc.,
*   59 Temple Place, Suite 330, Boston, MA  02111-1307, USA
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
*   $Id: wcsbth.l,v 0.0.1.1 2007/07/11 02:05:52 cal103 Exp $
*=============================================================================
*
*   wcsbth.l is a Flex description file containing a lexical scanner
*   definition for extracting the WCS cards for a pixel list from a FITS
*   header.
*
*   It requires Flex v2.5.4 or later.
*
*   Refer to wcshdr.h for a description of the user interface and operating
*   notes.
*
*   Pixel lists are implemented as binary tables whence NAXIS = 2, referring
*   to the two-dimensional nature of the table.  Thus NAXIS does not count the
*   number of image axes and formally there is no equivalent for WCSAXESa.
*   Hence the scanner must be implemented in two passes.  A first pass is
*   required to determine the number of coordinate representations (up to 27)
*   and the number of coordinate axes in each; it also counts the number of
*   TVk_ma and TSk_ma cards in each representation.
*
*   On completion of the first pass, the association between column number and
*   axis number is defined for each representation.  Memory is allocated for
*   an array of the required number of wcsprm structs and each of these is
*   initialized appropriately.  These structs are filled in the second pass.
*
*   The parser does not check for duplicated cards, it accepts the last
*   encountered.
*
*===========================================================================*/

/* Options. */
%option full
%option never-interactive
%option noyywrap

/* Indices for parameterized keywords. */
I0	[0-9]
I1	[1-9]
I2	[1-9][0-9]
I3	[1-9][0-9]{2}
I4	[1-9][0-9]{3}

/* Alternate coordinate system identifier. */
ALT	[ A-Z]

/* Keyvalue data types. */
INTEGER	[+-]?[0-9]+
FLOAT	[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?
STRING	'([^']|'')*'

/* Exclusive start states. */
%x TCROTn PROJPm
%x CCCCCCCC CCCCCCCa CCCCna CCCCCn CCn_ka CCCn_ka CCn_ma CCCn_ma
%x VALUE INTEGER_VAL FLOAT_VAL STRING_VAL
%x COMMENT DISCARD ERROR FLUSH

%{
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "wcs.h"
#include "wcshdr.h"
#include "wcsmath.h"

#define INTEGER 0
#define FLOAT   1
#define STRING  2

#define YY_DECL int wcsbth(char *header, int ncards, int relax, int ctrl, \
                           int *nreject, int *nwcs, struct wcsprm **wcs)

#define YY_INPUT(inbuff, count, bufsize) \
	{ \
	  if (wcsbth_ncards) { \
	    strncpy(inbuff, wcsbth_hdr, 80); \
	    inbuff[80] = '\n'; \
	    wcsbth_hdr += 80; \
	    wcsbth_ncards--; \
	    count = 81; \
	  } else { \
	    count = YY_NULL; \
	  } \
	}

#ifdef DEBUG
  /* Print text as it is matched. */
  #define YY_USER_ACTION printf("Rule %03d: \"%s\"\n", yy_act, yytext);
#endif

/* These global variables are required by YY_INPUT. */
char *wcsbth_hdr;
int  wcsbth_ncards;

void wcsbth_naxes(int n, int k, char a, int alts[], int colalt[], int *npptr);
int  wcsbth_inits(int colalt[], int npv[], int nps[], int *nwcs,
                  struct wcsprm **wcs, int alts[]);
int  wcsbth_colax(struct wcsprm **wcs, int alts[], int k, char a);
int  wcsbth_final(int alts[], double epoch[], int velref[], double vsource[],
                  int *nwcs, struct wcsprm **wcs);

%}

%%
        /* Keyword indices, as used in the WCS papers, e.g. TPn_ka, TVn_ma. */
	char a;
	int  i, j, k, m, n;
	
	char *cptr, errmsg[80], *hptr;
	int  altlin, alts[27], *colalt, iax, idx, ipx, ix, jx, ncols, *npptr,
	     nps[27], npv[27], pass, status, type, velref[27], voff;
	double epoch[27], vsource[27];
	void *vptr, *wptr;
	struct wcsprm *wcsp;
	
	for (iax = 0; iax < 27; iax++) {
	  alts[iax] = 0;
	  npv[iax] = 0;
	  nps[iax] = 0;
	  epoch[iax]   = UNDEFINED;
	  velref[iax]  = 0;
	  vsource[iax] = UNDEFINED;
	}
	
	wcsbth_hdr = header;
	wcsbth_ncards = ncards;
	
	hptr = header;
	*nreject = 0;
	*nwcs = 0;
	*wcs  = 0x0;
	
	pass = 1;
	i = j = k = m = n = 0;
	a = ' ';
	idx  = -1;
	type = -1;
	altlin = 0;
	ncols  = 0;
	colalt = 0x0;
	npptr  = 0x0;
	vptr   = 0x0;
	
	BEGIN(INITIAL);


^TFIELDS" = "" "*{INTEGER} {
	  /* Rule 001. */
	  if (pass == 1) {
	    sscanf(yytext, "TFIELDS = %d", &ncols);
	
	    /* One byte for each column records the alternate version code. */
	    if (!(colalt = calloc(ncols+1, sizeof(int)))) {
	      yy_delete_buffer(YY_CURRENT_BUFFER);
	      return 2;
	    }
	
	    /* calloc() will have zeroed all elements. */
	    colalt[0] = ncols;
	  }
	  BEGIN(FLUSH);
	}

^WCSNAME |
^TWCS {
	  /* Rules 002-003. */
	  if (*wcs) vptr = (*wcs)->wcsname;
	  type = STRING;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TCRPX	|
^TCRP	{
	  /* Rules 004-005. */
	  if (*wcs) vptr = &((*wcs)->crpix);
	  type = FLOAT;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TPC	|
^TP	{
	  /* Rules 006-007. */
	  if (*wcs) {
	    vptr = &((*wcs)->pc);
	    altlin = 1;
	  }
	  type = FLOAT;
	
	  if (yyleng == 3) {
	    if (relax & (WCSHDR_all | WCSHDR_LONGKEY)) {
	      BEGIN(CCCn_ka);
	    } else if (relax & WCSHDR_reject) {
	      sprintf(errmsg, "Non-standard TPCn_ka keyword rejected");
	      BEGIN(ERROR);
	    } else {
	      BEGIN(DISCARD);
	    }
	  } else {
	    BEGIN(CCn_ka);
	  }
	}

^TCD	|
^TC	{
	  /* Rules 008-009. */
	  if (*wcs) {
	    vptr = &((*wcs)->cd);
	    altlin = 2;
	  }
	  type = FLOAT;
	
	  if (yyleng == 3) {
	    if (relax & (WCSHDR_all | WCSHDR_LONGKEY)) {
	      BEGIN(CCCn_ka);
	    } else if (relax & WCSHDR_reject) {
	      sprintf(errmsg, "Non-standard TCDn_ka keyword rejected");
	      BEGIN(ERROR);
	    } else {
	      BEGIN(DISCARD);
	    }
	  } else {
	    BEGIN(CCn_ka);
	  }
	}

^TCDLT	|
^TCDE	{
	  /* Rules 010-011. */
	  if (*wcs) vptr = &((*wcs)->cdelt);
	  type = FLOAT;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}


^TCROT	{
	  /* Rule 012. */
	  if (*wcs) {
	    vptr = &((*wcs)->crota);
	    altlin = 4;
	  }
	  type = FLOAT;
	  BEGIN(TCROTn);
	}

^TCUNI	|
^TCUN	{
	  /* Rules 013-014. */
	  if (*wcs) vptr = &((*wcs)->cunit);
	  type = STRING;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TCTYP	|
^TCTY	{
	  /* Rules 015-016. */
	  if (*wcs) vptr = &((*wcs)->ctype);
	  type = STRING;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TCRVL	|
^TCRV	{
	  /* Rules 017-018. */
	  if (*wcs) vptr = &((*wcs)->crval);
	  type = FLOAT;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TCNAM	|
^TCNA	{
	  /* Rules 019-020. */
	  if (*wcs) vptr = &((*wcs)->cname);
	  type = STRING;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TCRDE	|
^TCRD	{
	  /* Rules 021-022. */
	  if (*wcs) vptr = &((*wcs)->crder);
	  type = FLOAT;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TCSYE	|
^TCSY	{
	  /* Rules 023-024. */
	  if (*wcs) vptr = &((*wcs)->csyer);
	  type = FLOAT;
	  if (yyleng == 5) {
	    BEGIN(CCCCCn);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^TPV	|
^TV	{
	  /* Rules 025-026. */
	  npptr = npv;
	  if (*wcs) vptr = &((*wcs)->pv);
	  type = FLOAT;
	  if (yyleng == 3) {
	    if (relax & (WCSHDR_all | WCSHDR_LONGKEY)) {
	      BEGIN(CCCn_ma);
	    } else if (relax & WCSHDR_reject) {
	      sprintf(errmsg, "Non-standard TPVn_ma keyword rejected");
	      BEGIN(ERROR);
	    } else {
	      BEGIN(DISCARD);
	    }
	  } else {
	    BEGIN(CCn_ma);
	  }
	}

^PROJP	{
	  /* Rule 027. */
	  npptr = npv;
	  if (*wcs) vptr = &((*wcs)->pv);
	  type = FLOAT;
	  BEGIN(PROJPm);
	}

^TPS	|
^TS	{
	  /* Rules 028-029. */
	  npptr = nps;
	  if (*wcs) vptr = &((*wcs)->ps);
	  type = STRING;
	  if (yyleng == 3) {
	    if (relax & (WCSHDR_all | WCSHDR_LONGKEY)) {
	      BEGIN(CCCn_ma);
	    } else if (relax & WCSHDR_reject) {
	      sprintf(errmsg, "Non-standard TPSn_ma keyword rejected");
	      BEGIN(ERROR);
	    } else {
	      BEGIN(DISCARD);
	    }
	  } else {
	    BEGIN(CCn_ma);
	  }
	}

^LONPOLE |
^LONP	{
	  /* Rules 030-031. */
	  if (*wcs) vptr = &((*wcs)->lonpole);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^LATPOLE |
^LATP	{
	  /* Rules 032-033. */
	  if (*wcs) vptr = &((*wcs)->latpole);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^RADECSYS {
	  /* Rule 034. */
	  unput(' ');
	  if (*wcs) vptr = (*wcs)->radesys;
	  type = STRING;
	  BEGIN(CCCCCCCa);
	}

^RADESYS |
^RADE	{
	  /* Rules 035-036. */
	  if (*wcs) vptr = (*wcs)->radesys;
	  type = STRING;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^EQUINOX |
^EQUI	 {
	  /* Rules 037-038. */
	  if (*wcs) vptr = &((*wcs)->equinox);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^EPOCH{ALT}"  " {
	  /* Rule 039. */
	  sscanf(yytext, "EPOCH%c", &a);
	
	  if (a == ' ' || relax & (WCSHDR_all | WCSHDR_EPOCHa)) {
	    if (*wcs) {
	      vptr = epoch;
	      if (a >= 'A') {
	        vptr = (void *)((double *)vptr + alts[a-'A'+1]);
	      }
	    }
	
	    unput(' ');
	    type = FLOAT;
	    BEGIN(CCCCCCCa);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "EPOCH keyword may not have an alternate "
	                    "version code");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

^RESTFREQ {
	  /* Rule 040. */
	  unput(' ');
	  if (*wcs) vptr = &((*wcs)->restfrq);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^RESTFRQ |
^RFRQ	{
	  /* Rules 041-042. */
	  if (*wcs) vptr = &((*wcs)->restfrq);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^RESTWAV |
^RWAV	{
	  /* Rules 043-044. */
	  if (*wcs) vptr = &((*wcs)->restwav);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^SPECSYS |
^SPEC	{
	  /* Rules 045-046. */
	  if (*wcs) vptr = (*wcs)->specsys;
	  type = STRING;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^SSYSOBS |
^SOBS	{
	  /* Rules 047-048. */
	  if (*wcs) vptr = (*wcs)->ssysobs;
	  type = STRING;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^VELREF{ALT}" " {
	  /* Rule 049. */
	  sscanf(yytext, "VELREF%c", &a);
	
	  if (a == ' ' || relax & (WCSHDR_all | WCSHDR_VELREFa)) {
	    if (*wcs) {
	      vptr = velref;
	      if (a >= 'A') {
	        vptr = (void *)((int *)vptr + alts[a-'A'+1]);
	      }
	    }
	
	    unput(' ');
	    type = INTEGER;
	    BEGIN(CCCCCCCa);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "VELREF keyword may not have an alternate "
	                    "version code");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

^VELOSYS |
^VSYS	{
	  /* Rules 050-051. */
	  if (*wcs) vptr = &((*wcs)->velosys);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^SSYSSRC |
^SSRC	{
	  /* Rules 052-053. */
	  if (*wcs) vptr = (*wcs)->ssyssrc;
	  type = STRING;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^VSOURCE{ALT} {
	  /* Rule 054. */
	  sscanf(yytext, "VSOURCE%c", &a);
	
	  if (relax & (WCSHDR_all | WCSHDR_VSOURCEa)) {
	    if (*wcs) {
	      vptr = vsource;
	      if (a >= 'A') {
	        vptr = (void *)((double *)vptr + alts[a-'A'+1]);
	      }
	    }
	
	    unput(' ');
	    type = FLOAT;
	    BEGIN(CCCCCCCa);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "Deprecated VSOURCEa keyword rejected");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

^ZSOURCE |
^ZSOU	{
	  /* Rules 055-056. */
	  if (*wcs) vptr = &((*wcs)->zsource);
	  type = FLOAT;
	  if (yyleng == 7) {
	    BEGIN(CCCCCCCa);
	  } else {
	    BEGIN(CCCCna);
	  }
	}

^OBSGEO-X |
^OBSGX	{
	  /* Rules 057-058. */
	  if (*wcs) vptr = (*wcs)->obsgeo;
	  type = FLOAT;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^OBSGEO-Y |
^OBSGY	{
	  /* Rules 059-060. */
	  if (*wcs) vptr = (*wcs)->obsgeo + 1;
	  type = FLOAT;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^OBSGEO-Z |
^OBSGZ	{
	  /* Rules 061-062. */
	  if (*wcs) vptr = (*wcs)->obsgeo + 2;
	  type = FLOAT;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^DATE-OBS |
^DOBS	{
	  /* Rules 063-064. */
	  if (*wcs) vptr = (*wcs)->dateobs;
	  type = STRING;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^DATE-AVG |
^DAVG {
	  /* Rules 065-066. */
	  if (*wcs) vptr = (*wcs)->dateavg;
	  type = STRING;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^MJD-OBS" " |
^MJDOB	{
	  /* Rules 067-068. */
	  if (*wcs) vptr = &((*wcs)->mjdobs);
	  type = FLOAT;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^MJD-AVG" " |
^MJDA {
	  /* Rules 069-070 */
	  if (*wcs) vptr = &((*wcs)->mjdavg);
	  type = FLOAT;
	  if (yyleng == 8) {
	    BEGIN(CCCCCCCC);
	  } else {
	    BEGIN(CCCCCn);
	  }
	}

^END" "{77} {
	  /* Rule 071. */
	  yyless(0);
	  if (wcsbth_ncards) {
	    sprintf(errmsg, "Illegal cards following END card");
	    BEGIN(ERROR);
	  } else {
	    BEGIN(DISCARD);
	  }
	}

^.	{
	  /* Rule 072. */
	  yyless(0);
	  BEGIN(DISCARD);
	}

<TCROTn>{I1}{ALT}" " |
<TCROTn>{I2}{ALT} {
	  /* Rules 073-074. */
	  sscanf(yytext, "%d%c", &n, &a);
	  if (a == ' ' || relax & (WCSHDR_all | WCSHDR_CROTAia)) {
	    if (pass == 2) {
	      i = wcsbth_colax(wcs, alts, n, a);
	      idx = i - 1;
	    }
	    BEGIN(VALUE);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "CROTAn keyword may not have an alternate "
	                    "version code");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

<TCROTn>{I3} {
	  /* Rule 075. */
	  sscanf(yytext, "%d", &n);
	  a = ' ';
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    idx = i - 1;
	  }
	  BEGIN(VALUE);
	}

<TCROTn>. {
	  /* Rule 076. */
	  BEGIN(DISCARD);
	}

<PROJPm>{I0}"  " {
	  /* Rule 077. */
	  if (relax & (WCSHDR_all | WCSHDR_PROJPn)) {
	    sscanf(yytext, "%d", &m);
	    i = 0;
	    a = ' ';
	    idx = -1;
	    BEGIN(VALUE);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "Defunct PROJPn keyword rejected");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

<PROJPm>. {
	  /* Rule 078. */
	  BEGIN(DISCARD);
	}

<CCCCCn>{I1}{ALT}" " |
<CCCCCn>{I2}{ALT} {
	  /* Rules 079-080. */
	  sscanf(yytext, "%d%c", &n, &a);

	  if (a == ' ' || (relax & (WCSHDR_all | WCSHDR_LONGKEY))) {
	    if (pass == 2) {
	      i = wcsbth_colax(wcs, alts, n, a);
	      idx = i - 1;
	    }
	    BEGIN(VALUE);

	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "Non-standard alternate keyword rejected");
	    BEGIN(ERROR);

	  } else {
	    BEGIN(DISCARD);
	  }
	}

<CCCCCn>{I3} {
	  /* Rules 81. */
	  sscanf(yytext, "%d", &n);
	  a = ' ';
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    idx = i - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCCna>{I1}{ALT}" " |
<CCCCna>{I2}{ALT} {
	  /* Rules 082-083. */
	  sscanf(yytext, "%d%c", &n, &a);
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    idx = i - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCCna>{I3} {
	  /* Rule 084. */
	  sscanf(yytext, "%3d", &n);
	  a = ' ';
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    idx = i - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCCna>. {
	  /* Rule 085. */
	  BEGIN(DISCARD);
	}

<CCCn_ka>{I1}_{I1}{ALT}" " |
<CCCn_ka>{I1}_{I2}{ALT} |
<CCCn_ka>{I2}_{I1}{ALT} |
<CCn_ka>{I1}_{I1}{ALT}"  " |
<CCn_ka>{I1}_{I2}{ALT}" " |
<CCn_ka>{I2}_{I1}{ALT}" " |
<CCn_ka>{I1}_{I3}{ALT} |
<CCn_ka>{I2}_{I2}{ALT} |
<CCn_ka>{I3}_{I1}{ALT} {
	  /* Rules 086-094. */
	  sscanf(yytext, "%d_%d%c", &n, &k, &a);
	  if (pass == 2) {
	    wcsp = *wcs;
	    if (a != ' ') {
	      wcsp += alts[a-'A'+1];
	    }
	
	    i = wcsbth_colax(wcs, alts, n, a);
	    j = wcsbth_colax(wcs, alts, k, a);
	    idx = (i-1)*(wcsp->naxis) + j - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCn_ka>{I1}_{I3} |
<CCCn_ka>{I2}_{I2} |
<CCCn_ka>{I3}_{I1} |
<CCn_ka>{I1}_{I4} |
<CCn_ka>{I2}_{I3} |
<CCn_ka>{I3}_{I2} |
<CCn_ka>{I4}_{I1} {
	  /* Rules 095-101. */
	  sscanf(yytext, "%d_%d", &n, &k);
	  a = ' ';
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    j = wcsbth_colax(wcs, alts, k, a);
	    idx = (i-1)*((*wcs)->naxis) + j - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCn_ka>. |
<CCn_ka>. {
	  /* Rule 102-103. */
	  BEGIN(DISCARD);
	}

<CCCn_ma>{I1}_{I0}{ALT}" " |
<CCCn_ma>{I1}_{I2}{ALT} |
<CCCn_ma>{I2}_{I0}{ALT} |
<CCn_ma>{I1}_{I0}{ALT}"  " |
<CCn_ma>{I1}_{I2}{ALT}" " |
<CCn_ma>{I2}_{I0}{ALT}" " |
<CCn_ma>{I1}_{I3}{ALT} |
<CCn_ma>{I2}_{I2}{ALT} |
<CCn_ma>{I3}_{I0}{ALT} {
	  /* Rules 104-112. */
	  sscanf(yytext, "%d_%d%c", &n, &m, &a);
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    idx = i - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCn_ma>{I1}_{I3} |
<CCCn_ma>{I1}_{I2} |
<CCCn_ma>{I1}_{I0} |
<CCn_ma>{I1}_{I4} |
<CCn_ma>{I2}_{I3} |
<CCn_ma>{I3}_{I2} |
<CCn_ma>{I4}_{I0} {
	  /* Rules 113-119. */
	  sscanf(yytext, "%d_%d", &n, &m);
	  a = ' ';
	  if (pass == 2) {
	    i = wcsbth_colax(wcs, alts, n, a);
	    idx = i - 1;
	  }
	  BEGIN(VALUE);
	}

<CCCn_ma>. |
<CCn_ma>. {
	  /* Rules 120-121. */
	  BEGIN(DISCARD);
	}

<CCCCCCCa>{ALT} {
	  /* Rule 122. */
	  idx = -1;
	  sscanf(yytext, "%c", &a);
	  BEGIN(VALUE);
	}

<CCCCCCCa>. {
	  /* Rule 123. */
	  BEGIN(DISCARD);
	}

<CCCCCCCC>. {
	  /* Rule 124. */
	  unput(yytext[0]);
	  idx = -1;
	  a = 0;
	  BEGIN(VALUE);
	}

<VALUE>=" "+ {
	  /* Rule 125. */
	  if (type == INTEGER) {
	    BEGIN(INTEGER_VAL);
	  } else if (type == FLOAT) {
	    BEGIN(FLOAT_VAL);
	  } else if (type == STRING) {
	    BEGIN(STRING_VAL);
	  } else {
	    sprintf(errmsg, "Internal parser ERROR, bad data type: %d", type);
	    BEGIN(ERROR);
	  }
	}

<VALUE>. {
	  /* Rule 126. */
	  sprintf(errmsg, "Invalid KEYWORD = VALUE syntax");
	  BEGIN(ERROR);
	}

<INTEGER_VAL>{INTEGER} {
	  /* Rule 127. */
	  if (pass == 1) {
	    wcsbth_naxes(n, k, a, alts, colalt, npptr);
	    BEGIN(FLUSH);
	
	  } else {
	    if (vptr) {
	      /* Determine the coordinate representation. */
	      for (iax = 0; iax < *nwcs; iax++) {
	        /* The loop here is for keywords that apply */
		/* to every alternate; these have a == 0. */
	        if (a >= 'A') {
	          iax = alts[a-'A'+1];
	        }
	
	        wptr = vptr;
	        if (iax) {
	          voff = (char *)(*wcs+iax) - (char *)(*wcs);
	          wptr = (void *)((char *)vptr + voff);
	        }
	
	        /* Apply keyword parameterization. */
	        if (idx >= 0) {
	          wptr = *((int **)wptr) + idx;
	        }
	
	        /* Read the keyvalue. */
	        sscanf(yytext, "%d", (int *)wptr);
	
	        if (a) break;
	      }
	
	      BEGIN(COMMENT);
	
	    } else {
	      sprintf(errmsg, "Internal parser ERROR, null int pointer");
	      BEGIN(ERROR);
	    }
	  }
	}

<INTEGER_VAL>. {
	  /* Rule 128. */
	  sprintf(errmsg, "An integer value was expected");
	  BEGIN(ERROR);
	}

<FLOAT_VAL>{FLOAT} {
	  /* Rule 129. */
	  if (pass == 1) {
	    wcsbth_naxes(n, k, a, alts, colalt, npptr);
	    BEGIN(FLUSH);
	
	  } else {
	    if (vptr) {
	      /* Determine the coordinate representation. */
	      for (iax = 0; iax < *nwcs; iax++) {
	        /* The loop here is for keywords like MJD-OBS that */
		/* apply to every alternate; these have a == 0.  */
	        if (a >= 'A') {
	          iax = alts[a-'A'+1];
	        }
	
	        wptr = vptr;
	        if (iax) {
	          voff = (char *)(*wcs+iax) - (char *)(*wcs);
	          wptr = (void *)((char *)vptr + voff);
	        }
	
	        /* Apply keyword parameterization. */
	        if (idx >= 0) {
	          wptr = *((double **)wptr) + idx;
	
	        } else if (npptr == npv) {
	          ipx = (*wcs+iax)->npv++;
	          (*wcs+iax)->pv[ipx].i = i;
	          (*wcs+iax)->pv[ipx].m = m;
	          wptr = &((*wcs+iax)->pv[ipx].value);
	        }
	
	        /* Read the keyvalue. */
	        sscanf(yytext, "%lf", (double *)wptr);
	
	        /* Flag the presence of TPn_ka, or TCn_ka and/or TCROTna. */
	        if (altlin) {
	          (*wcs+iax)->altlin |= altlin;
	          altlin = 0;
	        }
	
	        if (a) break;
	      }
	
	      BEGIN(COMMENT);
	
	    } else {
	      sprintf(errmsg, "Internal parser ERROR, null float pointer");
	      BEGIN(ERROR);
	    }
	  }
	}

<FLOAT_VAL>. {
	  /* Rule 130. */
	  sprintf(errmsg, "A floating-point value was expected");
	  BEGIN(ERROR);
	}

<STRING_VAL>{STRING} {
	  /* Rule 131. */
	  if (pass == 1) {
	    wcsbth_naxes(n, k, a, alts, colalt, npptr);
	    BEGIN(FLUSH);
	
	  } else {
	    if (vptr) {
	      /* Determine the coordinate representation. */
	      for (iax = 0; iax < *nwcs; iax++) {
	        /* The loop here is for keywords like DATE-OBS that */
		/* apply to every alternate; these have a == 0.   */
	        if (a >= 'A') {
	          iax = alts[a-'A'+1];
	        }
	
	        wptr = vptr;
	        if (iax) {
	          voff = (char *)(*wcs+iax) - (char *)(*wcs);
	          wptr = (void *)((char *)vptr + voff);
	        }
	
	        /* Apply keyword parameterization. */
	        if (idx >= 0) {
	          wptr = *((char (**)[72])wptr) + idx;
	
	        } else if (npptr == nps) {
	          ipx = (*wcs+iax)->nps++;
	          (*wcs+iax)->ps[ipx].i = i;
	          (*wcs+iax)->ps[ipx].m = m;
	          wptr = (*wcs+iax)->ps[ipx].value;
	        }
	
	        /* Read the keyvalue. */
	        cptr = (char *)wptr;
	        strcpy(cptr, yytext+1);
	
	        /* Squeeze out repeated quotes. */
	        ix = 0;
	        for (jx = 0; jx < 72; jx++) {
	          if (ix < jx) {
	            cptr[ix] = cptr[jx];
	          }
	
	          if (cptr[jx] == '\0') {
	            if (ix) cptr[ix-1] = '\0';
	            break;
	          } else if (cptr[jx] == '\'' && cptr[jx+1] == '\'') {
	            jx++;
	          }
	
	          ix++;
	        }
	
	        if (a) break;
	      }
	
	      BEGIN(COMMENT);
	
	    } else {
	      sprintf(errmsg, "Internal parser ERROR, null string pointer");
	      BEGIN(ERROR);
	    }
	  }
	}

<STRING_VAL>. {
	  /* Rule 132. */
	  sprintf(errmsg, "A string value was expected");
	  BEGIN(ERROR);
	}

<COMMENT>" "*\/.* |
<COMMENT>" "* {
	  /* Rules 133-134. */
	  BEGIN(FLUSH);
	}

<COMMENT>. {
	  /* Rule 135. */
	  sprintf(errmsg, "Malformed inline comment");
	  BEGIN(ERROR);
	}

<DISCARD>.* {
	  /* Rule 136. */
	  if (pass == 2) {
	    if (ctrl < 0) {
	      /* Preserve discards. */
	      if (hptr < wcsbth_hdr-80) {
	        strncpy(hptr, wcsbth_hdr-80, 80);
	      }
	      hptr += 80;
	
	    } else if (ctrl > 2) {
	      fprintf(stderr, "%.80s\n  Discarded.\n", wcsbth_hdr-80);
	    }
	  }
	  BEGIN(FLUSH);
	}

<ERROR>.* {
	  /* Rule 137. */
	  (*nreject)++;
	  if (pass == 2) {
	    if (ctrl == -1) {
	      if (hptr < wcsbth_hdr-80) {
	        /* Preserve rejects. */
	        strncpy(hptr, wcsbth_hdr-80, 80);
	      }
	      hptr += 80;
	    }
	
	    if (abs(ctrl) > 1) {
	      fprintf(stderr, "%.80s\n%4d: %s.\n", wcsbth_hdr-80, *nreject,
	        errmsg);
	    }
	  }
	  BEGIN(FLUSH);
	}

<FLUSH>.*\n {
	  /* Rule 138. */
	  i = j = k = m = n = 0;
	  a = ' ';
	  type = -1;
	  altlin = 0;
	  npptr = 0x0;
	  BEGIN(INITIAL);
	}

<<EOF>> {
	  /* Rule unnumbered: End-of-input. */
	  if (pass == 1) {
	    if ((status = wcsbth_inits(colalt, npv, nps, nwcs, wcs, alts)) ||
	         *nwcs == 0) {
	      yy_delete_buffer(YY_CURRENT_BUFFER);
	      return status;
	    }
	
	    if (abs(ctrl) > 2) {
	      if (*nwcs == 1) {
	        fprintf(stderr, "Found one coordinate representation.\n");
	      } else {
	        fprintf(stderr, "Found %d coordinate representations.\n",
	          *nwcs);
	      }
	    }
	
	    wcsbth_hdr = header;
	    wcsbth_ncards = ncards;
	    *nreject = 0;
	
	    pass = 2;
	    i = j = k = m = n = 0;
	    a = ' ';
	    type = -1;
	
	    yyrestart(yyin);
	
	  } else {
	    if (ctrl < 0) {
	      *hptr = '\0';
	    } else if (ctrl == 1) {
	      fprintf(stderr, "%d WCS cards were rejected.\n", *nreject);
	    }
	
	    status = wcsbth_final(alts, epoch, velref, vsource, nwcs, wcs);
	    yy_delete_buffer(YY_CURRENT_BUFFER);
	    return 0;
	  }
	}

%%

/*----------------------------------------------------------------------------
*   Determine the number of coordinate representations (up to 27) and the
*   table columns associated with in each, and count the number of TVn_ma and
*   TSn_ma cards in each representation.
*---------------------------------------------------------------------------*/

void wcsbth_naxes(int n, int k, char a, int alts[], int colalt[], int *npptr)

{
  /* During the first pass alts[] is used to determine the number of        */
  /* coordinate representations (up to 27).                                 */
  /*                                                                        */
  /* colalt[] is used as a 2-D bit array of dimension (1+NCOL) * 27 which   */
  /* records the table columns that are associated with WCS keywords with   */
  /* an "a" descriptor.  At the end of the first pass this is used by       */
  /* wcsbth_inits() to determine the number of coordinate axes in each      */
  /* representation and the corresponding table column numbers.             */

  int iax, ncols;

  iax = 0;
  if (a != ' ') {
    iax = a - 'A' + 1;
  }

  alts[iax] = 1;

  ncols = colalt[0];

  if (0 < n && n <= ncols) {
    colalt[n] |= (1 << iax);
  }

  if (0 < k && k <= ncols) {
    colalt[k] |= (1 << iax);
  }

  if (npptr) {
    npptr[iax]++;
  }
}


/*----------------------------------------------------------------------------
*   Allocate memory for an array of the required number of wcsprm structs and
*   initialize each of them.
*---------------------------------------------------------------------------*/

int wcsbth_inits(
  int colalt[],
  int npv[],
  int nps[],
  int *nwcs,
  struct wcsprm **wcs,
  int alts[])

{
  int iax, icol, ix, mask, ncols, npsmax, npvmax, status = 0;
  struct wcsprm *wcsp;

  /* Find the number of coordinate representations. */
  *nwcs = 0;
  for (iax = 0; iax < 27; iax++) {
    if (alts[iax]) {
      (*nwcs)++;
    }
  }

  if (*nwcs) {
    /* Allocate memory for the required number of wcsprm structs. */
    if (!(*wcs = calloc(*nwcs, sizeof(struct wcsprm)))) {
      return 2;
    }

    /* Record the current values of NPVMAX and NPSMAX. */
    npvmax = wcsnpv(-1);
    npsmax = wcsnps(-1);

    /* Determine the number of axes in each coordinate representation. */
    ncols = colalt[0];
    for (iax = 0, mask = 1; iax < 27; iax++, mask <<= 1) {
      if (alts[iax]) {
        alts[iax] = 0;
        for (icol = 1; icol <= ncols; icol++) {
          if (colalt[icol] & mask) {
            alts[iax]++;
          }
        }
      }
    }

    /* Initialize each wcsprm struct. */
    wcsp = *wcs;
    *nwcs = 0;
    for (iax = 0; iax < 27; iax++) {
      if (alts[iax]) {
        wcsp->flag = -1;
        wcsnpv(npv[iax]);
        wcsnps(nps[iax]);
        if ((status = wcsini(1, alts[iax], wcsp))) {
          wcsvfree(nwcs, wcs);
          break;
        }

        /* Record the alternate version code. */
        if (iax) {
          wcsp->alt[0] = 'A' + iax - 1;
        }

        /* Record the table column numbers. */
        mask = (1 << iax);
        for (icol = 1, ix = 0; icol <= ncols; icol++) {
          if (colalt[icol] & mask) {
            wcsp->colax[ix++] = icol;
          }
        }

        /* In the second pass alts[] indexes the array of wcsprm structs. */
        alts[iax] = (*nwcs)++;

        wcsp++;
      }
    }

    /* Restore the original values of NPVMAX and NPSMAX. */
    wcsnpv(npvmax);
    wcsnps(npsmax);
  }

  return status;
}


/*----------------------------------------------------------------------------
*   Return the axis number associated with the specified column number in a
*   particular coordinate representation.
*---------------------------------------------------------------------------*/

int wcsbth_colax(struct wcsprm **wcs, int alts[], int n, char a)

{
  int ix;
  struct wcsprm *wcsp;

  wcsp = *wcs;
  if (a != ' ') {
    wcsp += alts[a-'A'+1];
  }

  for (ix = 0; ix < wcsp->naxis; ix++) {
    if (wcsp->colax[ix] == n) {
      return ++ix;
    }
  }

  return 0;
}


/*----------------------------------------------------------------------------
*   Interpret any VELREF cards encountered for each coordinate representation.
*---------------------------------------------------------------------------*/

int wcsbth_final(
  int alts[],
  double epoch[],
  int velref[],
  double vsource[],
  int *nwcs,
  struct wcsprm **wcs)

{
  static char *specsys[] = {"LSRK", "BARYCENT", "TOPOCENT",
                            "LSRD", "GEOCENTR", "SOURCE", "GALACTOC"};
  int iax, ivf, status;
  double beta, c = 299792458.0;

  for (iax = 0; iax < *nwcs; iax++) {
    /* Check for EPOCH overriding EQUINOXa. */
    if (undefined((*wcs+iax)->equinox) && !undefined(epoch[iax])) {
      /* Set EQUINOXa. */
      (*wcs+iax)->equinox = epoch[iax];
    }

    /* Check for VELREF overriding SPECSYSa. */
    if (velref[iax]) {
      /* Set SPECSYSa. */
      if ((*wcs+iax)->specsys[0] == '\0') {
        ivf = velref[iax]%256 - 1;
        if (0 <= ivf && ivf < 7) {
          sprintf((*wcs+iax)->specsys, "%s", specsys[ivf]);
        }
      }
    }

    /* Check for VSOURCEa overriding ZSOURCEa. */
    if (undefined((*wcs+iax)->zsource) && !undefined(vsource[iax])) {
      /* Convert relativistic Doppler velocity to redshift. */
      beta = vsource[iax]/c;
      (*wcs+iax)->zsource = (1.0+beta)/sqrt(1.0 - beta*beta) - 1.0;
    }

    /* Interpret -TAB header cards. */
    if ((status = wcstab(*wcs+iax))) {
       wcsvfree(nwcs, wcs);
       return status;
    }
  }

  return 0;
}
