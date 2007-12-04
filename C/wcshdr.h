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
*   $Id: wcshdr.h,v 4.2.1.7 2007/12/04 03:11:40 cal103 Exp $
*=============================================================================
*
*   WCSLIB 4.3 - C routines that implement the FITS World Coordinate System
*   (WCS) standard.  Refer to
*
*      "Representations of world coordinates in FITS",
*      Greisen, E.W., & Calabretta, M.R. 2002, A&A, 395, 1061 (Paper I)
*
*      "Representations of celestial coordinates in FITS",
*      Calabretta, M.R., & Greisen, E.W. 2002, A&A, 395, 1077 (Paper II)
*
*      "Representations of spectral coordinates in FITS",
*      Greisen, E.W., Calabretta, M.R., Valdes, F.G., & Allen, S.L.
*      2006, A&A, 446, 747 (Paper III)
*
*   Refer to the README file provided with WCSLIB for an overview of the
*   library.
*
*
*   Summary of wcshdr routines
*   --------------------------
*   Routines in this suite are aimed at extracting WCS information from a FITS
*   file.  They provide the high-level interface between the FITS file and the
*   WCS coordinate transformation routines.
*
*   Additionally, function wcshdo() is provided to write out the contents of a
*   wcsprm struct as a FITS header.
*
*   In brief, the anticipated sequence of operations is as follows:
*
*      1: Open the FITS file and read the image or binary table header, e.g.
*         using CFITSIO routine fits_hdr2str().
*
*      2: Parse the header using wcspih() or wcsbth(); they will interpret
*         -TAB header keywords using wcstab().
*
*      3: Allocate memory for, and read -TAB arrays from the binary table
*         extension, e.g. using CFITSIO routine fits_read_wcstab() - refer to
*         the prologue of getwcstab.h.  wcsset() will automatically take
*         control of this allocated memory, in particular causing it to be
*         free'd by wcsfree().
*
*      4: Translate non-standard WCS usage using wcsfix(), see wcsfix.h.
*
*      5: Initialize wcsprm struct(s) using wcsset() and calculate coordinates
*         using wcsp2s() and/or wcss2p().  Refer to the prologue of wcs.h for
*         a description of these and other high-level WCS coordinate
*         transformation routines.
*
*      6: Clean up by freeing memory with wcsvfree().
*
*   In detail:
*
*   wcspih() is a high-level FITS WCS routine that parses an image header.  It
*   returns an array of up to 27 wcsprm structs on each of which it invokes
*   wcstab().
*
*   wcsbth() is the analogue of wcspih() for use with binary tables.
*   Currently it only handles pixel lists.
*
*   wcstab() assists in filling in members of the wcsprm struct associated
*   with coordinate lookup tables (-TAB).  These are based on arrays stored in
*   a FITS binary table (BINTABLE) extension that are located by PVi_ma
*   keywords in the image header.
*
*   wcsidx() and wcsbdx() are utility routines that return the index for a
*   specified alternate coordinate descriptor in the array of wcsprm structs
*   returned by wcspih() or wcsbth().
*
*   wcsvfree() deallocates memory for an array of wcsprm structs, such as
*   returned by wcspih() or wcsbth().
*
*   wcshdo() writes out a wcsprm struct as a FITS header.
*
*
*   FITS WCS parser routine for image headers; wcspih()
*   ---------------------------------------------------
*   wcspih() is a high-level FITS WCS routine that parses an image header,
*   either that of a primary HDU or of an image extension.  All WCS keywords
*   defined in Papers I, II, and III are recognized, and also those used by
*   the AIPS convention and certain other keywords that existed in early
*   drafts of the WCS papers (see note 5 below).
*
*   Given a character array containing a FITS image header, wcspih()
*   identifies and reads all WCS keywords for the primary coordinate
*   representation and up to 26 alternate representations.  It returns this
*   information as an array of wcsprm structs.
*
*   wcspih() invokes wcstab() on each of the wcsprm structs that it returns.
*
*   Given and returned:
*      header   char[]   Character array containing the (entire) FITS image
*                        header from which to idenfify and construct the
*                        coordinate representations, for example, as might be
*                        obtained conveniently via the CFITSIO routine
*                        fits_hdr2str().
*
*                        Each header "keyrecord" (formerly "card image")
*                        consists of exactly 80 7-bit ASCII printing
*                        characters in the range 0x20 to 0x7e (which excludes
*                        NUL, BS, TAB, LF, FF and CR) especially noting that
*                        the keyrecords are NOT null-terminated.
*
*                        For negative values of ctrl (see below), header[] is
*                        modified so that WCS keyrecords processed by wcspih()
*                        are removed from it.
*
*   Given:
*      nkeyrec  int      Number of keyrecords in header[].
*      relax    int      Degree of permissiveness:
*                           0: Recognize only FITS keywords defined by the
*                              published WCS standard.
*                           1: Admit all recognized informal extensions of the
*                              WCS standard.
*                        Fine-grained control of the degree of permissiveness
*                        is also possible, see note 5 below.
*      ctrl     int      Error reporting and other control options for invalid
*                        WCS and other header keyrecords:
*                           0: Do not report any rejected header keyrecords.
*                           1: Produce a one-line message stating the number
*                              of WCS keyrecords rejected (nreject).
*                           2: Report each rejected keyrecord and the reason
*                              why it was rejected.
*                           3: As above, but also report all non-WCS
*                              keyrecords that were discarded, and the number
*                              of coordinate representations (nwcs) found.
*                        The report is written to stderr.
*
*                        For ctrl < 0, WCS keyrecords processed by wcspih()
*                        are removed from header[]:
*                          -1: Remove only valid WCS keyrecords whose values
*                              were successfully extracted, nothing is
*                              reported.  Exceptions: basic keyrecords
*                              {DATE,MJD}-{OBS,AVG} and OBSGEO-{X,Y,Z} are
*                              preserved.
*                          -2: Also remove WCS keyrecords that were rejected,
*                              reporting each one and the reason that it was
*                              rejected.
*                          -3: As above, and also report the number of
*                              coordinate representations (nwcs) found.
*                        If any keyrecords are removed from header[] it will
*                        be null-terminated (NUL not being a legal FITS header
*                        character), otherwise it will contain its original
*                        complement of nkeyrec keyrecords and possibly not be
*                        null-terminated.
*
*   Returned:
*      nreject  int*     Number of WCS keywords rejected for syntax errors,
*                        illegal values, etc.  Keywords not recognized as WCS
*                        keywords are simply ignored (but see also note 5
*                        below).
*      nwcs     int*     Number of coordinate representations found.
*      wcs      struct wcsprm**
*                        Pointer to an array of wcsprm structs containing up
*                        to 27 coordinate representations.
*
*                        Memory for the array is allocated by wcspih() which
*                        also invokes wcsini() for each struct to allocate
*                        memory for internal arrays and initialize their
*                        members to default values (see also note 7 below).
*                        Note that wcsset() is not invoked on these structs.
*
*                        This allocated memory must be freed by the caller,
*                        first by invoking wcsfree() for each struct, and then
*                        by freeing the array itself.  A routine, wcsvfree(),
*                        is provided to do this (see below).
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*                           1: Null wcsprm pointer passed.
*                           2: Memory allocation failed.
*
*
*   FITS WCS parser routine for binary table headers; wcsbth()
*   ----------------------------------------------------------
*   wcsbth() is a high-level FITS WCS routine that parses a binary table
*   header; currently only pixel list keywords are handled.  All WCS keywords
*   defined in Papers I, II, and III are recognized, and also those used by
*   the AIPS convention and certain other keywords that existed in early
*   drafts of the WCS papers (see note 5 below).
*
*   The interface to wcsbth() is identical to that of wcspih() except that it
*   expects the 'header' argument to contain a FITS binary table header rather
*   than an image header.  Also, the colax[] member of the wcsprm structs that
*   it returns will be set to contain the column numbers associated with each
*   pixel coordinate element.
*
*   Note 2 below explains how wcsbth() aggregates table columns into one or
*   more images.
*
*
*   Tabular construction routine; wcstab()
*   --------------------------------------
*   wcstab() assists in filling in the information in the wcsprm struct
*   relating to coordinate lookup tables.
*
*   Tabular coordinates (-TAB) present certain difficulties in that the main
*   components of the lookup table - the multidimensional coordinate array
*   plus an index vector for each dimension - are stored in a FITS binary
*   table (BINTABLE) extension.  Information required to locate these arrays
*   is stored in PVi_ma and PSi_ma keywords in the image header.
*
*   wcstab() parses the PVi_ma and PSi_ma keywords associated with each -TAB
*   axis and allocates memory in the wcsprm struct for the required number of
*   tabprm structs.  It sets as much of the tabprm struct as can be gleaned
*   from the image header, and also sets up an array of wtbarr structs
*   (described in the prologue of wcs.h) to assist in extracting the required
*   arrays from the BINTABLE extension(s).
*
*   It is then up to the user to allocate memory for, and copy arrays from the
*   BINTABLE extension(s) into the tabprm structs.  A CFITSIO routine,
*   fits_read_wcstab(), has been provided for this purpose, see getwcstab.h.
*   wcsset() will automatically take control of this allocated memory, in
*   particular causing it to be free'd by wcsfree(); the user must not attempt
*   to free it after wcsset() has been called.
*
*   Note that wcspih() and wcsbth() automatically invoke wcstab() on each of
*   the wcsprm structs that they return.
*
*   Given and returned:
*      wcs      struct wcsprm*
*                        Coordinate transformation parameters (see below).
*
*                        wcstab() sets ntab, tab, nwtb and wtb, allocating
*                        memory for the tab and wtb arrays.  This allocated
*                        memory will be free'd automatically by wcsfree().
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*                           1: Null wcsprm pointer passed.
*
*
*   Index alternate coordinate representations; wcsidx()
*   ----------------------------------------------------
*   wcsidx() returns an array of 27 indices for the alternate coordinate
*   representations in the array of wcsprm structs returned by wcspih().  For
*   the array returned by wcsbth() it returns indices for the unattached
*   (colnum == 0) representations derived from image header keywords - use
*   wcsbdx() for those derived from binary table image arrays or pixel lists
*   keywords.
*
*   Given:
*      nwcs     int      Number of coordinate representations in the array.
*      wcs      const struct wcsprm**
*                        Pointer to an array of wcsprm structs returned by
*                        wcspih() or wcsbth().
*
*   Returned:
*      alts     int[27]  Index of each alternate coordinate representation in
*                        the array: alts[0] for the primary, alts[1] for 'A',
*                        etc., set to -1 if not present.
*
*                        For example, if there was no 'P' representation then
*                        alts['P'-'A'+1] would be set to -1.  Otherwise,
*                        the address of its wcsprm struct would be
*                        wcs + alts['P'-'A'+1].
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*                           1: Null wcsprm pointer passed.
*
*
*   Index alternate coordinate representions; wcsbdx()
*   --------------------------------------------------
*   wcsbdx() returns an array of 999 x 27 indices for the alternate coordinate
*   representions for binary table image arrays xor pixel lists in the array
*   of wcsprm structs returned by wcsbth().  Use wcsidx() for the unattached
*   representations derived from image header keywords.
*
*   Given:
*      nwcs     int      Number of coordinate representations in the array.
*      wcs      const struct wcsprm**
*                        Pointer to an array of wcsprm structs returned by
*                        wcsbth().
*      type     int      Set this to zero to get indices for binary table
*                        image arrays, else pixel lists.
*
*   Returned:
*      alts     int[999][27]
*                        Index of each alternate coordinate represention in
*                        the array: alts[col][0] for the primary, alts[col][1]
*                        for 'A', etc., set to -1 if not present.
*
*                        For example, if there was no 'P' represention for
*                        column 13 then alts[13]['P'-'A'+1] would be set
*                        to -1.  Otherwise, the address of its wcsprm struct
*                        would be wcs + alts[13]['P'-'A'+1].
*
*
*   Free the array of wcsprm structs; wcsvfree()
*   --------------------------------------------
*   wcsvfree() frees the memory allocated by wcspih() or wcsbth() for the
*   array of wcsprm structs, first invoking wcsfree() on each of the array
*   members.
*
*   Given and returned:
*      nwcs     int*     Number of coordinate representations found; set to 0
*                        on return.
*      wcs      struct wcsprm**
*                        Pointer to the array of wcsprm structs; set to 0 on
*                        return.
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*                           1: Null wcsprm pointer passed.
*
*
*   Write out a wcsprm struct as a FITS header; wcshdo()
*   ----------------------------------------------------
*   wcshdo() translates a wcsprm struct into a FITS header.  If the colnum
*   member of the struct is non-zero then a binary table image array header
*   will be produced.  Otherwise, if the colax[] member of the struct is set
*   non-zero then a pixel list header will be produced.  Otherwise, a primary
*   image or image extension header will be produced.
*
*   If the struct was originally constructed from a header, e.g. by wcspih,
*   the output header will almost certainly differ in a number of respects:
*
*     1) The output header only contains WCS-related keywords.  In particular,
*        it does not contain syntactically-required keywords such as SIMPLE,
*        NAXIS, BITPIX, or END.
*
*     2) Deprecated (e.g. CROTAn) or non-standard usage will be translated to
*        standard (this is partially dependent on whether wcsfix() was
*        applied).
*
*     3) Quantities will be converted to the units used internally, basically
*        SI with the addition of degrees.
*
*     4) Floating-point quantities may be given to a different decimal
*        precision.
*
*     5) Elements of the PCi_j matrix will be written if and only if they
*        differ from the unit matrix.  Thus, if the matrix is unity then no
*        elements will be written.
*
*     6) Additional keywords such as WCSAXES, CUNITia, LONPOLEa and LATPOLEa
*        may appear.
*
*     7) The original inline comments will be lost, although wcshdo() does try
*        to write meaningful comments.
*
*     8) Keyword order may be changed.
*
*   Keywords can be translated between the image array, binary table, and
*   pixel lists forms by manipulating the colnum or colax[] members of the
*   wcsprm struct.
*
*   Given:
*      relax    int      Degree of permissiveness:
*                           0: Recognize only FITS keywords defined by the
*                              published WCS standard.
*                          -1: Admit all informal extensions of the WCS
*                              standard.
*                        Fine-grained control of the degree of permissiveness
*                        is also possible, see note 5 below.
*
*   Given and returned:
*      wcs      struct wcsprm*
*                        Pointer to a wcsprm struct containing coordinate
*                        transformation parameters.  Will be initialized if
*                        necessary.
*
*   Returned:
*      nkeyrec  int*     Number of FITS header keyrecords returned in the
*                        "header" array.
*      header   char**   Pointer to an array of char holding the header.
*                        Storage for the array is allocated by wcshdo() in
*                        blocks of 2880 bytes (32 x 80-character keyrecords)
*                        and must be free'd by the user to avoid memory leaks.
*
*                        Each keyrecord is 80 characters long and is *NOT*
*                        null-terminated, so the first keyrecord starts at
*                        (*header)[0], the second at (*header)[80], etc.
*
*   Function return value:
*               int      Status return value:
*                           0: Success.
*                           1: Null wcsprm pointer passed.
*
*
*   Notes
*   -----
*    1) wcspih() determines the number of coordinate axes independently for
*       each alternate coordinate representation (denoted by the "a" value in
*       keywords like CTYPEia) from the higher of
*
*         a) NAXIS,
*         b) WCSAXESa,
*         c) The highest axis number in any parameterized WCS keyword.  The
*            keyrecord's keyvalue, as well as the keyword, must be
*            syntactically valid otherwise it will not be considered.
*
*       The number of axes, which is returned as a member of the wcsprm
*       struct, may differ for different coordinate representations of the
*       same image.
*
*    2) Parsing of pixel list headers is considerably more complicated than
*       that of image headers since a pixel list may contain multiple images.
*       Moreover, the pixel list convention does not specify how to identify
*       the columns containing pixel coordinates (as opposed to pixel values
*       or ancillary data), nor how to associate columns with image axes.
*
*       However, the WCS keywords can help at least in part.  Pixel coordinate
*       columns may be identifed simply by the presence of a WCS keyword for
*       that column.  They can also to be "tied" into a single image via WCS
*       keywords and/or keyvalues; specifically via TPn_ka or TCn_ka keywords,
*       or via TCTYna keyvalues as a celestial axis pair.  For example, the
*       presence of TP11_12 in a header identifies columns 11 and 22 as
*       containing pixel coordinates and directly ties them together.  If
*       TP12_22 was also present then the combination of the two TPn_ka
*       keywords would indirectly tie columns 11 and 22.  Therefore, these
*       three columns must form part of a single image.
*
*       Where the header contains a single celestial axis pair, e.g. with
*       TCTYna keyvalues 'RA---SIN' and 'DEC--SIN', then the tie is obvious.
*       If there are multiple celestial axis pairs and they are
*       distinguishable, e.g. with TCTYna keyvalues 'RA---SIN' and 'DEC--SIN'
*       on the one hand and 'GLON-ZEA' and 'GLAT-ZEA' on the other, then the
*       ties are also obvious.  However, if they are indistinguishable, e.g.
*       two pairs of 'RA---ZPN'/'DEC--ZPN' then it may not be so obvious how
*       to pair them.  wcsbth() associates the longitude and latitude columns
*
*         1: firstly by any TPn_ka or TCn_ka keywords that may connect them,
*
*         2: if that fails, then by proximity, i.e. by having consecutive
*            column numbers.
*
*       If an association cannot be deduced as above, then all of the columns
*       are considered to be part of one image, but wcsbth() returns a warning
*       status because wcsset() cannot handle multiple celestial pairs and
*       would return an error status for the resulting wcsprm struct.  The
*       celestial axis pairs would have to be separated (based on a priori
*       knowledge) using wcssub().
*
*       In similar vein, two columns may be "anti-tied" if they have an
*       auxiliary WCS keyword of the same form with the same alternate "a"
*       but with differing keyvalue, i.e.
*
*            DAVGn  EQUIna LATPna LONPna MJDAn  MJDOBn OBSGXn OBSGYn
*            OBSGZn RADEna RFRQna RWAVna SOBSna SPECna SSRCna TWCSna
*            VANGna VSYSna ZSOUna
*
*       These columns cannot form part of a single image because the WCS
*       standard (and the WCSLIB implementation) does not provide for more
*       than one of these keywords per image.  Likewise, the standard does
*       not provide for multiple celestial axis pairs or spectral axes in a
*       single image.  If multiples occur in one pixel list header then the
*       related columns are also anti-tied.
*
*       wcsbth() returns an error status if it finds two columns that are both
*       tied and anti-tied.
*
*       Finally there may be columns that are neither tied nor anti-tied.
*       In order to avoid de facto inheritance of auxiliary keyvalues by
*       association in the wcsprm struct, those columns with an auxiliary WCS
*       keyword are considered to form a one-dimensional image.  The remainder
*       are all collected into a single image.
*
*       These rules are best illustrated by example.  Consider a header
*       containing the following keywords (among others):
*
*         TP1_2, RFRQ1, TWCS1,
*         RFRQ7,
*         TWCS16, TP15_16, CTYP16='RA---SIN', CTYP17='DEC--SIN'
*         CTYP21='RA---SIN', CTYP22='DEC--SIN'
*
*       Separate images are defined by columns [1,2], [7], [15,16,17] and
*       [21,22].  Columns 1 and 2 are tied via TP1_2.  If RFRQ1 and RFRQ7 have
*       differing keyvalues then columns 1 and 7 are anti-tied; it would be an
*       error for TP2_7 also to be present in this header.  Columns 16 and 17
*       are tied via the CTYP16 and CTYP17 keyvalues and in turn column 15 is
*       tied them via TP15_16.  It would also be an error for column 1 to be
*       tied to either column 15, 16, or 17 unless TWCS1 and TWCS16 had the
*       same keyvalue.  The celestial axes in columns 21 and 22 are considered
*       to be paired by proximity and form a separate image because the others
*       all have an auxiliary keyword.
*
*    3) wcspih() and wcsbth() enforce correct FITS "keyword = value" syntax
*       with regard to "= " occurring in columns 9 and 10.
*
*       However, they do recognize free-format character (NOST 100-2.0,
*       Sect. 5.2.1), integer (Sect. 5.2.3), and floating-point values
*       (Sect. 5.2.4) for all keywords.
*
*    4) Where CROTAn, CDi_ja, and PCi_ja occur together in one header wcspih()
*       and wcsbth() treat them as described in the prologue to wcs.h.
*
*    5) wcspih() and wcsbth() interpret the "relax" argument as a vector of
*       flag bits to provide fine-grained control over what non-standard WCS
*       keyrecords to accept.  The flag bits are subject to change in future and
*       should be set by using the preprocessor macros defined below for the
*       purpose.
*
*         WCSHDR_none: Don't accept any extensions, treat non-conformant
*               keyrecords as though they did not exist in the header.
*
*         WCSHDR_all: Accept all extensions recognized by the parser (the
*               other flag bits are ignored).
*
*         WCSHDR_reject: Reject non-standard keyrecords (that are not
*               otherwise accepted) and increment nreject.  This signals the
*               presence of such keyrecords, otherwise they are simply
*               discarded as though they did not exist in the header.
*
*         WCSHDR_CROTAia: Accept CROTAia (wcspih) or TCROTna (wcsbth).
*         WCSHDR_EPOCHa:  Accept EPOCHa.
*         WCSHDR_VELREFa: Accept VELREFa.
*               wcspih() always recognizes the AIPS-convention keywords,
*               CROTAn, EPOCH, and VELREF for the primary representation
*               (a = ' ') but alternates are non-standard.
*
*               wcsbth() accepts EPOCHa and VELREFa only if WCSHDR_TSCOPE is
*               also enabled.
*
*         WCSHDR_CD00i00j: Accept CD00i00j (wcspih).
*         WCSHDR_PC00i00j: Accept PC00i00j (wcspih).
*         WCSHDR_PROJPn:   Accept PROJPn (wcspih).
*               These appeared in early drafts of the WCS proposal and are
*               equivalent to CDi_ja, PCi_ja, and PVi_ma for the primary
*               representation (a = ' ').  PROJPn is equivalent to PVi_ma with
*               m = n <= 9, and is associated exclusively with the latitude
*               axis.
*
*         WCSHDR_VSOURCE: Accept VSOURCEa (wcspih) or VSOUna (wcsbth).
*               This appeared in early drafts of WCS Paper III and was
*               subsequently dropped in favour of ZSOURCEa and ZSOUna.
*
*         WCSHDR_DOBS (wcsbth only): Allow DOBSn, the column-specific analogue
*               of DATE-OBS.  By an oversight this was never formally defined
*               in the standard.
*
*         WCSHDR_LONGKEY (wcsbth only): Accept long forms of the alternate
*               pixel list WCS keywords.  Specifically
*
*                  TCTYPna   (TCTYPn, TCTYna, CTYPEia)
*                  TCUNIna   (TCUNIn, TCUNna, CUNITia)
*                  TCRVLna   (TCRVLn, TCRVna, CRVALia)
*                  TCDLTna   (TCDLTn, TCDLna, CDELTia)
*                  TCRPXna   (TCRPXn, TCRPna, CRPIXja)
*                  TPCn_ka   (TPCn_k, TPn_ka, PCi_ja)
*                  TCDn_ka   (TCDn_k, TCn_ka, CDi_ja)
*                  TPVn_ma   (TPVn_m, TVn_ma, PVi_ma)
*                  TPSn_ma   (TPSn_m, TSn_ma, PSi_ma)
*                  TWCSNna   (TWCSNn, TWCSna, WCSNAMEa)
*                  TCRDEna   (TCRDEn, TCRDna, CRDERia)
*                  TCSYEna   (TCSYEn, TCSYna, CSYERia)
*
*               where the primary and standard alternate forms together with
*               the image-header equivalent are shown in parentheses.  These
*               long forms are non-standard and in fact have never appeared
*               in any draft of the WCS papers.  However, as natural
*               extensions of the primary form they are acceptable provided
*               that the resulting keyword does not exceed the 8-character
*               limit.
*
*         WCSHDR_TSCOPE (wcsbth only): Allow the image-header form of an
*               auxiliary WCS keyword with representation-wide scope to
*               provide a default value for all images that may be overridden
*               by the column-specific form of the keyword.  For example, a
*               keyword like EQUINOXa would apply to all pixel list columns
*               with primary or alternate representation "a".  Specifically
*               these are
*
*                  DATE-AVG   DAVGn
*                  DATE-OBS   DOBSn    ... Only if WCSHDR_DOBS is set.
*                  EPOCHa       -      ... No column-specific form.
*                  EQUINOXa   EQUIna
*                  LATPOLEa   LATPna
*                  LONPOLEa   LONPna
*                  MJD-AVG    MJDAn
*                  MJD-OBS    MJDOBn
*                  OBSGEO-X   OBSGXn
*                  OBSGEO-Y   OBSGYn
*                  OBSGEO-Z   OBSGZn
*                  RADECSYS   RADEna
*                  RADESYSa   RADEna
*                  RESTFREQ   RFRQna
*                  RESTFRQa   RFRQna
*                  RESTWAVa   RWAVna
*                  SPECSYSa   SPECna
*                  SSYSOBSa   SOBSna
*                  SSYSSRCa   SSRCna
*                  VELOSYSa   VSYSna
*                  VELANGLa   VANGna
*                  VELREFa      -     ... No column-specific form.
*                  VSOURCEa   VSOUna  ... Only if WCSHDR_VSOURCE is set.
*        WCSAXESa?
*                  WCSNAMEa   TWCSna
*                  ZSOURCEa   ZSOUna
*
*               A number of these keywords, such as MJDOBn, apply to all
*               alternate representations, so MJD-OBS would provide a default
*               value for all images in the header.
*
*       For example, to accept CD00i00j and PC00i00j and reject all other
*       extensions, use
*
*         relax = WCSHDR_reject | WCSHDR_CD00i00j | WCSHDR_PC00i00j;
*
*       The parser always treats EPOCH as subordinate to EQUINOXa if both are
*       present, and VSOURCEa is always subordinate to ZSOURCEa.
*
*       Likewise, VELREF is subordinate to the formalism of WCS Paper III.  In
*       the AIPS convention VELREF has the following integer values:
*         1: LSR kinematic, originally described as "LSR" without distinction
*         2: Barycentric,   originally described as "HEL" meaning heliocentric
*         3: Topocentric,   originally described as "OBS" meaning geocentric
*                           but widely interpreted as topocentric
*       AIPS++ extensions to VELREF are also recognized:
*         4: LSR dynamic
*         5: Geocentric
*         6: Source rest frame
*         7: Galactocentric
*       A radio convention velocity is denoted by adding 256 to these,
*       otherwise an optical velocity is indicated.
*
*       Neither wcspih() nor wcsbth() currently recognize the AIPS-convention
*       keywords ALTRPIX or ALTRVAL which effectively define an alternative
*       representation for a spectral axis.
*
*    6) Neither wcspih() nor wcsbth() check for duplicated keywords, they
*       accept the last encountered.
*
*    7) wcspih() and wcsbth() use wcsnpv() and wcsnps() (refer to the prologue
*       of wcs.h) to match the size of the pv[] and ps[] arrays in the wcsprm
*       structs to the number in the header.  Consequently there are no unused
*       elements in the pv[] and ps[] arrays, indeed they will often be of
*       zero length.
*
*    8) wcshdo() interprets the "relax" argument as a vector of flag bits to
*       provide fine-grained control over what non-standard WCS keywords to
*       write.  The flag bits are subject to change in future and should be
*       set by using the preprocessor macros defined below for the purpose.
*
*         WCSHDO_none: Don't use any extensions.
*
*         WCSHDO_all: Write all recognized extensions, equivalent to setting
*               each flag bit.
*
*         WCSHDO_safe: Write all extensions that are considered to be safe and
*               recommended.
*
*         WCSHDO_DOBSn: Write DOBSn, the column-specific analogue of DATE-OBS
*               for use in binary tables and pixel lists.  WCS Paper III
*               introduced DATE-AVG and DAVGn but by an oversight DOBSn (the
*               obvious analogy) was never formally defined by the standard.
*               The alternative to using DOBSn is to write DATE-OBS which
*               applies to the whole table.  This usage is considered to be
*               safe and is recommended.
*
*         WCSHDO_TPCn_ka: WCS Paper I defined
*
*                 TPn_ka and TCn_ka for pixel lists
*
*               but WCS Paper II uses TPCn_ka in one example and subsequently
*               the errata for the WCS papers legitimized the use of
*
*                 TPCn_ka and TCDn_ka for pixel lists
*
*               provided that the keyword does not exceed eight characters.
*               This usage is considered to be safe and is recommended because
*               of the non-mnemonic terseness of the shorter forms.
*
*         WCSHDO_PVn_ma: WCS Paper I defined
*
*                 iVn_ma and iSn_ma for bintables and
*                 TVn_ma and TSn_ma for pixel lists
*
*               but WCS Paper II uses iPVn_ma and TPVn_ma in the examples and
*               subsequently the errata for the WCS papers legitimized the
*               use of
*
*                 iPVn_ma and iPSn_ma for bintables and
*                 TPVn_ma and TPSn_ma for pixel lists
*
*               provided that the keyword does not exceed eight characters.
*               This usage is considered to be safe and is recommended because
*               of the non-mnemonic terseness of the shorter forms.
*
*         WCSHDO_CRPXna: For historical reasons WCS Paper I defined
*
*                 jCRPXn, iCDLTn, iCUNIn, iCTYPn, and iCRVLn, for bintables and
*                 TCRPXn, TCDLTn, TCUNIn, TCTYPn, and TCRVLn for pixel lists
*
*               for use without an alternate version specifier.  However,
*               because of the eight-character keyword constraint, in order to
*               accommodate column numbers greater than 99 WCS Paper I also
*               defined
*
*                 jCRPna, iCDEna, iCUNna, iCTYna and iCRVna for bintables and
*                 TCRPna, TCDEna, TCUNna, TCTYna and TCRVna for pixel lists
*
*               for use with an alternate version specifier (the "a").  Like
*               the PC, CD, PV, and PS keywords there is an obvious tendency
*               to confuse these two forms for column numbers up to 99.  It
*               is very unlikely that any parser would reject keywords in the
*               first set with a non-blank alternate version specifier so this
*               usage is considered to be safe and is recommended.
*
*         WCSHDO_CNAMna: WCS Papers I and III defined
*
*                 iCNAna,  iCRDna,  and iCSYna  for bintables and
*                 TCNAna,  TCRDna,  and TCSYna  for pixel lists
*
*               By analogy with the above the long forms would be
*
*                 iCNAMna, iCRDEna, and iCSYEna for bintables and
*                 TCNAMna, TCRDEna, and TCSYEna for pixel lists
*
*               Note that these keywords provide auxiliary information only,
*               none of them are needed to compute world coordinates.  This
*               usage is potentially unsafe and is not recommended at this
*               time.
*
*         WCSHDO_WCSNna: WCS Paper I mistakenly defined the pixel list form of
*               WCSNAMEa as TWCSna instead of WCSNna; the 'T' is meant to
*               substitute for the axis number in the binary table form of the
*               keyword - note that keywords defined in WCS Papers II and III
*               that are not parameterised by axis number have identical forms
*               for binary tables and pixel lists.  This usage is potentially
*               unsafe and is not recommended at this time.
*
*
*   Status return values
*   --------------------
*   Error messages to match the status value returned from each function are
*   encoded in the wcshdr_errmsg character array.
*
*===========================================================================*/

