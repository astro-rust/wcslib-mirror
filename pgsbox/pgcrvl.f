*=======================================================================
*
*   PGCRVL draws and labels a curvilinear coordinate grid.
*
*   Given:
*      AXEN     I(2)     Number of pixels on each axis of the image.
*
*      TYPE     C*1(2)   Axis types, used for axis labelling:
*                           ' ': plain numeric
*                           'L': logarithmic
*                           'A': angle in degrees expressed in
*                                decimal notation
*                           'H': angle in degrees expressed in
*                                signed hms notation, HH:MM:SS.S
*                           'R': angle in degrees expressed in
*                                positive hms notation, HH:MM:SS.S
*                           'S': angle in degrees expressed in
*                                sexagesimal notation, DD:MM:SS.S
*                           'T': time in hours expressed as HH:MM:SS.S
*
*                        For the angular types, NLFUNC is assumed to
*                        return the angle in degrees whereupon it will
*                        be formatted for display in the specified way.
*                        For example, an angle of -57.2958 degrees:
*
*                            'A': -57.2958
*                            'H':  -3:49:11
*                            'R':  20:10:49
*                            'S': -57:17:45
*
*      GCODE(2) I        Code for the type of grid to draw:
*                           0: No grid
*                           1: Tick marks
*                           2: Full coordinate grid
*
*      TIKLEN   D        Tick length for GCODE = 1, in mm.
*
*      NG1      I        Upper array index for GRID1.
*
*      GRID1    D(0:NG1) Grid values in WORLD(1) in the same units as
*                        returned by NLFUNC.
*
*                        If NG1 is zero, then
*                           a) if GRID1(0) is non-zero it defines a
*                              uniform grid spacing.
*                           b) if GRID1(0) is zero a suitable spacing
*                              will be determined.
*
*                        If NG1 is greater than zero, then GRID1(0) is
*                        ignored.
*
*      NG2      I        Upper array index for GRID2.
*
*      GRID2    D(0:NG2) Grid values in WORLD(2) in the same units as
*                        returned by NLFUNC.
*
*      DOEQ     L        If NG1 = NG2 = 0, and GRID1(0) = 0D0 and/or
*                        GRID2(0) = 0D0, then chose the same grid
*                        spacing for each world coordinate.
*
*      NLFUNC   Ext      Non-linear coordinate function, see below.
*
*      NLC      I        Number of elements in NLCPRM.
*
*      NLI      I        Number of elements in NLIPRM.
*
*      NLD      I        Number of elements in NLDPRM.
*
*   Given and/or returned:
*      NLCPRM   C*1(NLC) Character coefficients for NLFUNC.
*
*      NLIPRM   I(NLI)   Integer coefficients for NLFUNC.
*
*      NLDPRM   D(NLD)   Double precision coefficients for NLFUNC.
*
*   Returned:
*      IERR     I        Error status
*                           0: Success
*                           1: Initialization error
*
*
*   The curvilinear coordinate grid is defined by external function
*   NLFUNC whose interface is defined as follows:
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
*      NLC      I        Number of elements in NLCPRM.
*
*      NLI      I        Number of elements in NLIPRM.
*
*      NLD      I        Number of elements in NLDPRM.
*
*   Given and/or returned:
*      NLCPRM   C(NLC)*1 Character array.
*
*      NLIPRM   I(NLI)   Integer coefficients.
*
*      NLDPRM   D(NLD)   Double precision coefficients.
*
*      WORLD    D(2)     World coordinates.  Given if OPCODE > 0,
*                        returned if OPCODE < 0.
*
*      PIXEL    D(2)     Pixel coordinates.  Given if OPCODE < 0,
*                        returned if OPCODE > 0.
*
*      CONTRL   I        Control flag for OPCODE = +2:
*                           0: Normal state
*                           1: Force PGCRVL to flush its plotting buffer
*                              and call NLFUNC again with the same world
*                              coordinates.
*                           2: Call NLFUNC again with the same world
*                              coordinates.
*
*      CONTXT   D(20)    Context elements for OPCODE = +2.
*
*   Returned:
*      IERR     I        Error status
*                              0: Success.
*                           else: Failure.
*
*   PGCRVL passes its NLCPRM, NLIPRM, and NLDPRM adjustable size array
*   arguments of length NLC, NLI, and NLD to NLFUNC without
*   modification.  Comments within NLFUNC must specify the parameters
*   it wants passed to it via these arrays.
*
*   PGCRVL first calls NLFUNC with OPCODE = 0 to cause it to initialize
*   its work arrays (if necessary).  It then uses OPCODE = -1 to
*   determine the range of world coordinate values.  It anchors the
*   start of each coordinate grid line with a call with OPCODE = +1, and
*   then tracks it with OPCODE = +2.
*
*   The CONTXT array is also passed to NLFUNC without modification to
*   allow it to preserve state information between calls for OPCODE = 2.
*   In particular, NLFUNC can use this to detect discontinuities in the
*   grid lines.
*
*   The CONTRL argument is provided so that NLFUNC can force PGCRVL to
*   call it again with or without flushing its plotting buffer.  This
*   may be needed when plotting a grid line through a discontinuity.
*   PGCRVL does not modify CONTRL.
*
*   Notes
*   -----
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*   $Id: pgcrvl.f,v 1.3 1997/02/07 05:48:22 mcalabre Exp $
*=======================================================================
      SUBROUTINE PGCRVL (AXEN, TYPE, GCODE, TIKLEN, NG1, GRID1, NG2,
     *   GRID2, DOEQ, NLFUNC, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *   IERR)
