#ifndef WCS
#define WCS

#include "cel.h"
#include "lin.h"

#if __STDC__
   int wcsfwd(char *,
              double, double,
              struct celprm *, 
              double *, double *, 
              struct prjprm *, 
              double[], 
              struct linprm *,
              double[]);

   int wcsrev(char *,
              double[], 
              struct linprm *,
              double[], 
              struct prjprm *, 
              double *, double *, 
              struct celprm *, 
              double *, double *);

   int wcsmix(char *,
              int,
              double *, double, int,
              double *, double *,
              struct celprm *,
              double *, double *,
              struct prjprm *,
              double[], 
              struct linprm *,
              double[]);

#else /* not __STDC__ */
   int wcsfwd(), wcsrev(), wcsmix();
#endif /* __STDC__ */

#endif /* WCS */
