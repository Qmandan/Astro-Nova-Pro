// Astro Nova: one transaction lock per loaded Swiss library, never per isolate.
// The cache key follows Swiss's TLS setting, including builds with TLS disabled.
#include <string.h>
#include <stdlib.h>
#include "sweph/src/swephexp.h"
#ifdef _WIN32
#include <windows.h>
#define EXPORT __declspec(dllexport)
static SRWLOCK gate = SRWLOCK_INIT;
static int acquire(void) { AcquireSRWLockExclusive(&gate); return 0; }
static int release(void) { ReleaseSRWLockExclusive(&gate); return 0; }
#else
#include <pthread.h>
#define EXPORT __attribute__((visibility("default"), used))
static pthread_mutex_t gate = PTHREAD_MUTEX_INITIALIZER;
static int acquire(void) { return pthread_mutex_lock(&gate); }
static int release(void) { return pthread_mutex_unlock(&gate); }
#endif

static TLS char previous_path[AS_MAXCH];
static TLS char previous_jpl[AS_MAXCH];
static TLS int previous_backend, previous_sid;

EXPORT int astro_enter(const char *path, int backend, int sid, const char *jpl) {
  // Swiss silently substitutes a default for overlong paths and honours an
  // environment override. Refuse a different directory before changing state.
  const char *override = getenv("SE_EPHE_PATH");
  if (strlen(path) > AS_MAXCH - 14 || strlen(jpl) >= AS_MAXCH ||
      (*path && override && *override && strcmp(override, path))) return -1;
  int status = acquire();
  if (status) return status;
  if (previous_backend != backend || previous_sid != sid ||
      strcmp(previous_path, path) || strcmp(previous_jpl, jpl)) {
    swe_close();
    // Moshier chart calls have no path setter of their own.
    if (backend == SEFLG_MOSEPH) swe_set_ephe_path(*path ? path : NULL);
    strcpy(previous_path, path);
    strcpy(previous_jpl, jpl);
    previous_backend = backend;
    previous_sid = sid;
  }
  return 0;
}

EXPORT int astro_leave(void) { return release(); }