*-----------------------------------------------------------------------
      INTEGER   BUFSIZ
      PARAMETER (BUFSIZ = 2048)

      LOGICAL   DOEQ, INSIDE, PRVIN
      INTEGER   AXEN(2), CONTRL, GCODE(2), IERR, IPIX, ISTEP, IWJ, IWK,
     *          J, JPIX, K, NG(2), NG1, NG2, NLC, NLD, NLI, NLIPRM(NLI),
     *          NP, NSUB, NW(2)
      REAL      PGRND, S, WPIX(4), X1, X2, XR(BUFSIZ), XSCL, Y1, Y2,
     *          YR(BUFSIZ), YSCL
      DOUBLE PRECISION CONTXT(20), DW(2), FACT, G0(2), GSTEP(2),
     *          GRID1(0:NG1), GRID2(0:NG2), NLDPRM(NLD), PIXEL(2),
     *          STEP, TIKLEN, TMP, WMAX(2), WMIN(2), WORLD(2)
      CHARACTER NLCPRM(NLC)*1, TYPE(2)*1

      EXTERNAL NLFUNC

*     Parameter which controls the number of grid lines.
      INTEGER QUANT
      PARAMETER (QUANT = 12)

*     Number of steps per grid interval.
      INTEGER NSTEP
      PARAMETER (NSTEP = 20)
*-----------------------------------------------------------------------
*  Initialize.
      CALL NLFUNC (0, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM, WORLD,
     *   PIXEL, CONTRL, CONTXT, IERR)
*     Quick return for now.
      IF (IERR.NE.0) THEN
         IERR = 1
         RETURN
      END IF

      NG(1) = NG1
      NG(2) = NG2


*  Find world coordinate ranges.
*     Coarse search to find approximate ranges.
      WMIN(1) =  1D99
      WMAX(1) = -1D99
      WMIN(2) =  1D99
      WMAX(2) = -1D99

*     Decimate the image.
      DO 20 IPIX = 1, AXEN(1), 10
         PIXEL(1) = DBLE(IPIX)
         DO 10 JPIX = 1, AXEN(2), 10
            PIXEL(2) = DBLE(JPIX)
            CALL NLFUNC (-1, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *         WORLD, PIXEL, CONTRL, CONTXT, IERR)
            IF (IERR.NE.0) GO TO 10

            IF (WORLD(1).LT.WMIN(1)) WMIN(1) = WORLD(1)
            IF (WORLD(1).GT.WMAX(1)) WMAX(1) = WORLD(1)
            IF (WORLD(2).LT.WMIN(2)) WMIN(2) = WORLD(2)
            IF (WORLD(2).GT.WMAX(2)) WMAX(2) = WORLD(2)
 10      CONTINUE
 20   CONTINUE

*     Choose an appropriate grid spacing.
      G0(1) = GRID1(0)
      G0(2) = GRID2(0)
      DO 30 J = 1, 2
         IF (J.EQ.1) THEN
            K = 2
         ELSE
            K = 1
         END IF

         IF (NG(J).EQ.0 .AND. G0(J).NE.0D0) THEN
            GSTEP(J) = G0(J)
         ELSE IF (DOEQ .AND. NG(K).EQ.0 .AND. G0(K).NE.0D0) THEN
            GSTEP(J) = G0(K)
         ELSE
            DW(J) = WMAX(J) - WMIN(J)
            STEP = DW(J)/QUANT
            IF (INDEX('AS',TYPE(J)).NE.0 .AND. STEP.GE.1D0) THEN
