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
*   $Id: wcspih.l,v 4.2.1.9 2007/08/03 05:17:55 cal103 Exp $
*=============================================================================
*
*   wcspih.l is a Flex description file containing a lexical scanner
*   definition for parsing the WCS keyrecords for a primary image or image
*   extension from a FITS header.
*
*   It requires Flex v2.5.4 or later.
*
*   Refer to wcshdr.h for a description of the user interface and operating
*   notes.
*
*   The flawed definition of WCSAXESa and its nullifying effect on NAXIS
*   forces the scanner to be implemented in two passes.  A first pass is
*   required to determine the number of coordinate representations (up to 27)
*   and the number of coordinate axes in each; it also counts the number of
*   PVi_ma and PSi_ma keywords in each representation.
*
*   On completion of the first pass, memory is allocated for an array of the
*   required number of wcsprm structs and each of these is initialized
*   appropriately.  These structs are filled in the second pass.
*
*   The parser does not check for duplicated keywords, it accepts the last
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
%x CROTAi PROJPn
%x CCCCCia CCi_ja CCi_ma CCCCCCCa CCCCCCCC
%x VALUE
%x INTEGER_VAL FLOAT_VAL STRING_VAL
%x COMMENT
%x DISCARD ERROR FLUSH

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

#define YY_DECL int wcspih(char *header, int nkeyrec, int relax, int ctrl, \
                           int *nreject, int *nwcs, struct wcsprm **wcs)

