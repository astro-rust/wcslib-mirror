#-----------------------------------------------------------------------------
# GNU makefile for building PGSBOX 3.2.
#
# This makefile assumes that you will be compiling with g77 and gcc, that
# WCSLIB 3.2 has already been built in ../C, and that the FORTRAN and C
# include files reside in ../FORTRAN and ../C (as in the distribution kit).
#
# It's quite likely that you will to modify it for your own purposes.
#
# $Id: GNUmakefile,v 3.2 2003/09/09 07:50:21 mcalabre Exp $
#-----------------------------------------------------------------------------
# FORTRAN compiler and options.
FC := g77
FFLAGS := -O -Wimplicit -Wno-globals

# C compiler and options.
CC := gcc
CFLAGS := -O -Wall -Wno-parentheses

# Linker options.
LD := g77
LDFLAGS := -s

# Libraries required for building the test programs.
LIBS := -L../C -lwcs -lcpgplot -lpgplot_g77 -lpng -lz
LIBS += -L/usr/local/X11/lib -lX11

%.o : %.c
	$(CC) $(CFLAGS) -I. -I../C -I/usr/local/include -c -o $@ $<

%.o : %.F
	$(FC) $(FFLAGS) -I../FORTRAN -c -o $@ $<

%.o : %.f
	$(FC) $(FFLAGS) -I../FORTRAN -c -o $@ $<

.PHONY : all clean realclean

all : pgtest cpgtest

clean realclean :
	$(RM) *.o pgtest cpgtest

pgtest : pgtest.o pgsbox.o pgcrfn.o lngvel.o fscan.o pgwcsl.o
	-@ rm -f $@
	$(LD) $(LDFLAGS) -o $@ $^ $(LIBS)

cpgtest : cpgtest.o cpgsbox.o pgsbox.o pgcrfn.o lngvel.o fscan.o pgwcsl.o
	-@ rm -f $@
	$(LD) $(LDFLAGS) -o $@ $^ $(LIBS)
