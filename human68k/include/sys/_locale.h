/* sys/_locale.h (newlib): locale_t
   XSDK: was missing; the XC libc has no locale_t functions. */
#ifndef _SYS__LOCALE_H
#define _SYS__LOCALE_H

struct __locale_t;
typedef struct __locale_t *locale_t;

#endif /* _SYS__LOCALE_H */