*              Angle with multi-degree increment.
               IF (STEP.LT.1.5D0) THEN
                  STEP = 1D0
               ELSE IF (STEP.LT.3D0) THEN
                  STEP = 2D0
               ELSE IF (STEP.LT.7D0) THEN
                  STEP = 5D0
               ELSE IF (STEP.LT.12D0) THEN
                  STEP = 10D0
               ELSE IF (STEP.LT.20D0) THEN
                  STEP = 15D0
               ELSE IF (STEP.LT.40D0) THEN
                  STEP = 30D0
               ELSE IF (STEP.LT.70D0) THEN
                  STEP = 45D0
               ELSE IF (STEP.LT.120D0) THEN
                  STEP = 90D0
               ELSE IF (STEP.LT.270D0) THEN
                  STEP = 180D0
               ELSE IF (STEP.LT.360D0) THEN
                  STEP = 360D0
               ELSE
                  STEP = 360D0*MOD(STEP,360D0)
               END IF

            ELSE IF (INDEX('HR',TYPE(J)).NE.0 .AND. STEP.GE.15D0 .OR.
     *         TYPE(J).EQ.'T' .AND. STEP.GE.1D0) THEN
*              Angle or time in hms format with multi-hour increment.

               IF (INDEX('HR',TYPE(J)).NE.0) THEN
*                 Rescale degrees to hours.
                  FACT = 1D0/15D0
                  STEP = STEP/15D0
               ELSE
                  FACT = 1D0
               END IF

               IF (STEP.LT.1.5D0) THEN
                  STEP = 1D0
               ELSE IF (STEP.LT.2.5D0) THEN
                  STEP = 2D0
               ELSE IF (STEP.LT.3.5D0) THEN
                  STEP = 3D0
               ELSE IF (STEP.LT.4.5D0) THEN
                  STEP = 4D0
               ELSE IF (STEP.LT.5D0) THEN
                  STEP = 6D0
               ELSE IF (STEP.LT.7D0) THEN
                  STEP = 8D0
               ELSE IF (STEP.LT.10D0) THEN
                  STEP = 12D0
               ELSE IF (STEP.LT.18D0) THEN
                  STEP = 24D0
               ELSE
                  STEP = 24D0*MOD(STEP,24D0)
               END IF

               STEP = STEP/FACT

            ELSE IF (INDEX('HR',TYPE(J)).NE.0 .AND. STEP.LT.15D0 .OR.
     *               INDEX('ST',TYPE(J)).NE.0 .AND. STEP.LT.1D0) THEN
*              Angle or time in sexagesimal format with sub-degree/hour
*              increment.

               IF (INDEX('HR',TYPE(J)).NE.0) THEN
*                 Rescale degrees to hours.
                  FACT = 1D0/15D0
                  STEP = STEP/15D0
               ELSE
                  FACT = 1D0
               END IF

               FACT = FACT*60D0
               STEP = STEP*60D0
               IF (STEP.LT.1D0) THEN
*                 Sub-minute increment.
                  FACT = 3600D0
                  STEP = STEP*60D0
               END IF

               IF (STEP.LT.1D0) THEN
*                 Sub-second increment.
                  STEP = PGRND(FLOAT(STEP), NSUB)
               ELSE
                  IF (STEP.LT.1.5D0) THEN
                     STEP = 1D0
                  ELSE IF (STEP.LT.2.5D0) THEN
                     STEP = 2D0
                  ELSE IF (STEP.LT.3.5D0) THEN
                     STEP = 3D0
                  ELSE IF (STEP.LT.4.5D0) THEN
                     STEP = 4D0
                  ELSE IF (STEP.LT.5.5D0) THEN
                     STEP = 5D0
                  ELSE IF (STEP.LT.8D0) THEN
                     STEP = 6D0
                  ELSE IF (STEP.LT.11D0) THEN
                     STEP = 10D0
                  ELSE IF (STEP.LT.14D0) THEN
                     STEP = 12D0
                  ELSE IF (STEP.LT.18D0) THEN
                     STEP = 15D0
                  ELSE IF (STEP.LT.25D0) THEN
                     STEP = 20D0
                  ELSE IF (STEP.LT.45D0) THEN
                     STEP = 30D0
                  ELSE
                     STEP = 60D0
                  END IF
               END IF

               STEP = STEP/FACT

            ELSE
*              Just numbers.
               STEP = PGRND(FLOAT(STEP), NSUB)
            END IF

            GSTEP(J) = STEP
         END IF
 30   CONTINUE

