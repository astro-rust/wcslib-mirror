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
  $Id: wcsutrn.l,v 8.10 2026/09/27 05:44:33 mcalabre Exp $
*=============================================================================
*
* wcsutrn.l is a Flex description file containing the definition of a lexical
* scanner that translates non-standard FITS units specifications.
*
* It requires Flex v2.5.4 or later.
*
* Refer to wcsunits.h for a description of the user interface and operating
* notes.
*
*===========================================================================*/

/* Options. */
%option full
%option 8bit
%option never-interactive
%option noinput
%option noyywrap
%option outfile="wcsutrn.c"
%option prefix="wcsutrn"
%option reentrant
%option extra-type="struct wcsutrn_extra *"

/* Exclusive start states. */
%x NEXT FLUSH

%{
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "wcserr.h"
#include "wcsunits.h"

// User data associated with yyscanner.
struct wcsutrn_extra {
  // Used in preempting the call to exit() by yy_fatal_error().
  jmp_buf abort_jmp_env;
};

#define YY_DECL int wcsutrne_scanner(int ctrl, char unitstr[], \
 struct wcserr **err, yyscan_t yyscanner)

// Dummy definition to circumvent compiler warnings.
#define YY_INPUT(inbuff, count, bufsize) { count = YY_NULL; }

// Preempt the call to exit() by yy_fatal_error().
#define exit(status) longjmp(yyextra->abort_jmp_env, status);

// Internal helper functions.
static YY_DECL;

%}

%%
	static const char *function = "wcsutrne_scanner";
	
	char orig[80], subs[80];
	*orig = '\0';
	*subs = '\0';
	
	int bracket = 0;
	int unsafe  = 0;
	int status  = -1;
	
	yy_delete_buffer(YY_CURRENT_BUFFER, yyscanner);
	yy_scan_string(unitstr, yyscanner);
	*unitstr = '\0';
	
	BEGIN(INITIAL);
	
	#ifdef DEBUG
	fprintf(stderr, "\n%s ->\n", unitstr);
	#endif

^" "*"[" {
	  // Looks like a keycomment.
	  strcat(unitstr, "[");
	  bracket = 1;
	}

" "+/[A-Za-z] {
	  // Preserve whitespace that denotes multiplication, i.e. following a
	  // number or closing parenthesis.
	  size_t len = strlen(unitstr);
	  if (len && strchr(")0123456789", unitstr[len-1])) {
	    strcat(unitstr, " ");
	  }
	}

" "+	  // Discard leading whitespace.

[^A-Za-z] {
	  // Non-alphabetic character.
	  strcat(unitstr, yytext);
	  if (bracket && *yytext == ']') {
	    BEGIN(FLUSH);
	  }
	}

Angstroms|angstroms? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "Angstrom", 80);
	  BEGIN(NEXT);
	}

arcmins|ARCMINS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "arcmin", 80);
	  BEGIN(NEXT);
	}

arcsecs|ARCSECS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "arcsec", 80);
	  BEGIN(NEXT);
	}

BEAM	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "beam", 80);
	  BEGIN(NEXT);
	}

Byte	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "byte", 80);
	  BEGIN(NEXT);
	}

days?|DAYS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "d", 80);
	  BEGIN(NEXT);
	}

D	{
	  unsafe = 1;
	  strncpy(orig, yytext, 80);
	  strncpy(subs, (ctrl & 4) ? "d" : "D", 80);
	  BEGIN(NEXT);
	}

degrees?|Deg|Degrees?|DEG|DEGREES? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "deg", 80);
	  BEGIN(NEXT);
	}

GHZ	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "GHz", 80);
	  BEGIN(NEXT);
	}

hr|HR	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "h", 80);
	  BEGIN(NEXT);
	}

H	{
	  unsafe = 1;
	  strncpy(orig, yytext, 80);
	  strncpy(subs, (ctrl & 2) ? "h" : "H", 80);
	  BEGIN(NEXT);
	}

hz|HZ	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "Hz", 80);
	  BEGIN(NEXT);
	}

KHZ	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "kHz", 80);
	  BEGIN(NEXT);
	}

JY	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "Jy", 80);
	  BEGIN(NEXT);
	}

[kK]elvins?|KELVINS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "K", 80);
	  BEGIN(NEXT);
	}

KM	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "km", 80);
	  BEGIN(NEXT);
	}

metres?|meters?|M|METRES?|METERS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "m", 80);
	  BEGIN(NEXT);
	}

