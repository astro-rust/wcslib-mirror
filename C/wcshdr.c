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
*   http://www.atnf.csiro.au/~mcalabre/index.html
*   $Id: wcshdr.c,v 4.2.1.3 2007/07/27 07:23:45 cal103 Exp $
*===========================================================================*/

#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "wcsmath.h"
#include "wcshdr.h"
#include "wcsutil.h"
#include "tab.h"
#include "wcs.h"

extern const int WCSSET;

/* Map status return value to message. */
const char *wcshdr_errmsg[] = {
   "Success",
   "Null wcsprm pointer passed",
   "Memory allocation failed",
   "Invalid tabular parameters"};

/*--------------------------------------------------------------------------*/

int wcstab(struct wcsprm *wcs)

{
   char (*PSi_0a)[72] = 0x0, (*PSi_1a)[72] = 0x0, (*PSi_2a)[72] = 0x0;
   int  *PVi_1a = 0x0, *PVi_2a = 0x0, *PVi_3a = 0x0, *tabax, *tabidx = 0x0;
   int   getcrd, i, ip, itab, itabax, j, jtabax, m, naxis, ntabax, status;
   struct wtbarr *wtbp;
   struct tabprm *tabp;


   /* Free memory previously allocated by wcstab(). */
   if (wcs == 0x0) return 1;

   if (wcs->flag != -1 && wcs->m_flag == WCSSET) {
      if (wcs->wtb == wcs->m_wtb) wcs->wtb = 0x0;
      if (wcs->tab == wcs->m_tab) wcs->tab = 0x0;

      if (wcs->m_wtb) free(wcs->m_wtb);
      if (wcs->m_tab) {
         for (j = 0; j < wcs->ntab; j++) {
            tabfree(wcs->m_tab + j);
         }

         free(wcs->m_tab);
      }
   }

   wcs->ntab = 0;
   wcs->nwtb = 0;
   wcs->wtb  = 0x0;
   wcs->tab  = 0x0;


   /* Determine the number of -TAB axes. */
   naxis = wcs->naxis;
   if (!(tabax = calloc(naxis, sizeof(int)))) {
      return 2;
   }

   ntabax = 0;
   for (i = 0; i < naxis; i++) {
      /* Null fill. */
      wcsutil_null_fill(72, wcs->ctype[i]);

      if (!strcmp(wcs->ctype[i]+4, "-TAB")) {
         tabax[i] = ntabax++;
      } else {
         tabax[i] = -1;
      }
   }

   if (ntabax == 0) {
      /* No lookup tables. */
      status = 0;
      goto cleanup;
   }


   /* Collect information from the PSi_ma and PVi_ma cards. */
   if (!((PSi_0a = calloc(ntabax, sizeof(char[72]))) &&
         (PVi_1a = calloc(ntabax, sizeof(int)))      &&
         (PVi_2a = calloc(ntabax, sizeof(int)))      &&
         (PSi_1a = calloc(ntabax, sizeof(char[72]))) &&
         (PSi_2a = calloc(ntabax, sizeof(char[72]))) &&
         (PVi_3a = calloc(ntabax, sizeof(int)))      &&
         (tabidx = calloc(ntabax, sizeof(int))))) {
      status = 2;
      goto cleanup;
   }

   for (itabax = 0; itabax < ntabax; itabax++) {
      /* Remember that calloc() zeroes allocated memory. */
      PVi_1a[itabax] = 1;
      PVi_2a[itabax] = 1;
      PVi_3a[itabax] = 1;
   }

   for (ip = 0; ip < wcs->nps; ip++) {
      itabax = tabax[wcs->ps[ip].i - 1];
      if (itabax >= 0) {
         switch (wcs->ps[ip].m) {
         case 0:
            /* EXTNAME. */
            strcpy(PSi_0a[itabax], wcs->ps[ip].value);
            wcsutil_null_fill(72, PSi_0a[itabax]);
            break;
         case 1:
            /* TTYPEn for coordinate array. */
            strcpy(PSi_1a[itabax], wcs->ps[ip].value);
            wcsutil_null_fill(72, PSi_1a[itabax]);
            break;
         case 2:
            /* TTYPEn for index vector. */
            strcpy(PSi_2a[itabax], wcs->ps[ip].value);
            wcsutil_null_fill(72, PSi_2a[itabax]);
            break;
         }
      }
   }

   for (ip = 0; ip < wcs->npv; ip++) {
      itabax = tabax[wcs->pv[ip].i - 1];
      if (itabax >= 0) {
         switch (wcs->pv[ip].m) {
         case 1:
            /* EXTVER. */
            PVi_1a[itabax] = (int)(wcs->pv[ip].value + 0.5);
            break;
         case 2:
            /* EXTLEVEL. */
            PVi_2a[itabax] = (int)(wcs->pv[ip].value + 0.5);
            break;
         case 3:
            /* Table axis number. */
            PVi_3a[itabax] = (int)(wcs->pv[ip].value + 0.5);
            break;
         }
      }
   }


   /* Determine the number of independent tables. */
   for (itabax = 0; itabax < ntabax; itabax++) {
      /* These have no defaults. */
      if (!PSi_0a[itabax][0] || !PSi_1a[itabax][0]) {
         status = 3;
         goto cleanup;
      }

      tabidx[itabax] = -1;
      for (jtabax = 0; jtabax < i; jtabax++) {
         /* EXTNAME, EXTVER, EXTLEVEL, and TTYPEn for the coordinate array */
         /* must match for each axis of a multi-dimensional lookup table.  */
         if (strcmp(PSi_0a[itabax], PSi_0a[jtabax]) == 0 &&
             strcmp(PSi_1a[itabax], PSi_1a[jtabax]) == 0 &&
             PVi_1a[itabax] == PVi_1a[jtabax] &&
             PVi_2a[itabax] == PVi_2a[jtabax]) {
            tabidx[itabax] = tabidx[jtabax];
            break;
         }
      }

      if (jtabax == itabax) {
         tabidx[itabax] = wcs->ntab;
         wcs->ntab++;
      }
   }

   if (!(wcs->tab = calloc(wcs->ntab, sizeof(struct tabprm)))) {
      status = 2;
      goto cleanup;
   }
   wcs->m_tab = wcs->tab;

   /* Table dimensionality; find the largest axis number. */
   for (itabax = 0; itabax < ntabax; itabax++) {
      tabp = wcs->tab + tabidx[itabax];

      /* PVi_3a records the 1-relative table axis number. */
      if (PVi_3a[itabax] > tabp->M) {
         tabp->M = PVi_3a[itabax];
      }
   }

   for (itab = 0; itab < wcs->ntab; itab++) {
      if ((status = tabini(1, wcs->tab[itab].M, 0, wcs->tab + itab))) {
         goto cleanup;
      }
   }


   /* Copy parameters into the tabprm structs. */
   for (i = 0; i < naxis; i++) {
      if ((itabax = tabax[i]) < 0) {
         /* Not a -TAB axis. */
         continue;
      }

      /* PVi_3a records the 1-relative table axis number. */
      m = PVi_3a[itabax] - 1;

      tabp = wcs->tab + tabidx[itabax];
      tabp->map[m] = i;
      tabp->crval[m] = wcs->crval[i];
   }

   /* Check for completeness. */
   for (itab = 0; itab < wcs->ntab; itab++) {
      for (m = 0; m < wcs->tab[itab].M; m++) {
         if (wcs->tab[itab].map[m] < 0) {
            status = 3;
            goto cleanup;
         }
      }
   }


   /* Set up for reading the arrays; how many arrays are there? */
   for (itabax = 0; itabax < ntabax; itabax++) {
      /* Does this -TAB axis have a non-degenerate index array? */
      if (PSi_2a[itabax][0]) {
         wcs->nwtb++;
      }
   }

   /* Add one coordinate array for each table. */
   wcs->nwtb += wcs->ntab;

   /* Allocate memory for structs to be returned. */
   if (!(wcs->wtb = calloc(wcs->nwtb, sizeof(struct wtbarr)))) {
      wcs->nwtb = 0;

      status = 2;
      goto cleanup;
   }
   wcs->m_wtb = wcs->wtb;

   /* Set pointers for the index and coordinate arrays. */
   wtbp = wcs->wtb;
   for (itab = 0; itab < wcs->ntab; itab++) {
      getcrd = 1;
      for (itabax = 0; itabax < ntabax; itabax++) {
         if (tabidx[itabax] != itab) continue;

         if (getcrd) {
            /* Coordinate array. */
            wtbp->i = itabax + 1;
            wtbp->m = PVi_3a[itabax];
            wtbp->kind = 'c';

            strcpy(wtbp->extnam, PSi_0a[itabax]);
            wtbp->extver = PVi_1a[itabax];
            wtbp->extlev = PVi_2a[itabax];
            strcpy(wtbp->ttype, PSi_1a[itabax]);
            wtbp->row    = 1L;
            wtbp->ndim   = wcs->tab[itab].M + 1;
            wtbp->dimlen = wcs->tab[itab].K;
            wtbp->arrayp = &(wcs->tab[itab].coord);

            /* Signal for tabset() to take this memory. */
            wcs->tab[itab].m_coord = (double *)0x1;

            wtbp++;
            getcrd = 0;
         }

         if (PSi_2a[itabax][0]) {
            /* Index array. */
            wtbp->i = itabax + 1;
            wtbp->m = PVi_3a[itabax];
            wtbp->kind = 'i';

            m = wtbp->m - 1;
            strcpy(wtbp->extnam, PSi_0a[itabax]);
            wtbp->extver = PVi_1a[itabax];
            wtbp->extlev = PVi_2a[itabax];
            strcpy(wtbp->ttype, PSi_2a[itabax]);
            wtbp->row    = 1L;
            wtbp->ndim   = 1;
            wtbp->dimlen = wcs->tab[itab].K + m;
            wtbp->arrayp = wcs->tab[itab].index + m;

            /* Signal for tabset() to take this memory. */
            wcs->tab[itab].m_indxs[m] = (double *)0x1;

            wtbp++;
         }
      }
   }

   status = 0;

cleanup:
   if (tabax)  free(tabax);
   if (tabidx) free(tabidx);
   if (PSi_0a) free(PSi_0a);
   if (PVi_1a) free(PVi_1a);
   if (PVi_2a) free(PVi_2a);
   if (PSi_1a) free(PSi_1a);
   if (PSi_2a) free(PSi_2a);
   if (PVi_3a) free(PVi_3a);

   if (status) {
      if (wcs->tab) free(wcs->tab);
      if (wcs->wtb) free(wcs->wtb);
   }

   return status;
}

