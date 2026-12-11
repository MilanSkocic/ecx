! SPDX-License-Identifier: MIT

!=======================================================================
! MODULE: ECX
!=======================================================================
module ecx
!{{{1
!! Main module for ecx.
use ecx__common
use ecx__core, only: k_kTe=>kTe, nm2eV, &
                     k_q2c_stcd=>q2c_stcd, k_q2c_ntcd=>q2c_ntcd, k_q2c_wmax=>q2c_wmax
use ecx__eis, only: zr, zc, zl, zq, zw, zo, zt, zg
implicit none(type,external)
private

integer, parameter :: ERR_P_SIZE                    = 1
integer, parameter :: ERR_UNKNOWN_ELEMENT           = 2
integer, parameter :: ERR_Qa_SIZE                   = 3
integer, parameter :: ERR_UNKNOWN_METHOD            = 4


!-----------------------------------------------------------------------
! MODULE VARIABLES
!-----------------------------------------------------------------------
!{{{2
character(len=*), parameter :: v = "0.1.0"
character(len=:), allocatable, target :: vf
character(len=:), allocatable, target :: vc
!}}}
!-----------------------------------------------------------------------

!+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
! PUBLIC
!+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
!{{{2
public :: version, capi_version
public :: kTe, z, mm
public :: sbv, bv, nernst
public :: Q2C
!}}}
!+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

!}}}