MIN	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "min", 80);
	  BEGIN(NEXT);
	}

MHZ	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "MHz", 80);
	  BEGIN(NEXT);
	}

ohm	{
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "Ohm", 80);
	  BEGIN(NEXT);
	}

[pP]ascals?|PASCALS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "Pa", 80);
	  BEGIN(NEXT);
	}

pixels|PIXELS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "pixel", 80);
	  BEGIN(NEXT);
	}

radians?|RAD|RADIANS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "rad", 80);
	  BEGIN(NEXT);
	}

sec|seconds?|SEC|SECONDS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "s", 80);
	  BEGIN(NEXT);
	}

S	{
	  unsafe = 1;
	  strncpy(orig, yytext, 80);
	  strncpy(subs, (ctrl & 1) ? "s" : "S", 80);
	  BEGIN(NEXT);
	}

[vV]olts?|VOLTS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "V", 80);
	  BEGIN(NEXT);
	}

years?|YR|YEARS? {
	  strncpy(orig, yytext, 80);
	  strncpy(subs, "yr", 80);
	  BEGIN(NEXT);
	}

[A-Za-z]+ {
	  // Not a recognized alias.
	  if (yyleng < 80) {
	    strncpy(orig, yytext, 80);
	    strncpy(subs, orig, 80);
	  } else {
	    // Too long to be held for substitution, copy it unchanged.
	    strcat(unitstr, yytext);
	    *orig = '\0';
	    *subs = '\0';
	  }
	  BEGIN(NEXT);
	}

<NEXT>[A-Za-z]+ {
	  // Reject the alias match.
	  if (strlen(orig) + yyleng < 80) {
	    strcat(orig, yytext);
	    strncpy(subs, orig, 80);
	  } else {
	    // Too long to be held for substitution, copy it unchanged.
	    strcat(unitstr, orig);
	    strcat(unitstr, yytext);
	    *orig = '\0';
	    *subs = '\0';
	  }
	}

<NEXT>" "+[^A-Za-z] {
	  // Discard separating whitespace.
	  unput(yytext[yyleng-1]);
	}

<NEXT>" "+[A-Za-z] {
	  // Compress separating whitespace.
	  strcat(unitstr, subs);
	  strcat(unitstr, " ");
	  if (strcmp(orig, subs)) status = 0;
	  unput(yytext[yyleng-1]);
	  *subs = '\0';
	  BEGIN(INITIAL);
	}

<NEXT>.	{
	  // Copy anything else unchanged.
	  strcat(unitstr, subs);
	  if (strcmp(orig, subs)) status = 0;
	  unput(*yytext);
	  *subs = '\0';
	  BEGIN(INITIAL);
	}

<FLUSH>.* {
	  // Copy out remaining input.
	  strcat(unitstr, yytext);
	}

<<EOF>>	{
	  // End-of-string.
	  if (*subs) {
	    strcat(unitstr, subs);
	    if (strcmp(orig, subs)) status = 0;
	  }
	
	  if (unsafe) {
	    return wcserr_set(WCSERR_SET(UNITSERR_UNSAFE_TRANS),
	      "Unsafe unit translation in '%s'", unitstr);
	  }
	  return status;
	}

%%

/*----------------------------------------------------------------------------
* External interface to the scanner.
*---------------------------------------------------------------------------*/

int wcsutrne(
  int ctrl,
  char unitstr[],
  struct wcserr **err)

{
  static const char *function = "wcsutrne";

  // Function prototypes.
  int yylex_init_extra(YY_EXTRA_TYPE extra, yyscan_t *yyscanner);
  int yylex_destroy(yyscan_t yyscanner);

  if (err) *err = 0x0;

  struct wcsutrn_extra extra;
  yyscan_t yyscanner;
  if (yylex_init_extra(&extra, &yyscanner)) {
    return wcserr_set(WCSERR_SET(UNITSERR_PARSER_ERROR),
      "Memory allocation failed in the units translator");
  }

  // Return here via longjmp() invoked by yy_fatal_error().  This must precede
  // the call to the scanner, which allocates memory before its own code.
  int status;
  if (setjmp(extra.abort_jmp_env)) {
    status = wcserr_set(WCSERR_SET(UNITSERR_PARSER_ERROR),
      "Internal units translator error");
  } else {
    status = wcsutrne_scanner(ctrl, unitstr, err, yyscanner);
  }

  yylex_destroy(yyscanner);

  return status;
}