/*--------------------------------------------------------------------------*/

int wcsidx(int nwcs, struct wcsprm **wcs, int alts[27])

{
   int a, i;
   struct wcsprm *wcsp;

   for (a = 0; a < 27; a++) {
      alts[a] = -1;
   }

   if (wcs == 0x0) {
      return 1;
   }

   wcsp = *wcs;
   for (i = 0; i < nwcs; i++, wcsp++) {
      if (wcsp->alt[0] == ' ') {
         a = 0;
      } else {
         a = wcsp->alt[0] - 'A' + 1;
      }

      alts[a] = i;
   }

   return 0;
}

/*--------------------------------------------------------------------------*/

int wcsvfree(int *nwcs, struct wcsprm **wcs)

{
   int a, status = 0;
   struct wcsprm *wcsp;

   if (wcs == 0x0) {
      return 1;
   }

   wcsp = *wcs;
   for (a = 0; a < *nwcs; a++, wcsp++) {
      status |= wcsfree(wcsp);
   }

   free(*wcs);

   *nwcs = 0;
   *wcs = 0x0;

   return status;
}

/*--------------------------------------------------------------------------*/

int wcshdo(struct wcsprm *wcs, int *ncards, char **header)

{
   char alt, comment[72], keyvalue[72], keyword[8], ptype, xtype,
        xyz[] = "XYZ";
   int  i, j, k, naxis, status;
   struct wtbarr *wtbp;

   *ncards = 0;
   *header = 0x0;

   if (wcs == 0x0) {
      return 1;
   }

   if (wcs->flag != WCSSET) {
      if ((status = wcsset(wcs))) return status;
   }

   if ((naxis = wcs->naxis) == 0) {
      return 0;
   }

   alt = wcs->alt[0];

   sprintf(keyword,  "WCSAXES%c", alt);
   sprintf(keyvalue, "%20d", naxis);
   wcsutil_hdr("Number of coordinate axes", keyword, keyvalue, ncards, header,
      &status);

   for (j = 0; j < naxis; j++) {
      sprintf(keyword,  "CRPIX%d%c", j+1, alt);
      sprintf(keyvalue, "%20.12g", wcs->crpix[j]);
      wcsutil_hdr("Pixel coordinate of reference point", keyword, keyvalue,
         ncards, header, &status);
   }

   /* Linear transformation matrix. */
   k = 0;
   for (i = 0; i < naxis; i++) {
      for (j = 0; j < naxis; j++, k++) {
         if (i == j) {
           if (wcs->pc[k] == 1.0) continue;
         } else {
           if (wcs->pc[k] == 0.0) continue;
         }
         sprintf(keyword,  "PC%d_%d%c", i+1, j+1, alt);
         sprintf(keyvalue, "%20.12g", wcs->pc[k]);
         wcsutil_hdr("Coordinate transformation matrix element", keyword,
            keyvalue, ncards, header, &status);
      }
   }

   /* Coordinate increment at reference point. */
   for (i = 0; i < naxis; i++) {
      sprintf(keyword,  "CDELT%d%c", i+1, alt);
      sprintf(keyvalue, "%20.12g", wcs->cdelt[i]);
      comment[0] = '\0';
      if (wcs->cunit[i][0]) sprintf(comment, "[%s] ", wcs->cunit[i]);
      strcat(comment, "Coordinate increment at reference point");
      wcsutil_hdr(comment, keyword, keyvalue, ncards, header, &status);
   }

   /* Coordinate value at reference point. */
   for (i = 0; i < naxis; i++) {
      sprintf(keyword,  "CRVAL%d%c", i+1, alt);
      sprintf(keyvalue, "%20.12g", wcs->crval[i]);
      comment[0] = '\0';
      if (wcs->cunit[i][0]) sprintf(comment, "[%s] ", wcs->cunit[i]);
      strcat(comment, "Coordinate value at reference point");
      wcsutil_hdr(comment, keyword, keyvalue, ncards, header, &status);
   }

   /* Units of coordinate increment and reference value. */
   for (i = 0; i < naxis; i++) {
      if (wcs->cunit[i][0] == '\0') continue;
      sprintf(keyword,  "CUNIT%d%c", i+1, alt);
      sprintf(keyvalue, "'%s'", wcs->cunit[i]);
      wcsutil_hdr("Units of coordinate increment and value",
         keyword, keyvalue, ncards, header, &status);
   }

   /* Coordinate type. */
   for (i = 0; i < naxis; i++) {
      if (wcs->ctype[i][0] == '\0') continue;
      sprintf(keyword,  "CTYPE%d%c", i+1, alt);
      sprintf(keyvalue, "'%s'", wcs->ctype[i]);
      strcpy(comment, "Coordinate type code");
      if (i == wcs->lng || i == wcs->lat) {
         if (strncmp(wcs->ctype[i], "RA--", 4) == 0) {
            strcpy(comment, "Right ascension, ");
         } else if (strncmp(wcs->ctype[i], "DEC-", 4) == 0) {
            strcpy(comment, "Declination, ");
         } else if (strncmp(wcs->ctype[i]+1, "LON", 3) == 0 ||
                    strncmp(wcs->ctype[i]+1, "LAT", 3) == 0) {
            switch (wcs->ctype[i][0]) {
            case 'G':
               strcpy(comment, "galactic ");
               break;
            case 'E':
               strcpy(comment, "ecliptic ");
            case 'H':
               strcpy(comment, "helioecliptic ");
            case 'S':
               strcpy(comment, "supergalactic ");
            }

            if (i == wcs->lng) {
               strcat(comment, "longitude, ");
            } else {
               strcat(comment, "latitude, ");
            }

            wcs->ctype[i][0] = toupper(wcs->ctype[i][0]);
         }

         strcat(comment, wcs->cel.prj.name);
         strcat(comment, " projection");

      } else if (i == wcs->spec) {
         spctyp(wcs->ctype[i], 0x0, 0x0, comment, 0x0, &ptype, &xtype, 0x0);
         if (ptype == xtype) {
            strcat(comment, " (linear)");
         } else {
            switch (xtype) {
            case 'F':
               strcat(comment, " (linear in frequency)");
               break;
            case 'V':
               strcat(comment, " (linear in velocity)");
               break;
            case 'W':
               strcat(comment, " (linear in wavelength)");
               break;
            }
         }
      }
      wcsutil_hdr(comment, keyword, keyvalue, ncards, header, &status);
   }

   /* Celestial and spectral transformation parameters. */
   if (!undefined(wcs->lonpole)) {
      sprintf(keyword,  "LONPOLE%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->lonpole);
      wcsutil_hdr("[deg] Native longitude of celestial pole", keyword,
         keyvalue, ncards, header, &status);
   }

   if (!undefined(wcs->latpole)) {
      sprintf(keyword,  "LATPOLE%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->latpole);
      wcsutil_hdr("[deg] Native latitude of celestial pole", keyword,
         keyvalue, ncards, header, &status);
   }

   if (!undefined(wcs->restfrq)) {
      sprintf(keyword,  "RESTFRQ%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->restfrq);
      wcsutil_hdr("[Hz] Line rest frequency", keyword, keyvalue, ncards,
         header, &status);
   }

   if (!undefined(wcs->restwav)) {
      sprintf(keyword,  "RESTWAV%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->restwav);
      wcsutil_hdr("[m] Line rest wavelength", keyword, keyvalue, ncards,
         header, &status);
   }

   /* Parameter values. */
   for (k = 0; k < wcs->npv; k++) {
      sprintf(keyword,  "PV%d_%d%c", (wcs->pv[k]).i, (wcs->pv[k]).m, alt);
      sprintf(keyvalue, "%20.12g", (wcs->pv[k]).value);
      if ((wcs->pv[k]).i == (wcs->lng + 1)) {
         switch ((wcs->pv[k]).m) {
         case 1:
            strcpy(comment, "[deg] Native longitude of the reference point");
            break;
         case 2:
            strcpy(comment, "[deg] Native latitude  of the reference point");
            break;
         case 3:
            sprintf(comment, "[deg] alias for LONPOLE%c (has precedence)",
                    alt);
            break;
         case 4:
            sprintf(comment, "[deg] alias for LATPOLE%c (has precedence)",
                    alt);
            break;
         }
      } else if ((wcs->pv[k]).i == (wcs->lat + 1)) {
        sprintf(comment, "%s projection parameter", wcs->cel.prj.code);
      } else {
        strcpy(comment, "Coordinate transformation parameter");
      }
      wcsutil_hdr(comment, keyword, keyvalue, ncards, header, &status);
   }

   for (k = 0; k < wcs->nps; k++) {
      sprintf(keyword,  "PS%d_%d%c", (wcs->ps[k]).i, (wcs->ps[k]).m, alt);
      sprintf(keyvalue, "'%s'", (wcs->ps[k]).value);
      wcsutil_hdr("Coordinate transformation parameter", keyword, keyvalue,
         ncards, header, &status);
   }

   if (wcs->wcsname[0]) {
      sprintf(keyword,  "WCSNAME%c", alt);
      sprintf(keyvalue, "'%s'", wcs->wcsname);
      wcsutil_hdr("Coordinate system title", keyword, keyvalue, ncards,
         header, &status);
   }

   if (wcs->cname) {
      for (i = 0; i < naxis; i++) {
         if (wcs->cname[i][0] == '\0') continue;
         sprintf(keyword,  "CNAME%d%c", i+1, alt);
         sprintf(keyvalue, "'%s'", wcs->cname[i]);
         wcsutil_hdr("Axis name for labelling purposes", keyword, keyvalue,
            ncards, header, &status);
      }
   }

   if (wcs->crder) {
      for (i = 0; i < naxis; i++) {
         if (undefined(wcs->crder[i])) continue;
         sprintf(keyword,  "CRDER%d%c", i+1, alt);
         sprintf(keyvalue, "%20.12g", wcs->crder[i]);
         comment[0] = '\0';
         if (wcs->cunit[i][0]) sprintf(comment, "[%s] ", wcs->cunit[i]);
         strcat(comment, "Random error in coordinate");
         wcsutil_hdr(comment, keyword, keyvalue, ncards, header, &status);
      }
   }

   if (wcs->csyer) {
      for (i = 0; i < naxis; i++) {
         if (undefined(wcs->csyer[i])) continue;
         sprintf(keyword,  "CSYER%d%c", i+1, alt);
         sprintf(keyvalue, "%20.12g", wcs->csyer[i]);
         comment[0] = '\0';
         if (wcs->cunit[i][0]) sprintf(comment, "[%s] ", wcs->cunit[i]);
         strcat(comment, "Systematic error in coordinate");
         wcsutil_hdr(comment, keyword, keyvalue, ncards, header, &status);
      }
   }

   if (wcs->radesys[0]) {
      sprintf(keyword,  "RADESYS%c", alt);
      sprintf(keyvalue, "'%s'", wcs->radesys);
      wcsutil_hdr("Equatorial coordinate system", keyword, keyvalue, ncards,
         header, &status);
   }

   if (!undefined(wcs->equinox)) {
      sprintf(keyword,  "EQUINOX%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->equinox);
      wcsutil_hdr("[yr] Equinox of equatorial coordinates", keyword, keyvalue,
         ncards, header, &status);
   }

   if (wcs->specsys[0]) {
      sprintf(keyword,  "SPECSYS%c", alt);
      sprintf(keyvalue, "'%s'", wcs->specsys);
      wcsutil_hdr("Reference frame of spectral coordinates", keyword,
         keyvalue, ncards, header, &status);
   }

   if (wcs->ssysobs[0]) {
      sprintf(keyword,  "SSYSOBS%c", alt);
      sprintf(keyvalue, "'%s'", wcs->ssysobs);
      wcsutil_hdr("Reference frame of spectral observation", keyword,
         keyvalue, ncards, header, &status);
   }

   if (!undefined(wcs->velosys)) {
      sprintf(keyword,  "VELOSYS%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->velosys);
      wcsutil_hdr("[m/s] Velocity towards source", keyword, keyvalue, ncards,
         header, &status);
   }

   if (wcs->ssyssrc[0]) {
      sprintf(keyword,  "SSYSSRC%c", alt);
      sprintf(keyvalue, "'%s'", wcs->ssyssrc);
      wcsutil_hdr("Reference frame of source redshift", keyword, keyvalue,
         ncards, header, &status);
   }

   if (!undefined(wcs->zsource)) {
      sprintf(keyword,  "ZSOURCE%c", alt);
      sprintf(keyvalue, "%20.12g", wcs->zsource);
      wcsutil_hdr("Redshift of the source", keyword, keyvalue, ncards,
         header, &status);
   }

   for (k = 0; k < 3; k++) {
      if (undefined(wcs->obsgeo[k])) continue;
      sprintf(keyword,  "OBSGEO-%c%c", xyz[k], alt);
      sprintf(keyvalue, "%20.12g", wcs->obsgeo[k]);
      wcsutil_hdr("[m] ITRF observatory coordinates", keyword, keyvalue,
         ncards, header, &status);
   }

   if (!undefined(wcs->mjdobs)) {
      sprintf(keyword,  "MJD-OBS");
      sprintf(keyvalue, "%20.12g", wcs->mjdobs);
      wcsutil_hdr("[d] MJD(UTC) at start of observation", keyword, keyvalue,
         ncards, header, &status);
   }

   if (!undefined(wcs->mjdavg)) {
      sprintf(keyword,  "MJD-AVG");
      sprintf(keyvalue, "%20.12g", wcs->mjdavg);
      wcsutil_hdr("[d] MJD(UTC) mid-observation time", keyword, keyvalue,
         ncards, header, &status);
   }

   if (wcs->dateavg[0]) {
      sprintf(keyword,  "DATE-AVG");
      sprintf(keyvalue, "'%s'", wcs->dateavg);
      wcsutil_hdr("ISO-8601 UTC date corresponding to MJD-AVG", keyword,
         keyvalue, ncards, header, &status);
   }

   if (wcs->dateobs[0]) {
      sprintf(keyword,  "DATE-OBS");
      sprintf(keyvalue, "'%s'", wcs->dateobs);
      wcsutil_hdr("ISO-8601 UTC date corresponding to MJD-OBS", keyword,
         keyvalue, ncards, header, &status);
   }

   /* Derived values. */
   printf("      types: %p\n           ", (void *)wcs->types);
   for (i = 0; i < naxis; i++) {
      printf("%5d", wcs->types[i]);
   }
   printf("\n");

   printf("     lngtyp: \"%s\"\n", wcs->lngtyp);
   printf("     lattyp: \"%s\"\n", wcs->lattyp);
   printf("        lng: %d\n", wcs->lng);
   printf("        lat: %d\n", wcs->lat);
   printf("       spec: %d\n", wcs->spec);
   printf("   cubeface: %d\n", wcs->cubeface);

   return 0;
}
