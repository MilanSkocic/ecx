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

extern void ecx_kTe(double *T, double *k, size_t n); 

extern void ecx_nm2eV(double *lambda, double *E, size_t n); 

extern double ecx_nernst(double E0, int z, double *aox, double *vox, size_t nox, double *ared, double *vred, size_t nred, double T);

extern void ecx_sbv(double *U, double OCV, double j0, double aa, double ac, double za, double zc, double A, double T, double *i, size_t n);

extern void ecx_bv(double *U, double OCV, double j0, double jdla, double jdlc, double aa, double ac, double za, double zc, double A, double T, double *i, size_t n);

/// Compute the complex impedance.
/// 
/// The electrochemical elements that are supported are R, C, L, Q, O,T.
/// 
/// Parameters
/// e             Electrochemical element: R, C, L, Q, O, T, G.
/// w             Angular frequency in rad.s^-1.
/// p             Parameters for the element e.
/// ze            Complex impedance in Ohm.
/// nwz           Size of w and ze.
/// np            Size of p (np>=3).
/// ierr          Error code.     
/// errmsg        Error message.
/// errmsg_size   Size of errmsg.
extern void ecx_z(char e, double *w, double *p, ecx_cdouble *ze, size_t nwz, size_t np, int *errstat, char *errmsg, size_t errmsg_size); 

/// Compute the effective capacitance C from the CPE parameters Q and a.
/// The adequate formula is chosen according to the values passed in
/// the argument p. Three methods are commonly used in electrochemistry
/// for determining the effective capacitance depending on the phenomenon 
/// responsible for the CPE-like behavior:
///   o Surface Time-Constant Distribution: stcd
///   o Normal Time-Constant Disribution: ntcd
///   o Minimal value of ImZ: angular frequence
///
/// The adequate method is applied according to the values of p.  
///  - STCD      p[1]> 0.0, p[2]> 0.0, p[3]<=0.0
///  - NSTD      p[1]> 0.0, p[2]<=0.0, p[3]<=0.0
///  - PEAK      p[1]<=0.0, p[2]<=0.0, p[3]> 0.0
///
/// Parameters
/// Q             CPE parameter in S.s^a or Ohm.s^a.
/// a             CPE exponent.
/// p             Parameters R, Re, wmax
/// C             Effective capacitance in F.
/// nQaC          Size of Q, a, C.
/// np            Size of p (np>=3).
/// ierr          Error code.
/// errmsg        Error message.
/// errmsg_size   Size of errmsg.
extern void ecx_q2c(double *Q, double *a, double *p, double *C, size_t nQaC, size_t np, int *ierr, char *errmsg, int errmsg_size);

#endif


