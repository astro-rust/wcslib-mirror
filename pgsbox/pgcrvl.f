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
*                           0: No grid.
*                           1: Tick marks.
*                           2: Full coordinate grid.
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
*      LABCTL   I        Decimal encoded grid labelling control:
*                             -1: No grid labels.
*                              1: Label bottom of frame with the first
*                                 world coordinate.
*                              2: Label bottom of frame with the second
*                                 world coordinate.
*                              3: Label bottom of frame with both
*                                 world coordinates.
*                             10: ... left side of frame.
*                             20: ... left side of frame.
*                             30: ... left side of frame.
*                            100: ... top of frame.
*                            200: ... top of frame.
*                            300: ... top of frame.
*                           1000: ... right side of frame.
*                           2000: ... right side of frame.
*                           3000: ... right side of frame.
*
*                        LABCTL = 21 usually gets what you want.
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
*      NC       I        Total number of locations in the CROSS table.
*
*      IC       I        Current number of entries in the CROSS table.
*
*      CROSS    D(4,NC)  Table of points where the tick marks or grid
*                        lines cross the frame.
*                           1: Value.
*                           2: Axis (1 or 2).
*                           3: Frame segment
*                              1: bottom
*                              2: left
*                              3: top
*                              4: right
*                           4: X or Y-pixel coordinate.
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
*                           0: Normal state.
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
*                           0: Success.
*                           1: Invalid parameters.
*                           2: Invalid world coordinate.
*                           3: Invalid pixel coordinate.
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
*   $Id: pgcrvl.f,v 1.5 1997/02/19 06:58:56 mcalabre Exp $
*=======================================================================
      SUBROUTINE PGCRVL (AXEN, TYPE, GCODE, TIKLEN, NG1, GRID1, NG2,
     *   GRID2, DOEQ, LABCTL, NLFUNC, NLC, NLI, NLD, NLCPRM, NLIPRM,
     *   NLDPRM, NC, IC, CROSS, IERR)
*-----------------------------------------------------------------------
      INTEGER   BUFSIZ
      PARAMETER (BUFSIZ = 2048)

      LOGICAL   DOEQ, GETEND, INSIDE, PRVIN
      INTEGER   AXEN(2), CONTRL, FSEG, GCODE(2), IC, IERR, IPIX, ISTEP,
     *          IWJ, IWK, J, JPIX, K, LABCTL, N1, N2, NC, NG(2), NG1,
     *          NG2, NLC, NLD, NLI, NLIPRM(NLI), NP, NSUB, NW(2)
      REAL      PGRND, S, WPIX(4), X1, X2, XPOINT, XR(BUFSIZ), XSCL, Y1,
     *          Y2, YR(BUFSIZ), YSCL
      DOUBLE PRECISION CONTXT(20), CROSS(4,NC), D1, D2, DW(2), FACT,
     *          G0(2), GSTEP(2), GRID1(0:NG1), GRID2(0:NG2),
     *          NLDPRM(NLD), PIXEL(2), STEP, TIKLEN, TMP, WMAX(2),
     *          WMIN(2), WORLD(2)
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
      IF (IC.LT.0) IC = 0


*  Find world coordinate ranges.
*     Coarse search to find approximate ranges.
      WMIN(1) =  1D99
      WMAX(1) = -1D99
      WMIN(2) =  1D99
      WMAX(2) = -1D99