contains
!{{{1
!-----------------------------------------------------------------------
! VERSION()
!-----------------------------------------------------------------------
function version()result(fptr)
!{{{2
!! Get the version.
character(len=:), pointer :: fptr !! Pointer to a string (=>version).
if(allocated(vf))then
    deallocate(vf)
endif
allocate(character(len=len(v)) :: vf)
vf = v
fptr => vf
end function version
!}}}
!-----------------------------------------------------------------------
function capi_version()bind(C,name="ecx_version")result(cptr)
!{{{2
!! C API - Get the version
type(c_ptr) :: cptr !! C pointer to a string indicating the version.
character(len=:), pointer :: fptr
fptr => version()
if(allocated(vc))then
    deallocate(vc)
endif
allocate(character(len=len(fptr)+1) :: vc)
vc = fptr // c_null_char
cptr = c_loc(vc)
end function capi_version
!}}}
!-----------------------------------------------------------------------



!-----------------------------------------------------------------------
! KTE()
!-----------------------------------------------------------------------
pure subroutine kTe(T, k)
!{{{2
!! Compute the thermal voltage.
real(dp), intent(in), contiguous :: T(:)        !! Temperature in °C.
real(dp), intent(out), contiguous :: k(:)       !! Thermal voltage in V.
k = k_kTe(T)
end subroutine
!}}}
!-----------------------------------------------------------------------
pure subroutine capi_kTe(T, k, n)bind(C, name="ecx_kTe")
!{{{2
! C API
integer(c_size_t), intent(in), value :: n !! Size of T and kTe.
real(c_double), intent(in) :: T(n)        !! Temperature in °C.
real(c_double), intent(out) :: k(n)    !! Thermal voltage in V.
call kTe(T,k)
end subroutine
!}}}
!-----------------------------------------------------------------------

!-----------------------------------------------------------------------
! NERNST()
!-----------------------------------------------------------------------
pure function nernst(E0, z, aox, vox, ared, vred, T)result(E)
!{{{2
!! Compute the Nernst electrochemical potential in V.
implicit none
real(dp), intent(in) :: E0 !! Standard electrochemical potential in V.
integer(int32), intent(in) :: z !! Number of exchanged electrons.
real(dp), intent(in), contiguous :: aox(:)  !! Activities of the oxidants.
real(dp), intent(in), contiguous :: vox(:)  !! Coefficients for the oxidants.
real(dp), intent(in), contiguous :: ared(:) !! Activities of the reductants
real(dp), intent(in), contiguous :: vred(:) !! Coefficients for the reductants.
real(dp), intent(in) :: T                   !! Temperature in °C.
real(dp) :: E                               !! Nernst potential in V. 

real(dp) :: ox, red, kTe

kTe = k_kTe(T)
ox = product(aox**vox)
red = product(ared**vred)

E = E0 + kTe/z * log(ox/red)
end function
!}}}
!-----------------------------------------------------------------------
pure function capi_nernst(E0, z, aox, vox, nox, ared, vred, nred, T)result(E)bind(C, name="ecx_nernst")
!{{{2
!! Compute the Nernst electrochemical potential in V.
implicit none
real(c_double), intent(in), value :: E0       !! Standard electrochemical potential in V.
integer(c_int), intent(in), value :: z        !! Number of exchanged electrons.
integer(c_size_t), intent(in), value :: nox   !! Number of oxidants.
integer(c_size_t), intent(in), value :: nred  !! Number of reductants.
real(c_double), intent(in) :: aox(nox)        !! Activities of the oxidants.
real(c_double), intent(in) :: vox(nox)        !! Coefficients for the oxidants.
real(c_double), intent(in) :: ared(nred)      !! Activities of the reductants
real(c_double), intent(in) :: vred(nred)      !! Coefficients for the reductants.
real(c_double), intent(in), value :: T        !! Temperature in °C.
real(c_double) :: E
E = nernst(E0, z, aox, vox, ared, vred, T)
end function
!}}}
!-----------------------------------------------------------------------



!-----------------------------------------------------------------------
! Z()
!-----------------------------------------------------------------------
subroutine z(e, w, p, ze, ierr, errmsg) 
!{{{2
 !! Compute the complex impedance.
implicit none
real(dp), intent(in), contiguous :: p(:)            !! Parameters defining the element e
real(dp), intent(in), contiguous :: w(:)            !! Angular frequencies in rad.s-1
character(len=1), intent(in) :: e                   !! Electrochemical element: R, C, L, Q, O, T, G
complex(dp), intent(out), contiguous :: ze(:)       !! Complex impedance in Ohms.
integer(int32), intent(out) :: ierr     !! Error status
character(len=*), intent(out) :: errmsg   !! Error message

ierr = 0
errmsg = "No error."

if(size(p)<3)then
    errmsg = "The size of p must be 3."
    ierr = ERR_P_SIZE
    ze = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), &
            ieee_value(0.0_dp, ieee_quiet_nan), &
            dp)
else
    select case(e)
        case("R")
            ze = zr(w, p(1))
            errmsg = "No error"
        case("C")
            ze = zc(w, p(1))
            errmsg = "No error"
        case("L")
            ze = zl(w, p(1))
            errmsg = "No error"
        case("W")
            ze = zw(w, p(1))
            errmsg = "No error"
        case("Q")
            ze = zq(w, p(1), p(2))
            errmsg = "No error"
        case("O")
            ze = zo(w, p(1), p(2), p(3))
            errmsg = "No error"
        case("T")
            ze = zt(w, p(1), p(2), p(3))
            errmsg = "No error"
        case("G")
            ze = zg(w, p(1), p(2))
            errmsg = "No error"
        case DEFAULT
            ierr = ERR_UNKNOWN_ELEMENT
            errmsg = "Unknown element: "//e
            ze = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), &
                    ieee_value(0.0_dp, ieee_quiet_nan), &
                    dp)
    end select
endif
end subroutine
!}}}
!-----------------------------------------------------------------------
subroutine capi_z(e, w, p, ze, nwz, np, ierr, errmsg, errmsg_size)bind(C, name="ecx_z")
!{{{2
!! Compute the complex impedance for the given element.
integer(c_size_t), intent(in), value :: nwz            !! Size of w
integer(c_size_t), intent(in), value :: np            !! Size of p
character(len=1,kind=c_char), intent(in), value :: e !! Electrochemical element: R, C, L, Q, O, T, G
real(c_double), intent(in) :: p(np)                   !! Parameters.
real(c_double), intent(in) :: w(nwz)                   !! Angular frequencies in rad.s-1
complex(c_double_complex), intent(out) :: ze(nwz)      !! Complex impedance in Ohms.
integer(c_int), intent(out) :: ierr                  !! Error status
type(c_ptr), intent(in), value :: errmsg             !! errmsg Error message
integer(c_size_t), intent(in), value :: errmsg_size  !! Size of errmsg

character(len=256) :: errmsg_f

call z(e, w, p, ze, ierr, errmsg_f)
call fstr_to_cstr(trim(errmsg_f), errmsg, errmsg_size)
end subroutine
!}}}
!-----------------------------------------------------------------------

!-----------------------------------------------------------------------
! MM()
!-----------------------------------------------------------------------
subroutine mm(p, w, zout, n)
!{{{2
!! Compute the measurement model.
real(dp), intent(in), contiguous :: p(:) !! Parameters.
real(dp), intent(in), contiguous :: w(:) !! Angular frequencies in rad.s-1
complex(dp), intent(out), contiguous :: zout(:) !! Complex impedance in Ohms.
integer(int32), intent(in) :: n !! Number of voigt elements.

integer(int32) :: i
integer(int32) :: errstat
character(len=:), allocatable :: errmsg
complex(dp) :: zr(size(zout))
complex(dp) :: zc(size(zout))

if(n<1)then
    errstat = 3
    zout = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), ieee_value(0.0_dp, ieee_quiet_nan), dp)
else
    if(size(p) == (1+n*2))then
        call z("R", w, p, zout, errstat, errmsg)
        do i = 1, n-2
            call z("R", w, p(i+1:), zr, errstat, errmsg)
            call z("C", w, p(i+2:), zc, errstat, errmsg)
            zout = zout + (zr*zc) / (zr+zc)
        enddo
    else
        errstat = 4
        zout = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), ieee_value(0.0_dp, ieee_quiet_nan), dp)
    endif
