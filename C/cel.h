#ifndef CEL
#define CEL

#include "proj.h"

struct celprm {
   int flag;
   double ref[4];
   double euler[5];

#if __STDC__
   int (*prjfwd)(double, double, struct prjprm *, double *, double *);
   int (*prjrev)(double, double, struct prjprm *, double *, double *);
#else
   int (*prjfwd)();
   int (*prjrev)();
#endif
};

#if __STDC__
   int celset(char *, struct celprm *, struct prjprm *);
   int celfwd(char *, double, double,
              struct celprm *,
              double *, double *,
              struct prjprm *,
              double *, double *);
   int celrev(char *, double, double,
              struct prjprm *,
              double *, double *,
              struct celprm *,
              double *, double *);
#else /* not __STDC__ */
   int celset(), celfwd(), celrev();
#endif /* __STDC__ */

#define CELSET 137

#endif /* CEL */
