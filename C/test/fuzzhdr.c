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
*=============================================================================
*
* fuzzhdr feeds an arbitrary header to wcspih(), wcsbth(), and fitshdr(), and
* takes each wcsprm struct that the parsers return through wcsfix(), wcsset(),
* wcsp2s(), wcss2p(), wcssub(), wcshdo(), wcspcx(), wcsprt(), and wcsfree().
* There is no expected result: the test fails if the sanitizers stop the
* program.
*
* The input is plain text with one keyrecord per line, such as the *.keyrec
* files.  Lines are padded with blanks, or truncated, to 80 characters.
*
* 'make fuzz' builds it with libFuzzer, which comes with clang, and runs it for
* a while, starting with the *.keyrec files.  libFuzzer writes an input that
* fails to fuzz_corpus/crash-*.  To repeat the failure, name that file on the
* command line.  Compiled with -DFUZZ_MAIN, fuzzhdr does so without libFuzzer,
* i.e. with any compiler.
*
*---------------------------------------------------------------------------*/

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include <fitshdr.h>
#include <tab.h>
#include <wcs.h>
#include <wcserr.h>
#include <wcsfix.h>
#include <wcshdr.h>
#include <wcslimits.h>
#include <wcsprintf.h>
#include <wcsutil.h>
#include <wtbarr.h>

#define MAXREC  1000
#define NCOORD     3

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size);

// Stand in for fits_read_wcstab(): provide small -TAB coordinate arrays.
static int filltab(struct wcsprm *wcs)

{
  for (int iwtb = 0; iwtb < wcs->nwtb; iwtb++) {
    struct wtbarr *wtb = wcs->wtb + iwtb;
    if (wtb->ndim < 1 || 6 < wtb->ndim) return 1;

    int nelem = 3;
    if (wtb->kind == 'c') {
      // The first axis of a coordinate array is that of its M coordinates,
      // the lengths of the others are recorded.
      nelem = wtb->ndim - 1;
      for (int m = 0; m < wtb->ndim-1; m++) {
        wtb->dimlen[m] = 3;
        nelem *= 3;
      }
    }

    if ((*wtb->arrayp = calloc(nelem, sizeof(double))) == 0x0) return 1;
    for (int i = 0; i < nelem; i++) {
      (*wtb->arrayp)[i] = (double)(i+1);
    }
  }

  return 0;
}


// Free the arrays that wcsset() has not taken over, e.g. because it failed.
static void freetab(struct wcsprm *wcs)

{
  for (int itab = 0; itab < wcs->ntab; itab++) {
    struct tabprm *tab = wcs->tab + itab;
    if (tab->m_coord == (double *)0x1) {
      free(tab->coord);
      tab->coord = 0x0;
    }

    for (int m = 0; m < tab->M; m++) {
      if (tab->m_indxs[m] == (double *)0x1) {
        free(tab->index[m]);
        tab->index[m] = 0x0;
      }
    }
  }
}


static void exercise(struct wcsprm *wcs)

{
  if (filltab(wcs)) return;

  // cylfix() needs the image size, here a small one.
  int naxes[NAXMAX], stat[NWCSFIX];
  for (int i = 0; i < NAXMAX; i++) {
    naxes[i] = 100 + 20*i;
  }
  wcsfix(7, naxes, wcs, stat);

  if (wcsset(wcs) == 0) {
    int naxis = wcs->naxis;
    size_t nelem = (size_t)(NCOORD*naxis);
    double *mem = calloc(4*nelem + 2*NCOORD, sizeof(double));
    int *istat = calloc(nelem + NCOORD, sizeof(int));

    if (mem && istat) {
      double *pixcrd = mem;
      double *imgcrd = pixcrd + nelem;
      double *world  = imgcrd + nelem;
      double *pixel  = world  + nelem;
      double *phi    = pixel  + nelem;
      double *theta  = phi    + NCOORD;

      for (int k = 0; k < NCOORD; k++) {
        for (int i = 0; i < naxis; i++) {
          // The reference pixel, and two others.
          pixcrd[k*naxis+i] = wcs->crpix[i] + k*(10.0 + i);
        }
      }

      wcsp2s(wcs, NCOORD, naxis, pixcrd, imgcrd, phi, theta, world, istat);
      wcss2p(wcs, NCOORD, naxis, world, phi, theta, imgcrd, pixel, istat);
    }

    free(mem);
    free(istat);
  }

  // Extract the celestial axes.
  int nsub = 2;
  int axes[NAXMAX+2] = {WCSSUB_LONGITUDE, WCSSUB_LATITUDE};
  // (wcssub() may return an error before it initializes the struct.)
  struct wcsprm sub;
  memset(&sub, 0, sizeof(struct wcsprm));
  sub.flag = -1;
  if (wcssub(1, wcs, &nsub, axes, &sub) == 0) wcsset(&sub);
  wcsfree(&sub);

  int nkeyrec;
  char *header = 0x0;
  wcshdo(WCSHDO_all, wcs, &nkeyrec, &header);
  wcsdealloc(header);

  // Recompute PCi_ja and CDELTia, and permute the axes.
  double rotn[2];
  wcspcx(wcs, 1, 1, rotn);

  wcsprt(wcs);
  wcsperr(wcs, "");
}


