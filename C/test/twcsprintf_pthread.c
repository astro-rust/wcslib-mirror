/* Standalone C MWE for the WCSLIB wcsprintf_buff race.
 *
 * Compile against an unpacked WCSLIB source tree.  Examples (from any
 * directory that contains this file and the wcslib-8.8/ tree):
 *
 *   # Reproduce the race (unpatched WCSLIB):
 *   gcc -O2 -pthread -I wcslib-8.8/C wcsprintf_mwe.c wcslib-8.8/C/wcsprintf.c \
 *       -o wcsprintf_mwe_bad
 *   ./wcsprintf_mwe_bad
 *
 *   # With the thread-local patch applied:
 *   patch -p1 -d wcslib-8.8 < wcslib-8.8-wcsprintf-thread-local.patch
 *   gcc -O2 -pthread -I wcslib-8.8/C wcsprintf_mwe.c wcslib-8.8/C/wcsprintf.c \
 *       -o wcsprintf_mwe_good
 *   ./wcsprintf_mwe_good
 *
 * Each thread loops calling
 *     wcsprintf_set(NULL);
 *     wcsprintf("<thread-tid> <padding-string>\n");
 *     const char *out = wcsprintf_buf();
 *     -- check that `out` starts with the expected "<thread-tid>" prefix --
 *
 * The buffer contents we read should always be exactly what this thread
 * just wrote.  Without the fix, two threads' formatted output and buffer
 * resets interleave on the shared wcsprintf_buff and we read back either
 * an empty string, another thread's prefix, or a corrupted mixture; and
 * concurrent buffer growth races realloc() and crashes inside libc.
 *
 * Expected output:
 *
 *   unpatched: many "corrupted" lines plus (often) a segfault
 *   patched:   "OK: 0 corrupted out of <N> reads"
 */
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "wcsprintf.h"

#define NTHREADS    8
#define NITERATIONS 5000
#define PADDING     "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
#define PAD_BYTES   64  /* keep in sync with PADDING above */

static unsigned long corruptions[NTHREADS];

static void *worker(void *arg)
{
  long tid = (long)arg;
  char prefix[32];
  /* What our output is supposed to start with: "<tid> " */
  snprintf(prefix, sizeof(prefix), "%ld ", tid);
  size_t prefix_len = strlen(prefix);

  for (int i = 0; i < NITERATIONS; i++) {
    if (wcsprintf_set(NULL) != 0) {
      /* allocation failed -- give up cleanly */
      return NULL;
    }
    wcsprintf("%ld %s\n", tid, PADDING);

    const char *out = wcsprintf_buf();
    if (out == NULL || strncmp(out, prefix, prefix_len) != 0) {
      corruptions[tid]++;
    }
  }
  return NULL;
}

int main(void)
{
  pthread_t threads[NTHREADS];

  for (long t = 0; t < NTHREADS; t++) {
    if (pthread_create(&threads[t], NULL, worker, (void *)t) != 0) {
      perror("pthread_create");
      return 1;
    }
  }
  for (int t = 0; t < NTHREADS; t++) {
    pthread_join(threads[t], NULL);
  }

  unsigned long total_corruptions = 0;
  for (int t = 0; t < NTHREADS; t++) total_corruptions += corruptions[t];

  unsigned long total_reads = (unsigned long)NTHREADS * NITERATIONS;
  if (total_corruptions == 0) {
    printf("OK: 0 corrupted out of %lu reads\n", total_reads);
    return 0;
  } else {
    printf("RACE: %lu corrupted out of %lu reads\n",
           total_corruptions, total_reads);
    for (int t = 0; t < NTHREADS; t++) {
      printf("  thread %d: %lu\n", t, corruptions[t]);
    }
    return 1;
  }
}