endif
end subroutine
!}}}
!-----------------------------------------------------------------------

!-----------------------------------------------------------------------
! Q2C()
!-----------------------------------------------------------------------
subroutine Q2C(Q, a, p, C, ierr, errmsg)
!{{{2
!! Compute the effective capacitance:
!!  - Surface Time-Constant Distribution   p(1)> 0.0,  p(2)> 0.0, p(3)<=0.0
!!  - Normal Time-Constant Distribution    p(1)> 0.0,  p(2)<=0.0, p(3)<=0.0
!!  - Peak angular frequency               p(1)<=0.0,  p(2)<=0.0, p(3)> 0.0
real(dp), contiguous, intent(in) :: Q(:)   !! CPE parameter in S.s^a or Ohm.s^a.
real(dp), contiguous, intent(in) :: a(:)   !! CPE exponent.
real(dp), intent(in) :: p(:)               !! p=[R, Re, wmax]
real(dp), contiguous, intent(out) :: C(:)  !! Effective capacitance in F.
integer(int32), intent(out) :: ierr        !! Error code. 
character(len=*), intent(out) :: errmsg    !! Error message

ierr = 0
errmsg = "No error."

if(size(Q) /= size(a)) then
    ierr = ERR_Qa_SIZE
    errmsg = "Q and a must have the same size."
end if

if(size(p) < 3) then
    ierr = ERR_P_SIZE
    errmsg = "p must have a size of at least 3 elements."
    C(:) = ieee_value(1.0_dp, ieee_quiet_nan)
    return
end if

if(p(3)>0.0_dp)then
    C(:) = k_q2c_wmax(Q,a,p(3))
else if((p(1)>0.0_dp) .and. (p(2)>0.0_dp))then
    C(:) = k_q2c_stcd(Q, a, p(1), p(2))
else if(p(1)>0.0_dp)then
    C(:) = k_q2c_ntcd(Q, a, p(1))
else
    ierr = ERR_UNKNOWN_METHOD
    errmsg = "Unknown method."
    C(:) = ieee_value(1.0_dp, ieee_quiet_nan)
end if
end subroutine
!}}}
!-----------------------------------------------------------------------
subroutine capi_Q2C(Q, a, p, C, nQac, np, ierr, errmsg, errmsg_size)bind(C, name="ecx_Q2C")
!{{{2
!! C API
integer(c_size_t), intent(in), value :: nQaC        !! Size of Q, a, C.
integer(c_size_t), intent(in), value :: np          !! Size of p. np >= 3.
real(c_double), intent(in) :: Q(nQaC)                  !! CPE parameter in S.s^a or Ohm.s^a.
real(c_double), intent(in) :: a(nQaC)                  !! CPE exponent.
real(c_double), intent(in) :: p(np)                  !! R, Re, wmax
real(c_double), intent(out) :: C(nQaC)                 !! Effective capacitance in F.
integer(c_int), intent(out) :: ierr                 !! Error status
type(c_ptr), intent(in), value :: errmsg            !! Error message
integer(c_size_t), intent(in), value :: errmsg_size  !! Size of errmsg

character(len=256) :: errmsg_f

call Q2C(Q, a, p, C, ierr, errmsg_f)
call fstr_to_cstr(errmsg_f, errmsg, errmsg_size)
end subroutine
!}}}
!-----------------------------------------------------------------------


!-----------------------------------------------------------------------
! SBV()
!-----------------------------------------------------------------------
pure elemental function sbv(U, OCV, j0, aa, ac, za, zc, A, T)result(I)
!{{{2
!! Compute Butler Volmer equation without mass transport.
real(dp), intent(in) :: OCV !! Open Circuit Voltage in V.
real(dp), intent(in) :: U !! Electrochemical potential in V.
real(dp), intent(in) :: j0 !! Exchange current density in A.cm-2.
real(dp), intent(in) :: aa !! Anodic transfer coefficient.
real(dp), intent(in) :: ac !! Cathodic transfer coefficient.
real(dp), intent(in) :: za !! Number of exchnaged electrons in the anodic branch.
real(dp), intent(in) :: zc !! Number of exchnaged electrons in the cathodic branch.
real(dp), intent(in) :: A !! Area in cm2.
real(dp), intent(in) :: T !! Temperature in °C.
real(dp) :: I             !! Current in A.

real(dp) :: kTe

kTe = k_kTe(T)

I = A * j0 * (exp(aa * za * (U - OCV) / kTe) - exp(-ac * zc * (U - OCV) / kTe));
end function
!}}}
!-----------------------------------------------------------------------
pure subroutine capi_sbv(U, OCV, j0, aa, ac, za, zc, A, T, I, n)bind(c, name="ecx_sbv")
!{{{2
! CAPI
integer(c_size_t), intent(in), value :: n   !! Size of U and I.
real(c_double), intent(in), value :: OCV    !! Open circuit potential in volts.
real(c_double), intent(in) :: U(n)          !! Potential in volts.
real(c_double), intent(in), value :: j0     !! Exchange current density in A.cm-2.
real(c_double), intent(in), value :: aa     !! Anodic transfert coefficient.
real(c_double), intent(in), value :: ac     !! Cathodic transfert coefficient.
real(c_double), intent(in), value :: za     !! Number of exchanged electrons in anodic branch.
real(c_double), intent(in), value :: zc     !! Number of exchanged electrons in cathodic branch.
real(c_double), intent(in), value :: A      !! Area in cm2.
real(c_double), intent(in), value :: T      !! Temperature in °C.
real(c_double), intent(out) :: I(n)         !! Current in A.
I = sbv(U, OCV, j0, aa, ac, za, zc, A, T)
end subroutine
!}}}
!-----------------------------------------------------------------------

