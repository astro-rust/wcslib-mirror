FC := g77
FFLAGS := -g -Wimplicit

CC := gcc
CFLAGS := -g -I/usr/local/include/wcslib

LIBS := -L/usr/local/lib -lwcs_f -lwcs_c -lpgplot_g77 -lpng
LIBS += -L/usr/local/X11/lib -lX11 -L/opt/SUNWspro/lib -lsunmath

%.o : %.c
	$(CC) $(CFLAGS) -c -o $@ $<

%.o : %.F
	$(FC) $(FFLAGS) -c -o $@ $<

%.o : %.f
	$(FC) $(FFLAGS) -c -o $@ $<

.PHONY : all clean realclean

all : pgtest

clean realclean :
	$(RM) *.o pgtest

pgtest : pgtest.o pgsbox.o pgcrvl.o pgcrfn.o lngvel.o fscan.o pgwcsl.o cylfix.o
	-@ rm -f $@
	$(FC) $(FFLAGS) -o $@ $^ $(LIBS)
