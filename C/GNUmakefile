#-----------------------------------------------------------------------------
# GNU makefile for building WCSLIB.
#
# Summary of the main targets
# ---------------------------
#    all:       Build the library
#    clean:     Delete intermediate object files.
#    realclean: clean, and also delete executables and the object library.
#    test:      Compile and run the test programs.
#    test_s:    Compile and run the scalar test programs.
#    show_all:  Print the values of all variables used.
#
# Notes:
#    1) The makefile sets certain variables to default values and may then
#       change some of them depending on the value of the FLAVOUR variable.
#       The following FLAVOURs are available:
#
#          SUN/GNU    GNU  C compiler running under some version of SunOS.
#          SUN/GNUp   As above with profiling options.
#          SUN/ANSI   ANSI C compiler running under some version of SunOS.
#          SUN/Pure   SUN/GNU with "Purify" and "PureCoverage".
#          SUN/Quant  SUN/GNU with "Quantify".
#          Linux      Some version of Linux.
#          DEC/Alpha  DEC/Alpha running Digital Unix (OSF/1).
#
#       Note that K&R C is no longer supported.
#
#       The FLAVOUR may conveniently be set as an environment variable or on
#       the GNU make command line, e.g.
#
#          gmake FLAVOUR=SUN/GNU
#
#       If your requirements don't match any predefined FLAVOUR then you might
#       be able to modify an existing one, add a new one, or simply modify the
#       defaults.
#
# $Id: GNUmakefile,v 3.0 2003/04/01 04:03:42 mcalabre Exp $
#-----------------------------------------------------------------------------
# C compiler and options.
  CC := cc
  CFLAGS := -O

# Reset this to ":" if ranlib is not needed.
  RANLIB := ranlib

# Linker options.
  LDFLAGS := -s

# Extra required libraries.
  LIBS := -lm

# If you have a mathematics library with cosd(), sind(), tand(), acosd(),
# asind(), atand(), and atan2d() and you want to use it then add it to LIBS
# and clear the following variable.
  WCSTRIG := wcstrig.o

# The PGPLOTLIB option is only required for compiling test programs (tprj2,
# tprj2_s tcel, and twcs2) which use PGPLOT to plot test grids.  You can
# circumvent this by setting PGPLOTLIB to blank.  PGPLOT is a FORTRAN plotting
# library with separate C interface available from astro.caltech.edu.

# PGPLOT link list; unset this to defeat compilation of test programs which
# plot test grids.
  PGPLOTLIB = -L/usr/local/lib -lcpgplot -lpgplot -lF77 -lM77 -lX11

# Extra files to clean up.
  override EXTRA_CLEAN :=

# Overrides for various combinations of
# architecture, operating system and compiler.
#---------------------------------------------

ifeq "$(FLAVOUR)" "SUN/GNU"
  CC      := gcc
  CFLAGS  += -Wall -Wno-parentheses
  WCSTRIG :=
  LIBS    := -L/opt/SUNWspro/lib -lsunmath -lm
endif

ifeq "$(FLAVOUR)" "SUN/GNU3"
  CC      := gcc-3.1.1
  CFLAGS  += -Wall -Wno-parentheses
  WCSTRIG :=
  LIBS    := -L/opt/SUNWspro/lib -lsunmath -lm
endif

ifeq "$(FLAVOUR)" "SUN/GNUp"
  CC      := gcc
  CFLAGS  := -pg -O -Wall -Wno-parentheses
  WCSTRIG :=
  LDFLAGS := -pg
  LIBS    := -L/opt/SUNWspro/lib -lsunmath -lm
  override EXTRA_CLEAN := gmon.out
endif

ifeq "$(FLAVOUR)" "SUN/ANSI"
  CC      := cc
  CFLAGS  += -I/usr/local/include
  WCSTRIG :=
  LIBS    := -lsunmath -lm
endif

ifeq "$(FLAVOUR)" "SUN/Pure"
  CC      := purify purecov gcc
  CFLAGS  := -g
  WCSTRIG :=
  LDFLAGS :=
  LIBS    := -L/opt/SUNWspro/lib -lsunmath -lm
  override EXTRA_CLEAN := *_pure_p*.[ao] *.pcv .pure
endif

ifeq "$(FLAVOUR)" "SUN/Quant"
  CC      := quantify gcc
  CFLAGS  := -g
  WCSTRIG :=
  LDFLAGS :=
  LIBS    := -L/opt/SUNWspro/lib -lsunmath -lm
  override EXTRA_CLEAN := *_pure_q*.[ao] .pure
endif

ifeq "$(FLAVOUR)" "Linux"
  CC      := gcc
  CFLAGS  += -Wall -Wno-parentheses
  PGPLOTLIB := -lcpgplot -lpgplot -lg2c -L/usr/local/X11/lib -lX11
endif

ifeq "$(FLAVOUR)" "DEC/Alpha"
  CFLAGS  += -D"atan2d=atand2" -I/usr/local/include
  WCSTRIG :=
  PGPLOTLIB := -L/usr/local/lib -lcpgplot -lpgplot -lfor -lUfor -lX11
endif

#-----------------------------------------------------------------------------
# You shouldn't need to change anything below here.

WCSLIB  := libwcs.a
MODULES := $(WCSTRIG) \
           lin.o \
           prj.o \
           sph.o \
           cel.o \
           spx.o \
           spc.o \
           wcs.o

