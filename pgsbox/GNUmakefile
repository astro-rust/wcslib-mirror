FC := f77
FFLAGS := -u -O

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
	f77 $(FFLAGS) -o $@ $^ -L/usr/local/lib -lwcs_f -lpgplot