*     Equal grid spacing?
      IF (DOEQ .AND. NG(1).EQ.0 .AND. NG(2).EQ.0) THEN
         IF (GRID1(0).EQ.0D0 .AND. GRID2(0).EQ.0D0) THEN
            GSTEP(1) = MIN(GSTEP(1), GSTEP(2))
            GSTEP(2) = GSTEP(1)
         ELSE IF (GRID1(0).EQ.0D0) THEN
            GSTEP(1) = GSTEP(2)
         ELSE IF (GRID2(0).EQ.0D0) THEN
            GSTEP(2) = GSTEP(1)
         END IF
      END IF

*     Fine tune the end points.
      TMP = AINT(WMIN(1)/GSTEP(1))*GSTEP(1)
      IF (TMP.GT.WMIN(1)) TMP = TMP - GSTEP(1)
      WMIN(1) = TMP - GSTEP(1)
      TMP = AINT(WMAX(1)/GSTEP(1))*GSTEP(1)
      IF (TMP.LT.WMAX(1)) TMP = TMP + GSTEP(1)
      WMAX(1) = TMP + GSTEP(1)

      TMP = AINT(WMIN(2)/GSTEP(2))*GSTEP(2)
      IF (TMP.GT.WMIN(2)) TMP = TMP - GSTEP(2)
      WMIN(2) = TMP - GSTEP(2)
      TMP = AINT(WMAX(2)/GSTEP(2))*GSTEP(2)
      IF (TMP.LT.WMAX(2)) TMP = TMP + GSTEP(2)
      WMAX(2) = TMP + GSTEP(2)

      DW(1) = WMAX(1) - WMIN(1)
      DW(2) = WMAX(2) - WMIN(2)

*     Get absolute scale for tick marks.
      CALL PGQVP (2, X1, X2, Y1, Y2)
      XSCL = (X2-X1)/AXEN(1)
      YSCL = (Y2-Y1)/AXEN(2)


*  Draw the grid.
*     Rescale PGPLOT window to pixels.
      CALL PGQWIN (WPIX(1), WPIX(2), WPIX(3), WPIX(4))
      CALL PGSWIN (0.5, AXEN(1)+0.5, 0.5, AXEN(2)+0.5)

*     Draw each set of grid lines.
      DO 70 J = 1, 2
         IF (GCODE(J).EQ.0) GO TO 70

         IF (J.EQ.1) THEN
            K = 2
         ELSE
            K = 1
         END IF

         IF (NG(J).GT.0) THEN
            NW(J) = NG(J)
         ELSE
            NW(J) = NINT(DW(J)/GSTEP(J))
         END IF

         DO 60 IWJ = 0, NW(J)
            IF (NG(J).GT.0) THEN
               IF (IWJ.EQ.0) GO TO 60
               WORLD(1) = GRID1(IWJ)
               WORLD(2) = GRID2(IWJ)
            ELSE
               WORLD(J) = WMIN(J) + IWJ*GSTEP(J)
            END IF

*           Get end-point context.
            WORLD(K) = WMIN(K)
            CALL NLFUNC (1, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *         WORLD, PIXEL, CONTRL, CONTXT, IERR)
            IF (IERR.NE.0) GO TO 60

            NP = 0
            DO 50 IWK = 0, NINT(DW(K)/GSTEP(K))*NSTEP
               WORLD(K) = WMIN(K) + IWK*(GSTEP(K)/NSTEP)

               DO 40 ISTEP = 1, 1000
                  CALL NLFUNC (2, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *               WORLD, PIXEL, CONTRL, CONTXT, IERR)
                  IF (IERR.NE.0) THEN
*                    Flush buffer.
                     IF (NP.GT.0) CALL PGLINE(NP, XR, YR)
                     GO TO 60
                  END IF

                  IF (NP.EQ.BUFSIZ) THEN
*                    Recycle buffer.
                     CALL PGLINE(NP, XR, YR)
                     XR(1) = XR(NP)
                     YR(1) = YR(NP)
                     NP = 1
                  END IF

                  INSIDE = PIXEL(1).GE.0.5 .AND. 
     *                     PIXEL(1).LE.AXEN(1)+0.5 .AND.
     *                     PIXEL(2).GE.0.5 .AND. 
     *                     PIXEL(2).LE.AXEN(2)+0.5

                  IF (NP.EQ.0) THEN
                     NP = 1
                     XR(1) = PIXEL(1)
                     YR(1) = PIXEL(2)
                  ELSE
                     IF (INSIDE) THEN
*                       This point is inside the frame...
                        IF (.NOT.PRVIN) THEN
