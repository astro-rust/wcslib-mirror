*=======================================================================
*
*   WCSLIB 3.0 - an implementation of the FITS WCS convention.
*   Copyright (C) 1995-2003, Mark Calabretta
*
*   This program is free software; you can redistribute it and/or modify
*   it under the terms of the GNU General Public License as published by
*   the Free Software Foundation; either version 2 of the License, or
*   (at your option) any later version.
*
*   This program is distributed in the hope that it will be useful, but
*   WITHOUT ANY WARRANTY; without even the implied warranty of
*   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
*   General Public License for more details.
*
*   You should have received a copy of the GNU General Public License
*   along with this library; if not, write to the Free Software
*   Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
*
*   Correspondence concerning WCSLIB may be directed to:
*      Internet email: mcalabre@atnf.csiro.au
*      Postal address: Dr. Mark Calabretta
*                      Australia Telescope National Facility, CSIRO
*                      PO Box 76
*                      Epping NSW 1710
*                      AUSTRALIA
*
*=======================================================================
      PROGRAM TSPX
*-----------------------------------------------------------------------
*
*   TSPEC tests the spectral transformation routines for closure.
*
*   $Id: tspx.f,v 3.0 2003/04/01 05:10:21 mcalabre Exp $
*-----------------------------------------------------------------------
      INTEGER   NSPEC
      PARAMETER (NSPEC = 9991)

      INTEGER   J, K, STAT(NSPEC), STATUS
      DOUBLE PRECISION AWAV(NSPEC), C, FREQ(NSPEC), RESTFRQ, RESTWAV,
     :          SPC1(NSPEC), SPC2(NSPEC), STEP, VELO(NSPEC), WAVE(NSPEC)

      INCLUDE 'spx.inc'

      EXTERNAL FREQAFRQ, AFRQFREQ, FREQENER, ENERFREQ,
     :         FREQWAVN, WAVNFREQ, FREQVRAD, VRADFREQ,
     :         FREQWAVE, WAVEFREQ, FREQAWAV, AWAVFREQ,
     :         FREQVELO, VELOFREQ, WAVEVOPT, VOPTWAVE,
     :         WAVEZOPT, ZOPTWAVE, WAVEAWAV, AWAVWAVE,
     :         WAVEVELO, VELOWAVE, AWAVVELO, VELOAWAV,
     :         VELOBETA, BETAVELO, LOGSPEC,  SPECLOG

      DATA C /2.99792458D8/
*-----------------------------------------------------------------------
*     Uncomment the following two lines to raise SIGFPE on floating
*     point exceptions for the Sun FORTRAN compiler.  This signal can
*     be caught within 'dbx' by issuing the command "catch FPE".
*#include <f77_floatingpoint.h>
*      call ieee_handler ('set', 'common', SIGFPE_ABORT)

      WRITE (6, 10)
 10   FORMAT (/,'Testing closure of WCSLIB spectral transformation ',
     :        'routines',/'----------------------------------------',
     :        '------------------')

      RESTFRQ = 1420.40595D6
      RESTWAV = C/RESTFRQ

*     Exercise SPECX.
      WRITE (6, 20)
 20   FORMAT (/,'Testing spectral cross-conversions (specx).',/)
      STATUS = SPECX('VELO', 4.3D5, RESTFRQ, RESTWAV, SPX)

      WRITE (6, 30) SPX(1), SPX(2), SPXI(1), SPXI(2), (SPX(J), J=4,14)
 30   FORMAT ('    restfrq: ',1PE20.12,/,'    restwav: ',1PE20.12,/,
     :        '   wavetype: ',I3,/,      '   velotype: ',I3,//,
     :        '       freq: ',1PE20.12,/,'       afrq: ',1PE20.12,/,
     :        '       ener: ',1PE20.12,/,'       wavn: ',1PE20.12,/,
     :        '       vrad: ',1PE20.12,/,'       wave: ',1PE20.12,/,
     :        '       vopt: ',1PE20.12,/,'       zopt: ',1PE20.12,/,
     :        '       awav: ',1PE20.12,/,'       velo: ',1PE20.12,/,
     :        '       beta: ',1PE20.12,/)

      WRITE (6, 40) (SPX(J), J=15,40)
 40   FORMAT ('dfreq/dafrq: ',1PE20.12,/,'dafrq/dfreq: ',1PE20.12,/,
     :        'dfreq/dener: ',1PE20.12,/,'dener/dfreq: ',1PE20.12,/,
     :        'dfreq/dwavn: ',1PE20.12,/,'dwavn/dfreq: ',1PE20.12,/,
     :        'dfreq/dvrad: ',1PE20.12,/,'dvrad/dfreq: ',1PE20.12,/,
     :        'dfreq/dwave: ',1PE20.12,/,'dwave/dfreq: ',1PE20.12,/,
     :        'dfreq/dawav: ',1PE20.12,/,'dawav/dfreq: ',1PE20.12,/,
     :        'dfreq/dvelo: ',1PE20.12,/,'dvelo/dfreq: ',1PE20.12,/,
     :        'dwave/dvopt: ',1PE20.12,/,'dvopt/dwave: ',1PE20.12,/,
     :        'dwave/dzopt: ',1PE20.12,/,'dzopt/dwave: ',1PE20.12,/,
     :        'dwave/dawav: ',1PE20.12,/,'dawav/dwave: ',1PE20.12,/,
     :        'dwave/dvelo: ',1PE20.12,/,'dvelo/dwave: ',1PE20.12,/,
     :        'dawav/dvelo: ',1PE20.12,/,'dvelo/dawav: ',1PE20.12,/,
     :        'dvelo/dbeta: ',1PE20.12,/,'dbeta/dvelo: ',1PE20.12,/)