*     Decimate the image.
      N1 = AXEN(1)/10 + 1
      N2 = AXEN(2)/10 + 1
      D1 = DBLE(AXEN(1)+1)/N1
      D2 = DBLE(AXEN(2)+1)/N2

      PIXEL(1) = 0.5D0
      DO 20 IPIX = 0, N1

         PIXEL(2) = 0.5D0
         DO 10 JPIX = 0, N2
            CALL NLFUNC (-1, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *         WORLD, PIXEL, CONTRL, CONTXT, IERR)
            IF (IERR.NE.0) GO TO 10

            IF (WORLD(1).LT.WMIN(1)) WMIN(1) = WORLD(1)
            IF (WORLD(1).GT.WMAX(1)) WMAX(1) = WORLD(1)
            IF (WORLD(2).LT.WMIN(2)) WMIN(2) = WORLD(2)
            IF (WORLD(2).GT.WMAX(2)) WMAX(2) = WORLD(2)

            PIXEL(2) = PIXEL(2) + D2
 10      CONTINUE

         PIXEL(1) = PIXEL(1) + D1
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
      WMIN(1) = TMP
      TMP = AINT(WMAX(1)/GSTEP(1))*GSTEP(1)
      IF (TMP.LT.WMAX(1)) TMP = TMP + GSTEP(1)
      WMAX(1) = TMP

      TMP = AINT(WMIN(2)/GSTEP(2))*GSTEP(2)
      IF (TMP.GT.WMIN(2)) TMP = TMP - GSTEP(2)
      WMIN(2) = TMP
      TMP = AINT(WMAX(2)/GSTEP(2))*GSTEP(2)
      IF (TMP.LT.WMAX(2)) TMP = TMP + GSTEP(2)
      WMAX(2) = TMP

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

            NP = 0
            GETEND = .TRUE.
            DO 50 IWK = 0, NINT(DW(K)/GSTEP(K))*NSTEP
               WORLD(K) = WMIN(K) + IWK*(GSTEP(K)/NSTEP)

               IF (GETEND) THEN
*                 Get end-point context.
                  CALL NLFUNC (1, NLC, NLI, NLD, NLCPRM, NLIPRM, NLDPRM,
     *               WORLD, PIXEL, CONTRL, CONTXT, IERR)
                  IF (IERR.EQ.0) THEN
                     INSIDE = PIXEL(1).GE.0.5 .AND.
     *                        PIXEL(1).LE.AXEN(1)+0.5 .AND.
     *                        PIXEL(2).GE.0.5 .AND.
     *                        PIXEL(2).LE.AXEN(2)+0.5

                     IF (INSIDE) THEN
                        NP = 1
                        XR(1) = PIXEL(1)
                        YR(1) = PIXEL(2)
                     END IF

                     PRVIN  = INSIDE
                     GETEND = .FALSE.
                  END IF
                  GO TO 50
               END IF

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
                                 FSEG = 2
                                 XR(NP) = 0.5
                                 XPOINT = Y1 + (XR(NP) - X1)*S
                                 YR(NP) = XPOINT
                              ELSE IF (XR(NP).GT.AXEN(1)+0.5) THEN
                                 FSEG = 4
                                 XR(NP) = AXEN(1) + 0.5
                                 XPOINT = Y1 + (XR(NP) - X1)*S
                                 YR(NP) = XPOINT
                              END IF
                           END IF

                           IF (Y2.NE.Y1) THEN
                              S = (X2-X1)/(Y2-Y1)
                              IF (YR(NP).LT.0.5) THEN
                                 FSEG = 1
                                 YR(NP) = 0.5
                                 XPOINT = X1 + (YR(NP) - Y1)*S
                                 XR(NP) = XPOINT
                              ELSE IF (YR(NP).GT.AXEN(2)+0.5) THEN
                                 FSEG = 3
                                 YR(NP) = AXEN(2) + 0.5
                                 XPOINT = X1 + (YR(NP) - Y1)*S
                                 XR(NP) = XPOINT
                              END IF
                           END IF

*                          Record this crossing point.
                           IF (IC.LT.NC) THEN
                              IC = IC + 1
                              CROSS(1,IC) = FSEG
                              CROSS(2,IC) = XPOINT
                              CROSS(3,IC) = J
                              CROSS(4,IC) = WORLD(J)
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
                                 FSEG = 2
                                 XR(NP) = 0.5
                                 XPOINT = Y1 + (XR(NP) - X1)*S
                                 YR(NP) = XPOINT
                              ELSE IF (XR(NP).GT.AXEN(1)+0.5) THEN
                                 FSEG = 4
                                 XR(NP) = AXEN(1)+0.5
                                 XPOINT = Y1 + (XR(NP) - X1)*S
                                 YR(NP) = XPOINT
                              END IF
                           END IF

                           IF (Y2.NE.Y1) THEN
                              S = (X2-X1)/(Y2-Y1)
                              IF (YR(NP).LT.0.5) THEN
                                 FSEG = 1
                                 YR(NP) = 0.5
                                 XPOINT = X1 + (YR(NP) - Y1)*S
                                 XR(NP) = XPOINT
                              ELSE IF (YR(NP).GT.AXEN(2)+0.5) THEN
                                 FSEG = 3
                                 YR(NP) = AXEN(2)+0.5
                                 XPOINT = X1 + (YR(NP) - Y1)*S
                                 XR(NP) = XPOINT
                              END IF
                           END IF

