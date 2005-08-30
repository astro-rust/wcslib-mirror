#-----------------------------------------------------------------------------
#   GNU makefile for building PGSBOX 4.1.
#
#   Summary of the main targets
#   ---------------------------
#      all:       Compile pgsbox.f and cpgsbox.c to produce object modules.
#      wcslib:    Compile pgwcsl.c and insert it into libwcs.a.
#      clean:     Delete intermediate object files.
#      cleaner:   clean, and also delete the test executables.
#      cleanest:  cleaner, and also delete the WCSLIB object library.
#      test:      Compile and run the test programs.
#      show_all:  Print the values of all variables used.
#
#   Notes:
#      1) In compiling the test programs, the makefile assumes that the
#         WCSLIB 4.1 sources reside in ../C and ../FORTRAN (as in the
#         distribution kit).
#
#      2) Refer to ../C/Makefile for an explanation of the FLAVOUR variable.
#
#   Author: Mark Calabretta, Australia Telescope National Facility
#   http://www.atnf.csiro.au/~mcalabre/index.html
#   $Id: GNUmakefile,v 4.1 2005/08/30 08:24:52 cal103 Exp $
#-----------------------------------------------------------------------------
# FORTRAN compiler and options.
  FC := g77
  FFLAGS := -O

# C compiler and options.
  CC := gcc -ansi
  CFLAGS := -O

# Reset this to ":" if ranlib is not needed.
  RANLIB := ranlib

# Linker options.
  LDFLAGS := -s

# Libraries required for building the test programs.
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lX11

# Extra required libraries.
  LIBS := -lm

# Installation utilities.
  INSTALL := install

# Overrides for various combinations of
# architecture, operating system, and compiler.
#----------------------------------------------

ifeq "$(FLAVOUR)" "SUN/GNU"
  FFLAGS  += -fPIC -Wimplicit -Wuninitialized -Wno-globals -I.
  CFLAGS  += -fPIC -Wall -Wno-parentheses
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lg2c -lX11 \
               -L/opt/SUNWspro/lib -lF77 -lM77
  LIBS    := -lsunmath -lm -lg2c
endif

ifeq "$(FLAVOUR)" "SUN/GNU3"
  FC      := g77-3.1.1
  FFLAGS  += -fPIC -Wimplicit -Wuninitialized -Wno-globals -I.
  CC      := gcc-3.1.1 -ansi
  CFLAGS  += -fPIC -Wall -Wno-parentheses
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lg2c -lX11 \
               -L/opt/SUNWspro/lib -lF77 -lM77
  LIBS    := -lsunmath -lm -lg2c
endif

ifeq "$(FLAVOUR)" "SUN/GNUp"
  FFLAGS  := -pg -a -g -O -Wimplicit -Wuninitialized -Wno-globals -I.
  CFLAGS  := -pg -a -g -O -Wall -Wno-parentheses
  LDFLAGS := -pg -a -g
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lg2c -lX11 \
               -L/opt/SUNWspro/lib -lF77 -lM77
  LIBS    := -lsunmath -lm -lg2c
  override EXTRA_CLEAN := gmon.out bb.out
endif

ifeq "$(FLAVOUR)" "SUN/Pure"
  FC      := purify gcc
  FFLAGS  := -g -Wimplicit -Wno-globals -I.
  CC      := purify gcc
  CFLAGS  := -g
  WCSTRIG := NATIVE
  LDFLAGS :=
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lg2c -lX11 \
               -L/opt/SUNWspro/lib -lF77 -lM77
  LIBS    := -lsunmath -lm -lg2c
  override EXTRA_CLEAN := *_pure_p*.[ao] *.pcv .pure
endif

ifeq "$(FLAVOUR)" "SUN/Quant"
  FC      := quantify gcc
  FFLAGS  := -g -Wimplicit -Wno-globals -I.
  CC      := quantify gcc
  CFLAGS  := -g
  WCSTRIG := NATIVE
  LDFLAGS :=
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lg2c -lX11 \
               -L/opt/SUNWspro/lib -lF77 -lM77
  LIBS    := -lsunmath -lm -lg2c
  override EXTRA_CLEAN := *_pure_q*.[ao] .pure
endif

ifeq "$(FLAVOUR)" "SUN/ANSI"
  FC      := f77
  FFLAGS  += -KPIC -erroff=WDECL_LOCAL_NOTUSED
  CC      := cc
  CFLAGS  += -KPIC -I/usr/local/include
  LD      := f77
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -lg2c -lX11
  LIBS    := -lsunmath -lm
endif

ifeq "$(FLAVOUR)" "Linux"
  CFLAGS  += -fPIC -Wall -Wno-parentheses
  FFLAGS  += -fPIC -Wimplicit -Wuninitialized -Wno-globals -I.
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -L/usr/X11R6/lib -lX11 -lg2c
endif