*     Construct a linear velocity spectrum.
      STEP = (2D0*C/NSPEC) / 2D0
      K = -NSPEC
      DO 50 J = 1, NSPEC
         VELO(J) = (K+1)*STEP
         K = K + 2
 50   CONTINUE

      WRITE (6, 60) VELO(1)*1D-3, VELO(NSPEC)*1D-3,
     :             (VELO(2) - VELO(1))*1D-3
 60   FORMAT (/,'Velocity range:',F12.3,' to',F11.3,' km/s, step:',
     :        F7.3,' km/s')

*     Convert it to frequency.
      STATUS = VELOFREQ(RESTFRQ, NSPEC, 1, 1, VELO, FREQ, STAT)

*     Test closure of all two-way combinations.
      CALL CLOSURE (NSPEC, 'freq', 'afrq', 0D0,     FREQAFRQ, AFRQFREQ,
     :              FREQ, SPC1)
      CALL CLOSURE (NSPEC, 'afrq', 'freq', 0D0,     AFRQFREQ, FREQAFRQ,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'freq', 'ener', 0D0,     FREQENER, ENERFREQ,
     :              FREQ, SPC1)
      CALL CLOSURE (NSPEC, 'ener', 'freq', 0D0,     ENERFREQ, FREQENER,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'freq', 'wavn', 0D0,     FREQWAVN, WAVNFREQ,
     :              FREQ, SPC1)
      CALL CLOSURE (NSPEC, 'wavn', 'freq', 0D0,     WAVNFREQ, FREQWAVN,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'freq', 'vrad', RESTFRQ, FREQVRAD, VRADFREQ,
     :              FREQ, SPC1)
      CALL CLOSURE (NSPEC, 'vrad', 'freq', RESTFRQ, VRADFREQ, FREQVRAD,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'freq', 'wave', 0D0,     FREQWAVE, WAVEFREQ,
     :              FREQ, WAVE)
      CALL CLOSURE (NSPEC, 'wave', 'freq', 0D0,     WAVEFREQ, FREQWAVE,
     :              WAVE, SPC2)

      CALL CLOSURE (NSPEC, 'freq', 'awav', 0D0,     FREQAWAV, AWAVFREQ,
     :              FREQ, AWAV)
      CALL CLOSURE (NSPEC, 'awav', 'freq', 0D0,     AWAVFREQ, FREQAWAV,
     :              AWAV, SPC2)

      CALL CLOSURE (NSPEC, 'freq', 'velo', RESTFRQ, FREQVELO, VELOFREQ,
     :              FREQ, VELO)
      CALL CLOSURE (NSPEC, 'velo', 'freq', RESTFRQ, VELOFREQ, FREQVELO,
     :              VELO, SPC2)

      CALL CLOSURE (NSPEC, 'wave', 'vopt', RESTWAV, WAVEVOPT, VOPTWAVE,
     :              WAVE, SPC1)
      CALL CLOSURE (NSPEC, 'vopt', 'wave', RESTWAV, VOPTWAVE, WAVEVOPT,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'wave', 'zopt', RESTWAV, WAVEZOPT, ZOPTWAVE,
     :              WAVE, SPC1)
      CALL CLOSURE (NSPEC, 'zopt', 'wave', RESTWAV, ZOPTWAVE, WAVEZOPT,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'wave', 'awav', 0D0,     WAVEAWAV, AWAVWAVE,
     :              WAVE, SPC1)
      CALL CLOSURE (NSPEC, 'awav', 'wave', 0D0,     AWAVWAVE, WAVEAWAV,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'wave', 'velo', RESTWAV, WAVEVELO, VELOWAVE,
     :              WAVE, SPC1)
      CALL CLOSURE (NSPEC, 'velo', 'wave', RESTWAV, VELOWAVE, WAVEVELO,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'awav', 'velo', RESTWAV, AWAVVELO, VELOAWAV,
     :              AWAV, SPC1)
      CALL CLOSURE (NSPEC, 'velo', 'awav', RESTWAV, VELOAWAV, AWAVVELO,
     :              SPC1, SPC2)

      CALL CLOSURE (NSPEC, 'velo', 'beta', 0D0,     VELOBETA, BETAVELO,
     :              VELO, SPC1)
      CALL CLOSURE (NSPEC, 'beta', 'velo', 0D0,     BETAVELO, VELOBETA,
     :              SPC1, SPC2)


