#ifndef __SIGNAL_H
#define __SIGNAL_H

#ifdef __cplusplus
extern "C"
{
#endif

typedef int sig_atomic_t;
typedef void (*_sig_func_ptr)(int);
#define SIG_DFL ((_sig_func_ptr) 0)
#define SIG_IGN ((_sig_func_ptr) 1)
#define SIG_ERR ((_sig_func_ptr) -1)
#define SIGINT 0xfff1 /* CTRL+C (DOS _CTRLVC vector) */
#define SIGABRT 0xfffa /* abort() */
#define SIGTERM 0xfffb /* raise only */
#define SIGSEGV 0x02 /* bus error exception */
#define SIGILL 0x04 /* illegal instruction exception */
#define SIGFPE 0x05 /* zero divide exception */
_sig_func_ptr signal(int, _sig_func_ptr);
int raise(int);

#ifdef __cplusplus
}
#endif
#endif