ifeq "$(FLAVOUR)" "Linuxp"
  FFLAGS  := -pg -a -g -O -Wimplicit -Wuninitialized -Wno-globals -I.
  CFLAGS  := -pg -a -g -O -Wall -Wno-parentheses
  LDFLAGS := -pg -a -g
  PGPLOTLIB := -lcpgplot -lpgplot -lpng -lz -L/usr/X11R6/lib -lX11 -lg2c
  override EXTRA_CLEAN := gmon.out bb.out
endif

#-----------------------------------------------------------------------------
# You shouldn't need to change anything below here.

# Version.
V := 4.1

WCSLIB := ../C/libwcs-$V.a

vpath %.h   ../C
vpath %.inc ../FORTRAN

# Pattern rules
#--------------

%.o : %.c
	-@ echo ""
	   $(CC) $(CFLAGS) -c -I. -I../C $<

%.i : %.c
	-@ echo ""
	   $(CC) $(CFLAGS) -E -I. -I../C -o $@ $<

%.d : %.c
	-@ echo ""
	-@ $(CC) $(CFLAGS) -E -I. -I../C $< | \
	   sed -n -e 's|^# 1 "\([^/].*\.h\)".*|\1|p' | \
	   sort -u

%.o : %.F
	$(FC) $(FFLAGS) -I../FORTRAN -c -o $@ $<

%.o : %.f
	$(FC) $(FFLAGS) -I../FORTRAN -c -o $@ $<

# Static and static pattern rules
#--------------------------------

.PHONY : all clean cleaner cleanest install realclean test wcslib

all : show_all pgsbox.o cpgsbox.o

clean :
	- $(RM) *.o *.i a.out core $(EXTRA_CLEAN)

cleaner : clean
	- $(RM) pgtest cpgtest

realclean cleanest : cleaner
	- $(RM) $(WCSLIB)

test : wcslib show_all pgtest cpgtest
	-@ echo ""
	-@ echo "Running the PGSBOX test program, PGTEST:"
	-@ echo ""
	-@ pgtest < /dev/null
	-@ echo ""
	-@ echo "Running the cpgsbox() test program, cpgtest:"
	-@ echo ""
	-@ cpgtest < /dev/null

wcslib : $(WCSLIB)

$(WCSLIB) ::
	-@ echo ""
	   $(MAKE) -C ../FORTRAN lib

$(WCSLIB) :: $(WCSLIB)(pgwcsl.o)
	$(RANLIB) $(WCSLIB)

install :
	$(MAKE) -C ../FORTRAN install
	$(INSTALL) -m 444 CHANGES /usr/local/include/wcslib/CHANGES_PGSBOX
	$(INSTALL) -m 444 README  /usr/local/include/wcslib/README_PGSBOX
	$(INSTALL) -m 444 *.h /usr/local/include/wcslib

pgtest : pgtest.o pgsbox.o pgcrfn.o lngvel.o fscan.o $(WCSLIB)
	-@ rm -f $@
	$(FC) $(LDFLAGS) -o $@ $^ $(WCSLIB) $(PGPLOTLIB) $(LIBS)

cpgtest : cpgtest.o cpgsbox.o pgsbox.o pgcrfn.o lngvel.o fscan.o $(WCSLIB)
	-@ rm -f $@
	$(CC) $(LDFLAGS) -o $@ $^ $(WCSLIB) $(PGPLOTLIB) $(LIBS)

show_all :
	-@ echo ""
	-@ echo "FLAVOUR   := $(FLAVOUR)"
	-@ echo "FC        := $(FC)"
	-@ echo "FFLAGS    := $(FFLAGS)"
	-@ echo "CC        := $(CC)"
	-@ echo "CFLAGS    := $(CFLAGS)"
	-@ echo "RANLIB    := $(RANLIB)"
	-@ echo "LDFLAGS   := $(LD)"
	-@ echo "LDFLAGS   := $(LDFLAGS)"
	-@ echo "WCSLIB    := $(WCSLIB)"
	-@ echo "PGPLOTLIB := $(PGPLOTLIB)"
	-@ echo "LIBS      := $(LIBS)"
	-@ echo "INSTALL   := $(INSTALL)"
	-@ echo ""

# Dependencies
#-------------

cpgsbox.o : cpgsbox.h

$(WCSLIB)(pgwcsl.o) : cel.h lin.h prj.h spc.h sph.h spx.h tab.h wcs.h

pgtest.o  : wcs.inc
cpgtest.o : cel.h cpgsbox.h lin.h prj.h spc.h spx.h tab.h wcs.h wcsfix.h
