%.o : %.F
	f77 -u -c -g -o $@ $<

%.o : %.f
	f77 -u -c -g -o $@ $<

all : pgtest

clean :
	$(RM) *.o pgtest

pgtest : pgtest.o pgcrvl.o lngvel.o radar.o pgwcsl.o
	f77 -g -o $@ $^ -L/usr/local/lib -lwcs_f -lpgplot