*     Construct a logarithmic spectrum and test closure.
      STEP = (40D0/NSPEC) / 2D0
      K = -NSPEC
      DO 70 J = 1, NSPEC
         SPC1(J) = K*STEP
         K = K + 2
 70   CONTINUE

      WRITE (6, 80) SPC1(1), SPC1(NSPEC), SPC1(2) - SPC1(1)
 80   FORMAT (/,'Logarithmic range:',F6.1,' to',F5.1,', step:',F4.1)

      CALL CLOSURE (NSPEC, 'log', 'spec', 0D0, LOGSPEC, SPECLOG,
     :              SPC1, SPC2)
      CALL CLOSURE (NSPEC, 'spec', 'log', 0D0, SPECLOG, LOGSPEC,
     :              SPC2, SPC1)

      END

*=======================================================================

      SUBROUTINE CLOSURE (NSPEC, FROM, TO, PARM, FWD, REV, SPEC1, SPEC2)

      LOGICAL   SKIP
      INTEGER   J, NSPEC, STAT1(NSPEC), STAT2(NSPEC), STATUS
      DOUBLE PRECISION CLOS(NSPEC), PARM, RESID, RESIDMAX, SPEC1(NSPEC),
     :          SPEC2(NSPEC), TOL
      CHARACTER FROM*(*), TO*(*)

      PARAMETER (TOL = 1D-9)

      INTEGER  FWD, REV
      EXTERNAL FWD, REV

      SAVE SKIP
      DATA SKIP/.FALSE./
*-----------------------------------------------------------------------

*     Convert the first to the second.
      STATUS = FWD(PARM, NSPEC, 1, 1, SPEC1, SPEC2, STAT1)
      IF (STATUS.NE.0) THEN
         WRITE (6, 10) FROM, TO, STATUS
 10      FORMAT (A,A,': Error',I2,'.')
      END IF

*     Convert the second back to the first.
      STATUS = REV(PARM, NSPEC, 1, 1, SPEC2, CLOS, STAT2)
      IF (STATUS.NE.0) THEN
         WRITE (6, 10) TO, FROM, STATUS
      END IF

      RESIDMAX = 0.0

*     Test closure.
      DO 50 J = 1, NSPEC
         IF (STAT1(J).NE.0) THEN
            IF (SKIP) WRITE (6, *)
            WRITE (6, 20) FROM, TO, FROM, SPEC1(J), TO, STAT1(J)
 20         FORMAT (A,A,': ',A,' = ',1PE18.12,' -> ',A,
     :              ' = ???, stat = ',I2)
            SKIP = .FALSE.
            GO TO 50
         END IF

         IF (STAT2(J).NE.0) THEN
            IF (SKIP) WRITE (6, *)
            WRITE (6, 30) FROM, TO, FROM, SPEC1(J), TO, SPEC2(J), FROM,
     :                    STAT2(J)
 30         FORMAT (A,A,': ',A,' = ',1PE18.12,' -> ',A,' = ',1PE18.12,
     :              ' -> ',A,' = ???, stat = ',I2)
            SKIP = .FALSE.
            GO TO 50
         END IF

         IF (SPEC1(J).EQ.0.0) THEN
            RESID = ABS(CLOS(J) - SPEC1(J))
         ELSE
            RESID = ABS((CLOS(J) - SPEC1(J))/SPEC1(J))
            IF (RESID.GT.RESIDMAX) RESIDMAX = RESID
         END IF

         IF (RESID.GT.TOL) THEN
            IF (SKIP) WRITE (6, *)
            WRITE (6, 40) FROM, TO, FROM, SPEC1(J), TO, SPEC2(J), FROM,
     :                    CLOS(J), RESID
 40         FORMAT (A,A,': ',A,' = ',1PE18.12,' -> ',A,' = ',1PE18.12,
     :              ' ->',/,'          ',A,' = ',1PE18.12,',  resid = ',
     :              1PE18.12)
            SKIP = .FALSE.
         END IF
 50   CONTINUE

      WRITE (6, 60) FROM, TO, RESIDMAX
 60   FORMAT (A,A,': Maximum closure residual = ',1PE18.12)
      IF (RESIDMAX.GT.TOL) THEN
         WRITE (6, *)
         SKIP = .FALSE.
      ELSE
         SKIP = .TRUE.
      END IF

      RETURN
      END
