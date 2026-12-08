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

!-----------------------------------------------------------------------
! MODULE VARIABLES
!-----------------------------------------------------------------------
!{{{2
character(len=*), parameter :: v = "0.1.0"
character(len=:), allocatable, target :: vf
character(len=:), allocatable, target :: vc

character(len=:), allocatable, target :: errmsg_f
character(len=:), allocatable, target :: errmsg_c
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
!{{{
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
!{{{
!! Compute the thermal voltage.
real(dp), intent(in), contiguous :: T(:)        !! Temperature in °C.
real(dp), intent(out), contiguous :: k(:)       !! Thermal voltage in V.
k = k_kTe(T)
end subroutine
!}}}
!-----------------------------------------------------------------------
pure subroutine capi_kTe(T, k, n)bind(C, name="ecx_kTe")
!{{{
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
!{{{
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
!{{{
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
subroutine z(p, w, zout, e, ierr, errmsg) 
!{{{
 !! Compute the complex impedance.
implicit none
real(dp), intent(in), contiguous :: p(:)            !! Parameters defining the element e
real(dp), intent(in), contiguous :: w(:)            !! Angular frequencies in rad.s-1
character(len=1), intent(in) :: e       !! Electrochemical element: R, C, L, Q, O, T, G
complex(dp), intent(out), contiguous :: zout(:)     !! Complex impedance in Ohms.
integer(int32), intent(out) :: ierr     !! Error status
character(len=:), intent(out), pointer :: errmsg   !! Error message


if(allocated(errmsg_f))then
    deallocate(errmsg_f)
endif

ierr = 0
if(size(p)<3)then
    errmsg_f = "The size of p must be 3."
    ierr = 1
    zout = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), &
            ieee_value(0.0_dp, ieee_quiet_nan), &
            dp)
else
    select case(e)
        case("R")
            zout = zr(w, p(1))
            errmsg_f = "No error"
        case("C")
            zout = zc(w, p(1))
            errmsg_f = "No error"
        case("L")
            zout = zl(w, p(1))
            errmsg_f = "No error"
        case("W")
            zout = zw(w, p(1))
            errmsg_f = "No error"
        case("Q")
            zout = zq(w, p(1), p(2))
            errmsg_f = "No error"
        case("O")
            zout = zo(w, p(1), p(2), p(3))
            errmsg_f = "No error"
        case("T")
            zout = zt(w, p(1), p(2), p(3))
            errmsg_f = "No error"
        case("G")
            zout = zg(w, p(1), p(2))
            errmsg_f = "No error"
        case DEFAULT
            ierr = 2
            errmsg_f = "Unknown element: "//e
            zout = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), &
                    ieee_value(0.0_dp, ieee_quiet_nan), &
                    dp)
    end select
endif
errmsg => errmsg_f
end subroutine
!}}}
!-----------------------------------------------------------------------
subroutine capi_z(p, w, zout, e, k, n, errstat, errmsg)bind(C, name="ecx_z")
!{{{
!! Compute the complex impedance for the given element.
integer(c_size_t), intent(in), value :: n            !! Size of w
integer(c_size_t), intent(in), value :: k            !! Size of p
character(len=1,kind=c_char), intent(in), value :: e !! Electrochemical element: R, C, L, Q, O, T, G
real(c_double), intent(in) :: p(k)                   !! Parameters.
real(c_double), intent(in) :: w(n)                   !! Angular frequencies in rad.s-1
complex(c_double_complex), intent(out) :: zout(n)    !! Complex impedance in Ohms.
integer(c_int), intent(out) :: errstat               !! Error status
type(c_ptr), intent(out) :: errmsg                   !! errmsg Error message

character(len=:), pointer :: fptr

call z(p, w, zout, e, errstat, fptr)

if(allocated(errmsg_c))then
    deallocate(errmsg_c)
endif
allocate(character(len=len(fptr)+1) :: errmsg_c)

errmsg_c = fptr // c_null_char
errmsg = c_loc(errmsg_c)
end subroutine
!}}}
!-----------------------------------------------------------------------

!-----------------------------------------------------------------------
! MM()
!-----------------------------------------------------------------------
subroutine mm(p, w, zout, n)
!{{{
!! Compute the measurement model.
real(dp), intent(in), contiguous :: p(:) !! Parameters.
real(dp), intent(in), contiguous :: w(:) !! Angular frequencies in rad.s-1
complex(dp), intent(out), contiguous :: zout(:) !! Complex impedance in Ohms.
integer(int32), intent(in) :: n !! Number of voigt elements.

integer(int32) :: i
integer(int32) :: errstat
character(len=:), pointer :: errmsg
complex(dp) :: zr(size(zout))
complex(dp) :: zc(size(zout))

if(n<1)then
    errstat = 3
    zout = cmplx(ieee_value(0.0_dp, ieee_quiet_nan), ieee_value(0.0_dp, ieee_quiet_nan), dp)
else
    if(size(p) == (1+n*2))then
        call z(p, w, zout, "R", errstat, errmsg)
        do i = 1, n-2
            call z(p(i+1:), w, zr, "R", errstat, errmsg)
            call z(p(i+2:), w, zc, "C", errstat, errmsg)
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
subroutine Q2C(Q, a, Rf, Re, wmax, method, C)
!{{{
!! Compute the effective capacitance: 
!! Surface Time-Constant Distribution
real(dp), contiguous, intent(in) :: Q(:)
real(dp), contiguous, intent(in) :: a(:)
real(dp), contiguous, intent(in) :: Rf(:)
real(dp), contiguous, intent(in) :: Re(:)
character(len=*), intent(in) :: method
real(dp), contiguous, intent(in) :: wmax(:)
real(dp), contiguous, intent(out) :: C(:)

if(method == "normal")then
    C(:) = k_q2c_ntcd(Q,a,Rf)
else if(method == "surface")then
    C(:) = k_q2c_stcd(Q,a,Rf,Re)
else if(method == "max" )then
    C(:) = k_q2c_wmax(Q,a,Rf,wmax)
else
    C(:) = ieee_value(1.0_dp, ieee_quiet_nan)
end if
end subroutine
!}}}
!-----------------------------------------------------------------------
subroutine capi_Q2C(Q, a, Rf, Re, wmax, method, method_len, C, n)bind(C, name="ecx_Q2C")
!{{{
!! C API
integer(c_size_t), intent(in), value :: n
real(c_double), intent(in) :: Q(n)
real(c_double), intent(in) :: a(n)
real(c_double), intent(in) :: Rf(n)
real(c_double), intent(in) :: Re(n)
real(c_double), intent(in) :: wmax(n)
type(c_ptr), intent(in), value :: method
integer(c_size_t), intent(in), value :: method_len
real(c_double), intent(out) :: C(n)

character(len=method_len, kind=c_char), pointer :: method_fptr

if (.not. c_associated(method) .or. method_len == 0) then
    call Q2C(Q, a, Rf, Re, wmax, "", C)
else
    call c_f_pointer(method, method_fptr)
    call Q2C(Q, a, Rf, Re, wmax, method_fptr, C)
end if

end subroutine
!}}}
!-----------------------------------------------------------------------


!-----------------------------------------------------------------------
! SBV()
!-----------------------------------------------------------------------
pure elemental function sbv(U, OCV, j0, aa, ac, za, zc, A, T)result(I)
!{{{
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
!{{{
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
!{{{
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
!{{{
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
!{{{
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