#ifndef WCSLIB_WCSHDR
#define WCSLIB_WCSHDR

#include "wcs.h"

#ifdef __cplusplus
extern "C" {
#endif

#define WCSHDR_none     0x000
#define WCSHDR_all      0x001
#define WCSHDR_reject   0x002
#define WCSHDR_CROTAia  0x004
#define WCSHDR_EPOCHa   0x008
#define WCSHDR_VELREFa  0x010
#define WCSHDR_CD00i00j 0x020
#define WCSHDR_PC00i00j 0x040
#define WCSHDR_PROJPn   0x080
#define WCSHDR_VSOURCEa 0x100
#define WCSHDR_DOBS     0x200
#define WCSHDR_LONGKEY  0x400
#define WCSHDR_TSCOPE   0x800

#define WCSHDO_none     0x00
#define WCSHDO_all      0xFF
#define WCSHDO_safe     0x0F
#define WCSHDO_DOBSn    0x01
#define WCSHDO_TPCn_ka  0x02
#define WCSHDO_PVn_ma   0x04
#define WCSHDO_CRPXna   0x08
#define WCSHDO_CNAMna   0x10
#define WCSHDO_WCSNna   0x20


extern const char *wcshdr_errmsg[];


int wcspih(char *, int, int, int, int *, int *, struct wcsprm **);
int wcsbth(char *, int, int, int, int *, int *, struct wcsprm **);
int wcstab(struct wcsprm *);
int wcsidx(int, struct wcsprm **, int [27]);
int wcsbdx(int, struct wcsprm **, int, int [999][27]);
int wcsvfree(int *, struct wcsprm **);
int wcshdo(int, struct wcsprm *, int *, char **);


#ifdef __cplusplus
}
#endif

#endif /* WCSLIB_WCSHDR */
