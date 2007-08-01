/*============================================================================
*
*   WCSLIB 4.3 - an implementation of the FITS WCS convention.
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
*   $Id: twcshdr.c,v 4.2.1.3 2007/08/01 08:25:47 cal103 Exp $
*=============================================================================
*
*   twcshdr illustrates the steps required to read WCS information (including
*   -TAB coordinates) from a FITS header using the CFITSIO library.  It's only
*   action is to print the wcsprm struct so constructed.  If the '-h' option
*   is specified it uses wcshdo() to construct header cards and prints them,
*   otherwise it uses wcsprt() to print the wcsprm struct.
*
*   Input comes from a user-specified FITS file.
*
*===========================================================================*/

#include <stdio.h>

#include <fitsio.h>

#include <wcslib.h>
#include <getwcstab.h>

int main(int argc, char *argv[])

{
   char *header, *hptr;
   int  dohdr = 0, i, ncards, nreject, nwcs, stat[NWCSFIX], status = 0;
   fitsfile *fptr;
   struct wcsprm *wcs;


   /* Parse options. */
   for (i = 1; i < argc && argv[i][0] == '-'; i++) {
      if (!argv[i][1]) break;

      switch (argv[i][1]) {
      case 'h':
         dohdr = 1;
         break;
      default:
         fprintf(stderr, "Usage: twcshdr [-h] <file>\n");
         return 1;
      }
   }

   if (i != (argc-1)) {
      fprintf(stderr, "Usage: twcshdr [-h] <file>\n");
      return 1;
   }

   /* Open the FITS test file and read the primary header. */
   fits_open_file(&fptr, argv[i], READONLY, &status);
   if ((status = fits_hdr2str(fptr, 1, NULL, 0, &header, &ncards, &status))) {
      fits_report_error(stderr, status);
      return 1;
   }


   /*-----------------------------------------------------------------------*/
   /* Basic steps required to interpret a FITS WCS header, including -TAB.  */
   /*-----------------------------------------------------------------------*/

   /* Parse the primary header of the FITS file. */
   if ((status = wcspih(header, ncards, WCSHDR_all, 2, &nreject, &nwcs,
                        &wcs))) {
      fprintf(stderr, "wcspih ERROR %d: %s.\n", status,wcshdr_errmsg[status]);
   }

   /* Read coordinate arrays from the binary table extension. */
   if ((status = fits_read_wcstab(fptr, wcs->nwtb, (wtbarr *)wcs->wtb,
                                  &status))) {
      fits_report_error(stderr, status);
      return 1;
   }

   /* Translate non-standard WCS keyvalues. */
   if ((status = wcsfix(7, 0, wcs, stat))) {
      for (i = 0; i < NWCSFIX; i++) {
         if (stat[i] > 0) {
            fprintf(stderr, "wcsfix ERROR %d: %s.\n", status,
                    wcsfix_errmsg[stat[i]]);
         }
      }

      return 1;
   }

   /*-----------------------------------------------------------------------*/
   /* The wcsprm struct is now ready for use.                               */
   /*-----------------------------------------------------------------------*/

   /* Finished with the FITS file. */
   fits_close_file(fptr, &status);
   free(header);

   /* Initialize the wcsprm struct, also taking control of memory allocated by
    * fits_read_wcstab(). */
   if ((status = wcsset(wcs))) {
      fprintf(stderr, "wcsset ERROR %d: %s.\n", status, wcs_errmsg[status]);
      return 1;
   }

   if (dohdr) {
      if ((status = wcshdo(WCSHDO_none, wcs+1, &ncards, &header))) {
         return 1;
      }

      hptr = header;
      printf("\n\n");
      for (i = 0; i < ncards; i++, hptr += 80) {
         printf("%.80s\n", hptr);
      }

      free(header);

   } else {
      /* Print the struct. */
      if ((status = wcsprt(wcs))) {
         return 1;
      }
   }

   /* Clean up. */
   status = wcsvfree(&nwcs, &wcs);

   return 0;
}
