*=======================================================================
*
*   LNGVEL defines a longitude/velocity coordinate system for PGCRVL.
*   The second (Y) axis is assumed to be equispaced in frequency but
*   required to be labelled with the relativistic Doppler velocity.
*
*   Given:
*      OPCODE   I        Transformation code:
*                           +2: Compute a set of pixel coordinates which
*                               describe a path between this and the
*                               previous pair of world coordinates
*                               remembered from the last call with
*                               OPCODE = +1 or +2.
*                           +1: Compute pixel coordinates from world
*                               coordinates.
*                            0: Initialize.
*                           -1: Compute world coordinates from pixel
*                               coordinates.
*
*      NLC      I        Number of elements in NLCPRM (=1).
*
*      NLI      I        Number of elements in NLIPRM (=1).
*
*      NLD      I        Number of elements in NLDPRM (=7).
*
*      NLCPRM   C(NLC)*1 Character array (ignored).
*
*      NLIPRM   I(NLI)   Integer array (ignored).
*
*   Given and/or returned:
*      NLDPRM   D(NLD)   Double precision coefficients (see below).
*
*      WORLD    D(2)     World coordinates.  WORLD(1) and WORLD(2)
*                        are the longitude and velocity, in degrees
*                        and m/s.
*                        Given if OPCODE > 0, returned if OPCODE < 0.
*
*      PIXEL    D(2)     Pixel coordinates.
*                        Given if OPCODE < 0, returned if OPCODE > 0.
*
*      CONTRL   I        Control flag for OPCODE = +2 (ignored, always
*                        set to 0 on return).
*
*      CONTXT   D(20)    Context elements (ignored).
*
*   Returned:
*      IERR     I        Error status
*                           0: Success.
*                           1: Invalid coordinate transformation
*                              parameters.
*
*   Notes
*   -----
*    1) The NLDPRM array is constructed as follows:
*
*       NLDPRM
*
*         (1)   Axis 1 reference pixel coordinate
*         (2)   Axis 2 reference pixel coordinate
*         (3)   Axis 1 reference pixel value (degree)
*         (4)   Axis 2 reference pixel value (Hz)
*         (5)   Axis 1 coordinate increment (degree/pixel)
*         (6)   Axis 2 coordinate increment (Hz/pixel)
*         (7)   Rest frequency (Hz)
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   $Id: lngvel.F,v 1.1 1997/02/18 03:38:53 mcalabre Exp $
*=======================================================================
      SUBROUTINE LNGVEL (OPCODE, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *   WORLD, PIXEL, CONTRL, CONTXT, IERR)
*-----------------------------------------------------------------------
      INTEGER   CONTRL, IERR, NLC, NLD, NLI, NLIPRM(NLI), OPCODE
      DOUBLE PRECISION CONTXT(20), CVEL, FREQ, NLDPRM(NLD), PIXEL(2), S,
     *          WORLD(2)
      CHARACTER NLCPRM(NLC)*1

      PARAMETER (CVEL = 2.9979D8)
*-----------------------------------------------------------------------
      IERR = 0

      IF (OPCODE.GT.0) THEN
*        Compute pixel coordinates from world coordinates.
         PIXEL(1) =  NLDPRM(1) + (WORLD(1) - NLDPRM(3))/NLDPRM(5)

         S = (CVEL-WORLD(2))/(CVEL+WORLD(2))
         IF (S.LT.0D0) THEN
            IERR = 2
            RETURN
         END IF
         FREQ = NLDPRM(7)*SQRT(S)
         PIXEL(2) =  NLDPRM(2) + (FREQ - NLDPRM(4))/NLDPRM(6)

         CONTRL = 0

      ELSE IF (OPCODE.EQ.0) THEN
*        Initialize.
         IF (NLC.LT.1 .OR. NLI.LT.1 .OR. NLD.LT.7) IERR = 1
         IF (NLDPRM(5).EQ.0D0) IERR = 1
         IF (NLDPRM(6).EQ.0D0) IERR = 1
         IF (NLDPRM(7).EQ.0D0) IERR = 1

         CONTRL = 0

      ELSE IF (OPCODE.EQ.-1) THEN
*        Compute world coordinates from pixel coordinates.
         WORLD(1) = NLDPRM(3) + NLDPRM(5)*(PIXEL(1) - NLDPRM(1))
         FREQ     = NLDPRM(4) + NLDPRM(6)*(PIXEL(2) - NLDPRM(2))
         S = (FREQ/NLDPRM(7))**2
         WORLD(2) = CVEL*(1D0 - S)/(1D0 + S)

      ELSE
         IERR = 1
      END IF


      RETURN
      END