*                          Record this crossing point.
                           IF (IC.LT.NC) THEN
                              IC = IC + 1
                              CROSS(1,IC) = FSEG
                              CROSS(2,IC) = XPOINT
                              CROSS(3,IC) = J
                              CROSS(4,IC) = WORLD(J)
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


*  Produce axis labels.
      IF (LABCTL.GE.0) CALL PGLBLR (AXEN, TYPE, LABCTL, GSTEP, NC, IC,
     *   CROSS)


*  Clean up.
*     Restore PGPLOT window scale.
      CALL PGSWIN (WPIX(1), WPIX(2), WPIX(3), WPIX(4))

      RETURN
      END





*=======================================================================
*
*   PGLBLR is a helper routine for PGCRVL, not meant to be called
*   directly; it labels a curvilinear coordinate grid.
*
*   Given:
*      AXEN     I(2)     Number of pixels on each axis of the image.
*
*      TYPE     C*1(2)   Axis types, used for axis labelling.
*
*      LABCTL   I        Decimal encoded grid labelling control:
*                             -1: No grid labels.
*                              1: Label bottom of frame with the first
*                                 world coordinate.
*                              2: Label bottom of frame with the second
*                                 world coordinate.
*                              3: Label bottom of frame with both
*                                 world coordinates.
*                             10: ... left side of frame.
*                             20: ... left side of frame.
*                             30: ... left side of frame.
*                            100: ... top of frame.
*                            200: ... top of frame.
*                            300: ... top of frame.
*                           1000: ... right side of frame.
*                           2000: ... right side of frame.
*                           3000: ... right side of frame.
*
*                        LABCTL = 21 usually gets what you want.
*
*      GSTEP    D(2)     Grid step size.
*
*   Given and/or returned:
*      NC       I        Total number of locations in the CROSS table.
*
*      IC       I        Current number of entries in the CROSS table.
*
*      CROSS    D(4,NC)  Table of points where the tick marks or grid
*                        lines cross the frame.
*                           1: Value.
*                           2: Axis (1 or 2).
*                           3: Frame segment
*                              1: bottom
*                              2: left
*                              3: top
*                              4: right
*                           4: X or Y-pixel coordinate.
*
*   Notes
*   -----
*
*   Author: Mark Calabretta, Australia Telescope National Facility
*=======================================================================
      SUBROUTINE PGLBLR (AXEN, TYPE, LABCTL, GSTEP, NC, IC, CROSS)
*-----------------------------------------------------------------------
      INTEGER   AXEN(2), IC, ITER, IWRLD, J, JC, K, LABCTL, M, NC,
     *          NI(2), NSWAP, SKIP(4)
      REAL      CH, FJUST, X, Y
      DOUBLE PRECISION CROSS(4,NC), GSTEP(2), SI(2), TMP
      CHARACTER TEXT*80, TYPE(2)*1
*-----------------------------------------------------------------------
*  Reorganize the table entries.
*     Sort crossings for each of the four frame segments.
      DO 30 ITER = 1, IC
         NSWAP = 0
         DO 20 J = 1, IC-1
            IF (CROSS(1,J).LT.CROSS(1,J+1)) GO TO 20
            IF (CROSS(1,J).EQ.CROSS(1,J+1) .AND.
     *          CROSS(2,J).LE.CROSS(2,J+1)) GO TO 20

            NSWAP = NSWAP + 1
            DO 10 M = 1, 4
               TMP = CROSS(M,J)
               CROSS(M,J) = CROSS(M,J+1)
               CROSS(M,J+1) = TMP
 10         CONTINUE
 20      CONTINUE
         IF (NSWAP.EQ.0) GO TO 40
 30   CONTINUE

*     Squeeze out duplicates.
 40   JC = IC
      DO 80 J = 2, IC
         IF (J.GT.JC) GO TO 90

         DO 50 M = 1, 4
            IF (CROSS(M,J).NE.CROSS(M,J-1)) GO TO 80
 50      CONTINUE