!-----------------------------------------------------------------------
! BV()
!-----------------------------------------------------------------------
elemental function bv(U, OCV, j0, jdla, jdlc, aa, ac, za, zc, A, T)result(I)
!{{{2
!! Compute Butler Volmer equation with mass transport.
implicit none
real(dp), intent(in) :: OCV !! Open Circuit Voltage in V.
real(dp), intent(in) :: U !! Electrochemical potential in V.
real(dp), intent(in) :: j0 !! Exchange current density in A.cm-2.
real(dp), intent(in) :: jdla !! Anodic diffusion limiting current density in A.cm-2.
real(dp), intent(in) :: jdlc !! Cathodic diffusion limiting current density in A.cm-2.
real(dp), intent(in) :: aa !! Anodic transfer coefficient.
real(dp), intent(in) :: ac !! Cathodic transfer coefficient.
real(dp), intent(in) :: za !! Number of exchnaged electrons in the anodic branch.
real(dp), intent(in) :: zc !! Number of exchnaged electrons in the cathodic branch.
real(dp), intent(in) :: A !! Area in cm2.
real(dp), intent(in) :: T !! Temperature in °C.
real(dp) :: I             !! Current in A.

real(dp) :: kTe, num, denom

kTe = k_kTe(T)

num = sbv(U, OCV, j0, aa, ac, za, zc, 1.0_dp, T)
denom = 1 + j0 / jdla * exp(aa * za * (U - OCV) / kTe) + j0 / jdlc * exp(-ac * zc * (U - OCV) / kTe);

I = A * num / denom;
end function
!}}}
!-----------------------------------------------------------------------
pure subroutine capi_bv(U, OCV, j0, jdla, jdlc, aa, ac, za, zc, A, T, I, n)bind(c, name="ecx_bv")
!{{{2
! C API
integer(c_size_t), intent(in), value :: n       !! Size of U and I.
real(c_double), intent(in), value :: OCV        !! Open circuit potential in volts.
real(c_double), intent(in) :: U(n)              !! Potential in volts.
real(c_double), intent(in), value :: j0         !! Exchange current density in A.cm-2
real(c_double), intent(in), value :: jdla       !! Anodic diffusion limiting current density in A.cm-2.
real(c_double), intent(in), value :: jdlc       !! Cathodic diffusion limiting current density in A.cm-2.
real(c_double), intent(in), value :: aa         !! Anodic transfert coefficient.
real(c_double), intent(in), value :: ac         !! Cathodic transfert coefficient.
real(c_double), intent(in), value :: za         !! Number of exchanged electrons in anodic branch.
real(c_double), intent(in), value :: zc         !! Number of exchanged electrons in cathodic branch.
real(c_double), intent(in), value :: A          !! Area in cm2.
real(c_double), intent(in), value :: T          !! Temperature in °C.
real(c_double), intent(out) :: I(n)             !! Current in A.
I = bv(U, OCV, j0, jdla, jdlc, aa, ac, za, zc, A, T)
end subroutine
!}}}
!-----------------------------------------------------------------------



!-----------------------------------------------------------------------
! NM2EV() 
! Implemented Fortran driver. Do not use the kernel directly.
!-----------------------------------------------------------------------
pure subroutine capi_nm2eV(lambda, E, n)bind(C, name="ecx_nm2eV")
!{{{2
    !! C API - Convert wavelength to energy
    integer(c_size_t), intent(in), value :: n !! Size of lambda and E.
    real(c_double), intent(in) :: lambda(n) !! Wavelength in nm.
    real(c_double), intent(out) :: E(n) !! Energy in eV.
    E = nm2eV(lambda)
end subroutine
!}}}
!-----------------------------------------------------------------------

!}}}
end module
