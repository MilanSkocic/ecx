// SPDX-License-Identifier: MIT

#ifndef ECX_H
#define ECX_H
#include <complex.h>
#if _MSC_VER
    #define ADD_IMPORT __declspec(dllimport)
    typedef _Dcomplex ecx_cdouble; 
    #define ecx_cbuild(real, imag) (_Cbuild(real, imag))
#else
    #define ADD_IMPORT
    typedef double _Complex ecx_cdouble; 
    #define ecx_cbuild(real, imag) (real+I*imag) 
#endif

extern char* ecx_version(void);


ADD_IMPORT extern const double ecx_PI; 
ADD_IMPORT extern const double ecx_T_K; 
ADD_IMPORT extern const double ecx_kB; 
ADD_IMPORT extern const double ecx_kB_eV; 
ADD_IMPORT extern const double ecx_qe; 

extern void ecx_kTe(double *T, double *kTe, size_t n); 
extern void ecx_nm2eV(double *lambda, double *E, size_t n); 
extern double ecx_nernst(double E0, int z, double *aox, double *vox, size_t nox, double *ared, double *vred, size_t nred, double T);
extern void ecx_sbv(double *U, double OCV, double j0, double aa, double ac, double za, double zc, double A, double T, double *i, size_t n);
extern void ecx_bv(double *U, double OCV, double j0, double jdla, double jdlc, double aa, double ac, double za, double zc, double A, double T, double *i, size_t n);
extern void ecx_z(char e, double *w, double *p, ecx_cdouble *ze, 
                          size_t nwz, size_t np, 
                          int *errstat, char *errmsg, size_t errmsg_size); 

extern void ecx_Q2C(double *Q, double *a, double *p, double *C, 
                    size_t nQaC, size_t np, 
                    int *ierr, char *errmsg, int errmsg_size);

#endif


