FC := f77
FFLAGS := -u -O

LIBS := -L/usr/local/lib -lwcs_f -lpgplot -L/usr/local/X11/lib -lX11

%.o : %.F
	$(FC) $(FFLAGS) -c -o $@ $<

%.o : %.f
	$(FC) $(FFLAGS) -c -o $@ $<

.PHONY : all clean realclean

all : pgtest

clean realclean :
	$(RM) *.o pgtest

pgtest : pgtest.o pgsbox.o pgcrvl.o pgcrfn.o lngvel.o fscan.o pgwcsl.o
	-@ rm -f $@
	$(FC) $(FFLAGS) -o $@ $^ $(LIBS)