#define YY_INPUT(inbuff, count, bufsize) \
	{ \
	  if (wcspih_nkeyrec) { \
	    strncpy(inbuff, wcspih_hdr, 80); \
	    inbuff[80] = '\n'; \
	    wcspih_hdr += 80; \
	    wcspih_nkeyrec--; \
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
char *wcspih_hdr;
int  wcspih_nkeyrec;

void wcspih_naxes(int naxis, int i, int j, char a, int alts[], int *npptr);
int  wcspih_inits(int alts[], int npv[], int nps[], int *nwcs,
                  struct wcsprm **wcs);
int  wcspih_final(int alts[], double epoch[], int velref[], double vsource[],
                  int *nwcs, struct wcsprm **wcs);

%}

%%
        /* Keyword indices, as used in the WCS papers, e.g. PCi_ja, PVi_ma. */
        char a;
	int  i, j, m;

	char *cptr, errmsg[80], *hptr, *keep;
	int  altlin, alts[27], iax, idx, ipx, ix, jx, naxis, *npptr,
	     nps[27], npv[27], pass, status, type, velref[27], voff;
	double epoch[27], vsource[27];
	void *vptr, *wptr;
	struct wcsprm *wcsp;
	
	naxis = 0;
	for (iax = 0; iax < 27; iax++) {
	  alts[iax] = 0;
	  npv[iax] = 0;
	  nps[iax] = 0;
	  epoch[iax]   = UNDEFINED;
	  velref[iax]  = 0;
	  vsource[iax] = UNDEFINED;
	}
	
	wcspih_hdr = header;
	wcspih_nkeyrec = nkeyrec;
	
	hptr = header;
	keep = 0x0;
	*nreject = 0;
	*nwcs = 0;
	*wcs  = 0x0;
	
	pass = 1;
	a = ' ';
	i = j = m = 0;
	idx  = -1;
	type = -1;
	altlin = 0;
	npptr = 0x0;
	vptr  = 0x0;
	
	BEGIN(INITIAL);


^NAXIS"   = "" "*{INTEGER} {
	  /* Rule 001. */
	  if (pass == 1) {
	    sscanf(yytext, "NAXIS   = %d", &naxis);
	  }
	
	  if (naxis < 0) {
	    sprintf(errmsg, "Negative value of NAXIS ignored: %d", naxis);
	    naxis = 0;
	    BEGIN(ERROR);
	  } else {
	    yyless(0);
	    BEGIN(DISCARD);
	  }
	}

^WCSAXES{ALT}=" "" "*{INTEGER} {
	  /* Rule 002. */
	  if (pass == 1) {
	    sscanf(yytext, "WCSAXES%c= %d", &a, &i);
	    wcspih_naxes(naxis, i, 0, a, alts, 0);
	  }
	  BEGIN(FLUSH);
	}

^WCSNAME {
	  /* Rule 003. */
	  if (pass == 2) vptr = (*wcs)->wcsname;
	  type = STRING;
	  BEGIN(CCCCCCCa);
	}

^CRPIX	{
	  /* Rule 004. */
	  if (pass == 2) vptr = &((*wcs)->crpix);
	  type = FLOAT;
	  BEGIN(CCCCCia);
	}

^PC	{
	  /* Rule 005. */
	  if (pass == 2) {
	    vptr = &((*wcs)->pc);
	    altlin = 1;
	  }
	  type = FLOAT;
	  BEGIN(CCi_ja);
	}

^CD	{
	  /* Rule 006. */
	  if (pass == 2) {
	    vptr = &((*wcs)->cd);
	    altlin = 2;
	  }
	  type = FLOAT;
	  BEGIN(CCi_ja);
	}

^CDELT	{
	  /* Rule 007. */
	  if (pass == 2) vptr = &((*wcs)->cdelt);
	  type = FLOAT;
	  BEGIN(CCCCCia);
	}

^CROTA	{
	  /* Rule 008. */
	  if (pass == 2) {
	    vptr = &((*wcs)->crota);
	    altlin = 4;
	  }
	  type = FLOAT;
	  BEGIN(CROTAi);
	}

^CUNIT	{
	  /* Rule 009. */
	  if (pass == 2) vptr = &((*wcs)->cunit);
	  type = STRING;
	  BEGIN(CCCCCia);
	}

^CTYPE	{
	  /* Rule 010. */
	  if (pass == 2) vptr = &((*wcs)->ctype);
	  type = STRING;
	  BEGIN(CCCCCia);
	}

^CRVAL	{
	  /* Rule 011. */
	  if (pass == 2) vptr = &((*wcs)->crval);
	  type = FLOAT;
	  BEGIN(CCCCCia);
	}

^CNAME	{
	  /* Rule 012. */
	  if (pass == 2) vptr = &((*wcs)->cname);
	  type = STRING;
	  BEGIN(CCCCCia);
	}

^CRDER	{
	  /* Rule 013. */
	  if (pass == 2) vptr = &((*wcs)->crder);
	  type = FLOAT;
	  BEGIN(CCCCCia);
	}

^CSYER	{
	  /* Rule 014. */
	  if (pass == 2) vptr = &((*wcs)->csyer);
	  type = FLOAT;
	  BEGIN(CCCCCia);
	}

^PV	{
	  /* Rule 015. */
	  npptr = npv;
	  if (pass == 2) vptr = &((*wcs)->pv);
	  type = FLOAT;
	  BEGIN(CCi_ma);
	}

^PROJP	{
	  /* Rule 016. */
	  npptr = npv;
	  if (pass == 2) vptr = &((*wcs)->pv);
	  type = FLOAT;
	  BEGIN(PROJPn);
	}

^PS	{
	  /* Rule 017. */
	  npptr = nps;
	  if (pass == 2) vptr = &((*wcs)->ps);
	  type = STRING;
	  BEGIN(CCi_ma);
	}

^LONPOLE {
	  /* Rule 018. */
	  if (pass == 2) vptr = &((*wcs)->lonpole);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^LATPOLE {
	  /* Rule 019. */
	  if (pass == 2) vptr = &((*wcs)->latpole);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^RADECSYS {
	  /* Rule 020. */
	  if (relax & WCSHDR_RADECSYS) {
	    unput(' ');
	    if (pass == 2) vptr = (*wcs)->radesys;
	    type = STRING;
	    BEGIN(CCCCCCCa);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "RADECSYS is non-standard, use RADESYSa");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

^RADESYS {
	  /* Rule 021. */
	  if (pass == 2) vptr = (*wcs)->radesys;
	  type = STRING;
	  BEGIN(CCCCCCCa);
	}

^EQUINOX {
	  /* Rule 022. */
	  if (pass == 2) vptr = &((*wcs)->equinox);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^EPOCH{ALT}"  " {
	  /* Rule 023. */
	  sscanf(yytext, "EPOCH%c", &a);
	
	  if (a == ' ' || relax & WCSHDR_EPOCHa) {
	    if (pass == 2) {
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
	  /* Rule 024. */
	  unput(' ');
	  if (pass == 2) vptr = &((*wcs)->restfrq);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^RESTFRQ {
	  /* Rule 025. */
	  if (pass == 2) vptr = &((*wcs)->restfrq);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^RESTWAV {
	  /* Rule 026. */
	  if (pass == 2) vptr = &((*wcs)->restwav);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^SPECSYS {
	  /* Rule 027. */
	  if (pass == 2) vptr = (*wcs)->specsys;
	  type = STRING;
	  BEGIN(CCCCCCCa);
	}

^SSYSOBS {
	  /* Rule 028. */
	  if (pass == 2) vptr = (*wcs)->ssysobs;
	  type = STRING;
	  BEGIN(CCCCCCCa);
	}

^VELREF{ALT}" " {
	  /* Rule 029. */
	  sscanf(yytext, "VELREF%c", &a);
	
	  if (a == ' ' || relax & WCSHDR_VELREFa) {
	    if (pass == 2) {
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

^VELOSYS {
	  /* Rule 030. */
	  if (pass == 2) vptr = &((*wcs)->velosys);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^SSYSSRC {
	  /* Rule 031. */
	  if (pass == 2) vptr = (*wcs)->ssyssrc;
	  type = STRING;
	  BEGIN(CCCCCCCa);
	}

^VSOURCE{ALT} {
	  /* Rule 032. */
	  sscanf(yytext, "VSOURCE%c", &a);
	
	  if (relax & WCSHDR_VSOURCEa) {
	    if (pass == 2) {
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

^ZSOURCE {
	  /* Rule 033. */
	  if (pass == 2) vptr = &((*wcs)->zsource);
	  type = FLOAT;
	  BEGIN(CCCCCCCa);
	}

^OBSGEO-X {
	  /* Rule 034. */
	  if (pass == 2) vptr = (*wcs)->obsgeo;
	  type = FLOAT;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^OBSGEO-Y {
	  /* Rule 035. */
	  if (pass == 2) vptr = (*wcs)->obsgeo + 1;
	  type = FLOAT;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^OBSGEO-Z {
	  /* Rule 036. */
	  if (pass == 2) vptr = (*wcs)->obsgeo + 2;
	  type = FLOAT;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^DATE-OBS {
	  /* Rule 037. */
	  if (pass == 2) vptr = (*wcs)->dateobs;
	  type = STRING;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^DATE-AVG {
	  /* Rule 038. */
	  if (pass == 2) vptr = (*wcs)->dateavg;
	  type = STRING;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^MJD-OBS" " {
	  /* Rule 039. */
	  if (pass == 2) vptr = &((*wcs)->mjdobs);
	  type = FLOAT;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^MJD-AVG" " {
	  /* Rule 040 */
	  if (pass == 2) vptr = &((*wcs)->mjdavg);
	  type = FLOAT;
	  if (ctrl < -10) keep = wcspih_hdr - 80;
	  BEGIN(CCCCCCCC);
	}

^END" "{77} {
	  /* Rule 041. */
	  yyless(0);
	  if (wcspih_nkeyrec) {
	    sprintf(errmsg, "Illegal keyrecords following END keyrecord");
	    BEGIN(ERROR);
	  } else {
	    BEGIN(DISCARD);
	  }
	}

^.	{
	  /* Rule 042. */
	  yyless(0);
	  BEGIN(DISCARD);
	}

<CROTAi>{I1}{ALT}" " |
<CROTAi>{I2}{ALT} {
	  /* Rules 043-044. */
	  sscanf(yytext, "%d%c", &i, &a);
	  if (a == ' ' || relax & WCSHDR_CROTAia) {
	    idx = i - 1;
	    BEGIN(VALUE);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "CROTAn keyword may not have an alternate "
	                    "version code");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

<CROTAi>{I3} {
	  /* Rule 045. */
	  sscanf(yytext, "%d", &i);
	  a = ' ';
	  idx = i - 1;
	  BEGIN(VALUE);
	}

<CROTAi>. {
	  /* Rule 046. */
	  BEGIN(DISCARD);
	}

<PROJPn>{I0}"  " {
	  /* Rule 047. */
	  if (relax & WCSHDR_PROJPn) {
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

<PROJPn>. {
	  /* Rule 048. */
	  BEGIN(DISCARD);
	}

<CCCCCia>{I1}{ALT}" " |
<CCCCCia>{I2}{ALT} {
	  /* Rules 049-050. */
	  sscanf(yytext, "%d%c", &i, &a);
	  idx = i - 1;
	  BEGIN(VALUE);
	}

<CCCCCia>{I3} {
	  /* Rule 051. */
	  sscanf(yytext, "%3d", &i);
	  a = ' ';
	  idx = i - 1;
	  BEGIN(VALUE);
	}

<CCCCCia>. {
	  /* Rule 052. */
	  BEGIN(DISCARD);
	}

<CCi_ja>{I1}_{I1}{ALT}"  " |
<CCi_ja>{I1}_{I2}{ALT}" " |
<CCi_ja>{I2}_{I1}{ALT}" " |
<CCi_ja>{I1}_{I3}{ALT} |
<CCi_ja>{I2}_{I2}{ALT} |
<CCi_ja>{I3}_{I1}{ALT} {
	  /* Rules 053-058. */
	  sscanf(yytext, "%d_%d%c", &i, &j, &a);
	  if (pass == 2) {
	    wcsp = *wcs;
	    if (a != ' ') {
	      wcsp += alts[a-'A'+1];
	    }
	
	    idx = (i-1)*(wcsp->naxis) + j - 1;
	  }
	  BEGIN(VALUE);
	}

<CCi_ja>{I1}_{I4} |
<CCi_ja>{I2}_{I3} |
<CCi_ja>{I3}_{I2} |
<CCi_ja>{I4}_{I1} {
	  /* Rules 059-062. */
	  sscanf(yytext, "%d_%d", &i, &j);
	  a = ' ';
	  if (pass == 2) {
	    idx = (i-1)*((*wcs)->naxis) + j - 1;
	  }
	  BEGIN(VALUE);
	}

<CCi_ja>{I0}{6} {
	  /* Rule 063: This covers the defunct forms CD00i00j and PC00i00j. */
	  if (((relax & WCSHDR_PC00i00j) && (altlin == 1)) ||
	      ((relax & WCSHDR_CD00i00j) && (altlin == 2))) {
	    sscanf(yytext, "%3d%3d", &i, &j);
	    a = ' ';
	    if (pass == 2) {
	      idx = (i-1)*((*wcs)->naxis) + j - 1;
	    }
	    BEGIN(VALUE);
	
	  } else if (relax & WCSHDR_reject) {
	    sprintf(errmsg, "Defunct form of %si_ja keyword",
	                     (altlin==1) ? "PC" : "CD");
	    BEGIN(ERROR);
	
	  } else {
	    BEGIN(DISCARD);
	  }
	}

<CCi_ja>. {
	  /* Rule 064. */
	  BEGIN(DISCARD);
	}

<CCi_ma>{I1}_{I0}{ALT}"  " |
<CCi_ma>{I1}_{I2}{ALT}" " |
<CCi_ma>{I2}_{I0}{ALT}" " |
<CCi_ma>{I1}_{I3}{ALT} |
<CCi_ma>{I2}_{I2}{ALT} |
<CCi_ma>{I3}_{I0}{ALT} {
	  /* Rules 065-070. */
	  sscanf(yytext, "%d_%d%c", &i, &m, &a);
	  idx = -1;
	  BEGIN(VALUE);
	}

<CCi_ma>{I1}_{I4} |
<CCi_ma>{I2}_{I3} |
<CCi_ma>{I3}_{I2} |
<CCi_ma>{I4}_{I0} {
	  /* Rules 071-074. */
	  sscanf(yytext, "%d_%d", &i, &m);
	  a = ' ';
	  idx = -1;
	  BEGIN(VALUE);
	}

<CCi_ma>. {
	  /* Rule 075. */
	  BEGIN(DISCARD);
	}

<CCCCCCCa>{ALT} {
	  /* Rule 076. */
	  idx = -1;
	  sscanf(yytext, "%c", &a);
	  BEGIN(VALUE);
	}

<CCCCCCCa>. {
	  /* Rule 077. */
	  BEGIN(DISCARD);
	}

<CCCCCCCC>. {
	  /* Rule 078. */
	  unput(yytext[0]);
	  idx = -1;
	  a = 0;
	  BEGIN(VALUE);
	}

<VALUE>=" "+ {
	  /* Rule 079. */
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
	  /* Rule 080. */
	  sprintf(errmsg, "Invalid KEYWORD = VALUE syntax");
	  BEGIN(ERROR);
	}

<INTEGER_VAL>{INTEGER} {
	  /* Rule 081. */
	  if (pass == 1) {
	    wcspih_naxes(naxis, i, j, a, alts, npptr);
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
	  /* Rule 082. */
	  sprintf(errmsg, "An integer value was expected");
	  BEGIN(ERROR);
	}

<FLOAT_VAL>{FLOAT} {
	  /* Rule 083. */
	  if (pass == 1) {
	    wcspih_naxes(naxis, i, j, a, alts, npptr);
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
	
	        /* Flag the presence of PCi_ja, or CDi_ja and/or CROTAia. */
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
	  /* Rule 084. */
	  sprintf(errmsg, "A floating-point value was expected");
	  BEGIN(ERROR);
	}

<STRING_VAL>{STRING} {
	  /* Rule 085. */
	  if (pass == 1) {
	    wcspih_naxes(naxis, i, j, a, alts, npptr);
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
	  /* Rule 086. */
	  sprintf(errmsg, "A string value was expected");
	  BEGIN(ERROR);
	}

<COMMENT>" "*\/.* |
<COMMENT>" "* {
	  /* Rules 087-088. */
	  BEGIN(FLUSH);
	}

<COMMENT>. {
	  /* Rule 089. */
	  sprintf(errmsg, "Malformed inline comment");
	  BEGIN(ERROR);
	}

<DISCARD>.* {
	  /* Rule 090. */
	  if (pass == 2) {
	    if (ctrl < 0) {
	      /* Preserve discards. */
	      keep = wcspih_hdr - 80;
	
	    } else if (ctrl > 2) {
	      fprintf(stderr, "%.80s\n  Discarded.\n", wcspih_hdr-80);
	    }
	  }
	  BEGIN(FLUSH);
	}

<ERROR>.* {
	  /* Rule 091. */
	  (*nreject)++;
	  if (pass == 2) {
	    if (ctrl%10 == -1) {
	      /* Preserve rejects. */
	      keep = wcspih_hdr - 80;
	    }
	
	    if (abs(ctrl%10) > 1) {
	      fprintf(stderr, "%.80s\n%4d: %s.\n", wcspih_hdr-80, *nreject,
	        errmsg);
	    }
	  }
	  BEGIN(FLUSH);
	}

<FLUSH>.*\n {
	  /* Rule 092. */
	  if (pass == 2 && keep) {
	    if (hptr < keep) {
	      strncpy(hptr, keep, 80);
	    }
	    hptr += 80;
	  }
	
	  i = j = m = 0;
	  a = ' ';
	  type = -1;
	  keep = 0x0;
	  altlin = 0;
	  npptr = 0x0;
	  BEGIN(INITIAL);
	}

<<EOF>> {
	  /* Rule unnumbered: End-of-input. */
	  if (pass == 1) {
	    if ((status = wcspih_inits(alts, npv, nps, nwcs, wcs) ||
	         *nwcs == 0)) {
	      yy_delete_buffer(YY_CURRENT_BUFFER);
	      return status;
	    }
	
	    if (abs(ctrl%10) > 2) {
	      if (*nwcs == 1) {
	        fprintf(stderr, "Found one coordinate representation.\n");
	      } else {
	        fprintf(stderr, "Found %d coordinate representations.\n",
	          *nwcs);
	      }
	    }
	
	    wcspih_hdr = header;
	    wcspih_nkeyrec = nkeyrec;
	    *nreject = 0;
	
	    pass = 2;
	    i = j = m = 0;
	    a = ' ';
	    type = -1;
	
	    yyrestart(yyin);
	
	  } else {
	    if (ctrl < 0) {
	      *hptr = '\0';
	    } else if (ctrl == 1) {
	      fprintf(stderr, "%d WCS keyrecords were rejected.\n",
                *nreject);
	    }
	
	    status = wcspih_final(alts, epoch, velref, vsource, nwcs, wcs);
	
	    yy_delete_buffer(YY_CURRENT_BUFFER);
	    return 0;
	  }
	}

%%

/*----------------------------------------------------------------------------
*   Determine the number of coordinate representations (up to 27) and the
*   number of coordinate axes in each, and count the number of PVi_ma and
*   PSi_ma keywords in each representation.
*---------------------------------------------------------------------------*/

void wcspih_naxes(int naxis, int i, int j, char a, int alts[], int *npptr)

{
  /* On the first pass alts[] is used to determine the number of axes */
  /* for each of the 27 possible alternate coordinate descriptions.   */
  int iax, *ip;

  iax = 0;
  if (a != ' ') {
    iax = a - 'A' + 1;
  }

  ip = alts + iax;

  if (*ip < naxis) {
    *ip = naxis;
  }

  /* i or j can be greater than naxis. */
  if (*ip < i) {
    *ip = i;
  }

  if (*ip < j) {
    *ip = j;
  }

  if (npptr) {
    npptr[iax]++;
  }
}


/*----------------------------------------------------------------------------
*   Allocate memory for an array of the required number of wcsprm structs and
*   initialize each of them.
*---------------------------------------------------------------------------*/

int wcspih_inits(
  int alts[],
  int npv[],
  int nps[],
  int *nwcs,
  struct wcsprm **wcs)

{
  int iax, npsmax, npvmax, status = 0;
  struct wcsprm *wcsp;

  /* Find the number of coordinate descriptions. */
  *nwcs = 0;
  for (iax = 0; iax < 27; iax++) {
    if (alts[iax]) (*nwcs)++;
  }

  if (*nwcs) {
    /* Allocate memory for the required number of wcsprm structs. */
    if (!(*wcs = calloc(*nwcs, sizeof(struct wcsprm)))) {
      return 2;
    }

    /* Record the current values of NPVMAX and NPSMAX. */
    npvmax = wcsnpv(-1);
    npsmax = wcsnps(-1);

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

        /* On the second pass alts[] indexes the array of wcsprm structs. */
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
*   Interpret any VELREF keywords encountered for each coordinate
*   representation.
*---------------------------------------------------------------------------*/

int wcspih_final(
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

    /* Interpret -TAB header keywords. */
    if ((status = wcstab(*wcs+iax))) {
       wcsvfree(nwcs, wcs);
       return status;
    }
  }

  return 0;
}