*        This entry is the same as the previous one.
         JC = JC - 1
         DO 70 K = J, JC
            DO 60 M = 1, 4
               CROSS(M,K) = CROSS(M,K+1)
 60         CONTINUE
 70      CONTINUE
 80   CONTINUE

 90   IC = JC


*  Determine separability indices (informational only).
      NI(1) = 0
      NI(2) = 0
      SI(1) = 0D0
      SI(2) = 0D0
      DO 100 J = 1, IC
         IF (CROSS(3,J).EQ.1D0) THEN
            NI(1) = NI(1) + 1
            IF (CROSS(1,J).EQ.1D0 .OR. CROSS(1,J).EQ.3D0)
     *         SI(1) = SI(1) + 1D0
         ELSE
            NI(2) = NI(2) + 1
            IF (CROSS(1,J).EQ.1D0 .OR. CROSS(1,J).EQ.3D0)
     *         SI(2) = SI(2) + 1D0
         END IF
 100  CONTINUE

      IF (IC.LT.NC) THEN
         IF (NI(1).GT.0) CROSS(1,IC+1) = 2D0*(SI(1)/NI(1) - 0.5D0)
         IF (NI(2).GT.0) CROSS(2,IC+1) = 2D0*(SI(2)/NI(2) - 0.5D0)
      END IF


*  Produce labels.
      SKIP(1) = MOD(LABCTL,10)
      SKIP(2) = MOD(LABCTL/10,10)
      SKIP(3) = MOD(LABCTL/100,10)
      SKIP(4) = MOD(LABCTL/1000,10)

*     Character height, in pixels.
      CALL PGQCH (CH)
      CH = CH*(AXEN(2) + 1.0)/40.0

      DO 130 J = 1, IC
         IF (CROSS(3,J).EQ.1D0) THEN
            IWRLD = 1
         ELSE
            IWRLD = 2
         END IF

         IF (CROSS(1,J).EQ.1D0) THEN
*           Bottom.
            IF (IWRLD.EQ.1) THEN
               IF (MOD(SKIP(1),2).NE.1) GO TO 130
            ELSE
               IF (MOD(SKIP(1)/2,2).NE.1) GO TO 130
            END IF

            FJUST = 0.5
            X = CROSS(2,J)
            Y = 0.5 - 1.5*CH
         ELSE IF (CROSS(1,J).EQ.2D0) THEN
*           Left.
            IF (IWRLD.EQ.1) THEN
               IF (MOD(SKIP(2),2).NE.1) GO TO 130
            ELSE
               IF (MOD(SKIP(2)/2,2).NE.1) GO TO 130
            END IF

            FJUST = 1.0
            X = 0.5 - 0.5*CH
            Y = CROSS(2,J) - CH/2.0
         ELSE IF (CROSS(1,J).EQ.3D0) THEN
*           Top.
            IF (IWRLD.EQ.1) THEN
               IF (MOD(SKIP(3),2).NE.1) GO TO 130
            ELSE
               IF (MOD(SKIP(3)/2,2).NE.1) GO TO 130
            END IF

            FJUST = 0.5
            X = CROSS(2,J)
            Y = AXEN(2) + 0.5 + 0.5*CH
         ELSE IF (CROSS(1,J).EQ.4D0) THEN
*           Right.
            IF (IWRLD.EQ.1) THEN
               IF (MOD(SKIP(4),2).NE.1) GO TO 130
            ELSE
               IF (MOD(SKIP(4)/2,2).NE.1) GO TO 130
            END IF

            FJUST = 0.0
            X = AXEN(2) + 0.5 + 0.5*CH
            Y = CROSS(2,J) - CH/2.0
         END IF

*        To be expanded (using PGNUMB)...
         TEXT = ' '
         WRITE (TEXT, '(F15.0)') CROSS(4,J)

*        Squeeze out leading blanks.
         DO 110 K = 1, 80
            IF (TEXT(K:K).NE.' ') THEN
               TEXT = TEXT(K:14)
               GO TO 120
            END IF
 110     CONTINUE

 120     CALL PGPTXT (X, Y, 0.0, FJUST, TEXT)
 130  CONTINUE

      RETURN
      END