*                          ...but the previous one was outside.
                           X1 = XR(NP)
                           Y1 = YR(NP)
                           X2 = PIXEL(1)
                           Y2 = PIXEL(2)

                           IF (X2.NE.X1) THEN
                              S = (Y2-Y1)/(X2-X1)
                              IF (XR(NP).LT.0.5) THEN
                                 XR(NP) = 0.5
                                 YR(NP) = Y1 + (0.5 - X1)*S
                              ELSE IF (XR(NP).GT.AXEN(1)+0.5) THEN
                                 XR(NP) = AXEN(1)+0.5
                                 YR(NP) = Y1 + (AXEN(1)+0.5 - X1)*S
                              END IF
                           END IF

                           IF (Y2.NE.Y1) THEN
                              S = (X2-X1)/(Y2-Y1)
                              IF (YR(NP).LT.0.5) THEN
                                 XR(NP) = X1 + (0.5 - Y1)*S
                                 YR(NP) = 0.5
                              ELSE IF (YR(NP).GT.AXEN(2)+0.5) THEN
                                 XR(NP) = X1 + (AXEN(2)+0.5 - Y1)*S
                                 YR(NP) = AXEN(2)+0.5
                              END IF
                           END IF

                           IF (GCODE(J).EQ.1) THEN
*                             Just want tick marks.
                              X1 = XR(NP)
                              Y1 = YR(NP)
                              S = SQRT((XSCL*(X2-X1))**2 +
     *                                 (YSCL*(Y2-Y1))**2)
                              NP = NP + 1
                              XR(NP) = X1 + (X2-X1)*TIKLEN/S
                              YR(NP) = Y1 + (Y2-Y1)*TIKLEN/S

                              CALL PGLINE(NP, XR, YR)
                              NP = 1
                           END IF
                        END IF

                        IF (GCODE(J).EQ.2) THEN
*                          Full grid.
                           NP = NP + 1
                        END IF
                        XR(NP) = PIXEL(1)
                        YR(NP) = PIXEL(2)
                     ELSE
*                       This point is outside the frame...
                        IF (PRVIN) THEN
*                          ...but the previous one was inside.
                           X1 = XR(NP)
                           Y1 = YR(NP)
                           X2 = PIXEL(1)
                           Y2 = PIXEL(2)

                           NP = NP + 1
                           XR(NP) = PIXEL(1)
                           YR(NP) = PIXEL(2)
                           IF (X2.NE.X1) THEN
                              S = (Y2-Y1)/(X2-X1)
                              IF (XR(NP).LT.0.5) THEN
                                 XR(NP) = 0.5
                                 YR(NP) = Y1 + (0.5 - X1)*S
                              ELSE IF (XR(NP).GT.AXEN(1)+0.5) THEN
                                 XR(NP) = AXEN(1)+0.5
                                 YR(NP) = Y1 + (AXEN(1)+0.5 - X1)*S
                              END IF
                           END IF

                           IF (Y2.NE.Y1) THEN
                              S = (X2-X1)/(Y2-Y1)
                              IF (YR(NP).LT.0.5) THEN
                                 XR(NP) = X1 + (0.5 - Y1)*S
                                 YR(NP) = 0.5
                              ELSE IF (YR(NP).GT.AXEN(2)+0.5) THEN
                                 XR(NP) = X1 + (AXEN(2)+0.5 - Y1)*S
                                 YR(NP) = AXEN(2)+0.5
                              END IF
                           END IF

                           IF (GCODE(J).EQ.1) THEN
*                             Just want tick marks.
                              X1 = XR(NP)
                              Y1 = YR(NP)
                              X2 = XR(NP-1)
                              Y2 = YR(NP-1)
                              S = SQRT((XSCL*(X2-X1))**2 +
     *                                 (YSCL*(Y2-Y1))**2)
                              XR(NP-1) = X1 + (X2-X1)*TIKLEN/S
                              YR(NP-1) = Y1 + (Y2-Y1)*TIKLEN/S
                           END IF

*                          Flush buffer.
                           CALL PGLINE(NP, XR, YR)
                           NP = 0
                        ELSE
*                          The previous point was also outside.
                           XR(NP) = PIXEL(1)
                           YR(NP) = PIXEL(2)
                        END IF
                     END IF
                  END IF

                  PRVIN = INSIDE

                  IF (CONTRL.EQ.0) THEN
                     GO TO 50
                  ELSE IF (CONTRL.EQ.1) THEN
*                    Flush buffer.
                     IF (NP.GT.1) CALL PGLINE(NP, XR, YR)
                     NP = 0
                  END IF
 40            CONTINUE
 50         CONTINUE

            IF (NP.GT.1) CALL PGLINE(NP, XR, YR)
 60      CONTINUE
 70   CONTINUE


*  Clean up.
*     Restore PGPLOT window scale.
      CALL PGSWIN (WPIX(1), WPIX(2), WPIX(3), WPIX(4))

      RETURN
      END
