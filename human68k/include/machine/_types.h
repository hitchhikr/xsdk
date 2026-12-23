/*
 *  $Id$
 */

#ifndef _MACHINE__TYPES_H
#define _MACHINE__TYPES_H
#include <machine/_default_types.h>

/* XSDK: clock_t is long, as in the XC libc and its stddef.h */
#define __machine_clock_t_defined
#define _CLOCK_T_ long

#endif