int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)

{
  // Exactly nkeyrec keyrecords, without a terminating null, so that
  // AddressSanitizer notices any attempt to read beyond them.
  int nkeyrec = 0;
  size_t start = 0;
  for (size_t i = 0; i <= size; i++) {
    if (i == size || data[i] == '\n') {
      if (start < i) nkeyrec++;
      start = i + 1;
    }
  }
  if (nkeyrec == 0 || MAXREC < nkeyrec) return 0;

  size_t nbyte = (size_t)nkeyrec*80;
  char *keep = malloc(nbyte), *header = malloc(nbyte);
  if (keep == 0x0 || header == 0x0) {
    free(keep);
    free(header);
    return 0;
  }

  memset(keep, ' ', nbyte);
  char *keyrec = keep;
  start = 0;
  for (size_t i = 0; i <= size; i++) {
    if (i == size || data[i] == '\n') {
      size_t len = i - start;
      if (len) {
        memcpy(keyrec, data + start, len < 80 ? len : 80);
        keyrec += 80;
      }
      start = i + 1;
    }
  }

  wcserr_enable(1);

  // Collect messages and listings in memory.
  wcsprintf_set(0x0);

  for (int itest = 0; itest < 3; itest++) {
    // The parsers may remove keyrecords from the header.
    memcpy(header, keep, nbyte);

    int nreject, nwcs = 0;
    struct wcsprm *wcs = 0x0;
    if (itest == 0) {
      wcspih(header, nkeyrec, WCSHDR_all, 2, &nreject, &nwcs, &wcs);
    } else if (itest == 1) {
      wcsbth(header, nkeyrec, WCSHDR_all, -2, 0, 0x0, &nreject, &nwcs, &wcs);
    } else {
      // Strict, with messages.
      wcspih(header, nkeyrec, WCSHDR_strict, 2, &nreject, &nwcs, &wcs);
    }

    for (int iwcs = 0; iwcs < nwcs; iwcs++) {
      exercise(wcs + iwcs);
      freetab(wcs + iwcs);
    }

    wcsvfree(&nwcs, &wcs);
    wcsprintf_set(0x0);
  }

  int nreject;
  struct fitskey *keys = 0x0;
  struct fitskeyid keyids[1] = {{"NAXIS", 0, {0, 0}}};
  fitshdr(keep, nkeyrec, 1, keyids, &nreject, &keys);
  wcsdealloc(keys);

  free(keep);
  free(header);

  return 0;
}


#ifdef FUZZ_MAIN
int main(int argc, char *argv[])

{
  for (int iarg = 1; iarg < argc; iarg++) {
    FILE *file = fopen(argv[iarg], "rb");
    if (file == 0x0) {
      perror(argv[iarg]);
      return 1;
    }

    static uint8_t data[82*MAXREC];
    size_t size = fread(data, 1, sizeof(data), file);
    fclose(file);

    printf("%s\n", argv[iarg]);
    LLVMFuzzerTestOneInput(data, size);
  }

  return 0;
}
#endif