ifneq "$(PGPLOTLIB)" ""
  TPRJ2   := tprj2
  TPRJ2_S := tprj2_s
  TCEL    := tcel
  TWCS2   := twcs2
endif

%.o : %.c
	-@ echo ""
	$(CC) $(CFLAGS) -c $<

.PHONY : all clean cleaner cleanest lib realclean test test_s

all : show_all lib

lib : $(WCSLIB)

$(WCSLIB) : $(MODULES:%=$(WCSLIB)(%))
	$(RANLIB) $(WCSLIB)

clean :
	- $(RM) *.o *.i a.out core $(EXTRA_CLEAN)

realclean cleaner cleanest : clean
	- $(RM) tlin tlin_s tprj1 tprj1_s tprj2 tprj2_s tsph tsph_s tcel \
                tspx tspc twcs1 twcs2 twcsprt $(WCSLIB)

test : show_all tlin tprj1 $(TPRJ2) tsph $(TCEL) tspx tspc twcs1 $(TWCS2) \
       twcsprt
	-@ echo ""
	-@ echo "Running WCSLIB test programs:"
	-@ echo ""
	-@ tlin
	-@ echo ""
	-@ tprj1
        ifdef TPRJ2
	   -@ echo ""
	   -@ tprj2   < /dev/null
        endif
	-@ echo ""
	-@ tsph
        ifdef TCEL
	   -@ echo ""
	   -@ tcel
        endif
	-@ echo ""
	-@ tspx
	-@ tspc < /dev/null
	-@ echo ""
	-@ twcs1
        ifdef TWCS2
	   -@ echo ""
	   -@ twcs2 < /dev/null
        endif
	-@ echo ""
	-@ twcsprt

test_s : show_all tlin_s tprj1_s $(TPRJ2_S) tsph_s
	-@ echo ""
	-@ echo "Running WCSLIB scalar test programs:"
	-@ echo ""
	-@ tlin_s
	-@ echo ""
	-@ tprj1_s
        ifdef TPRJ2_S
	   -@ echo ""
	   -@ tprj2_s < /dev/null
        endif
	-@ echo ""
	-@ tsph_s

tlin tprj1 tsph tspx twcs1 twcsprt : % : test/%.c $(WCSLIB)
	-@ echo ""
	   $(CC) $(CFLAGS) -I. $(LDFLAGS) -o $@ $< $(WCSLIB) $(LIBS)
	   $(RM) $@.o

tprj2 tcel tspc twcs2 : % : test/%.c $(WCSLIB)
	-@ echo ""
	   $(CC) $(CFLAGS) -I. $(LDFLAGS) -o $@ $< $(WCSLIB) $(PGPLOTLIB) $(LIBS)
	   $(RM) $@.o

tlin_s tprj1_s tsph_s : % : test_s/%.c $(WCSLIB)
	-@ echo ""
	   $(CC) $(CFLAGS) -I. $(LDFLAGS) -o $@ $< $(WCSLIB) $(LIBS)
	   $(RM) $@.o

tprj2_s : % : test_s/%.c $(WCSLIB)
	-@ echo ""
	   $(CC) $(CFLAGS) -I. $(LDFLAGS) -o $@ $< $(WCSLIB) $(PGPLOTLIB) $(LIBS)
	   $(RM) $@.o

show_all :
	-@ echo ""
	-@ echo "FLAVOUR   := $(FLAVOUR)"
	-@ echo "CC        := $(CC)"
	-@ echo "CFLAGS    := $(CFLAGS)"
	-@ echo "RANLIB    := $(RANLIB)"
	-@ echo "LDFLAGS   := $(LDFLAGS)"
	-@ echo "LIBS      := $(LIBS)"
	-@ echo "WCSTRIG   := $(WCSTRIG)"
	-@ echo "PGPLOTLIB := $(PGPLOTLIB)"
	-@ echo "EXTRA_CLEAN := $(EXTRA_CLEAN)"

$(WCSLIB)(wcstrig.o) : wcsmath.h wcstrig.h
$(WCSLIB)(lin.o) : lin.h
$(WCSLIB)(prj.o) : prj.h wcsmath.h wcstrig.h
$(WCSLIB)(sph.o) : sph.h wcstrig.h
$(WCSLIB)(cel.o) : cel.h prj.h wcstrig.h
$(WCSLIB)(spx.o) : spx.h
$(WCSLIB)(spc.o) : spc.h spx.h wcstrig.h
$(WCSLIB)(wcs.o) : wcs.h lin.h cel.h prj.h spc.h spx.h wcsmath.h wcstrig.h

tlin    : lin.h
tlin_s  : lin.h
tprj1   : prj.h wcstrig.h
tprj1_s : prj.h wcstrig.h
tprj2   : prj.h
tprj2_s : prj.h
tsph    : sph.h wcstrig.h
tsph_s  : sph.h wcstrig.h
tcel    : cel.h prj.h
tspx    : spx.h
tspc    : spc.h spx.h wcstrig.h
twcs1   : wcs.h lin.h cel.h prj.h sph.h spx.h spc.h
twcs2   : wcs.h lin.h cel.h prj.h spc.h spx.h
twcsprt : wcs.h lin.h cel.h prj.h spc.h spx.h
