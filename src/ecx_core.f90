! SPDX-License-Identifier: MIT

module ecx__core
!! Core.
use ecx__common
implicit none(type,external)
private
public :: nm2eV, eV2nm, kTe, q2c_stcd, q2c_ntcd, q2c_wmax

contains

elemental function kTe(T)result(r) 
!! Compute the thermal voltage.
real(dp), intent(in) :: T        !! Temperature in °C.
real(dp) :: r                    !! Thermal voltage in V.
r = (T+T_K) * kB_eV
end function

elemental function nm2eV(lambda)result(E)
!! Convert wavelength to energy
real(dp), intent(in) :: lambda !! Wavelength in nm.
real(dp) :: E !! Energy in eV.
E = h_eV * c / (lambda*1.0d-9)
end function


elemental function eV2nm(E)result(lambda)
!! Convert wavelength to energy
real(dp), intent(in) :: E !! Energy in eV.
real(dp) :: lambda !! Wavelength in nm.
lambda = h_eV * c / (E * 1.0d-9)
end function


elemental function q2c_stcd(Q, a, Rf, Re)result(C)
!! Compute the effective capacitance from the CPE parameters Q and a.
!! Surface Time-Constant Distribution.  
real(dp), intent(in) :: Q         !! CPE parameter in S.s^a or Ohm.s^a.
real(dp), intent(in) :: a         !! CPE exponent.
real(dp), intent(in) :: Rf        !! Film resistance in Ohm.
real(dp), intent(in) :: Re        !! Electrolyte resistance in Ohm.
real(dp) :: C
C = Q**(1/a) * ((Re*Rf)/(Re+Rf))**((1-a)/a)
end function

elemental function q2c_ntcd(Q, a, Rf)result(C)
!! Compute the effective capacitance from the CPE parameters Q and a.
!! Normal Time-Constant Distribution.
real(dp), intent(in) :: Q         !! CPE parameter in S.s^a or Ohm.s^a.
real(dp), intent(in) :: a         !! CPE exponent.
real(dp), intent(in) :: Rf        !! Film resistance in Ohm.
real(dp) :: C
C = Q**(1/a) * Rf**((1-a)/a)
end function

elemental function q2c_wmax(Q,a,R,wmax)result(C)
!! Compute the effective capacitance from the CPE parameters Q and a.
!! Semi-circle peak
real(dp), intent(in) :: Q         !! CPE parameter in S.s^a or Ohm.s^a.
real(dp), intent(in) :: a         !! CPE exponent.
real(dp), intent(in) :: R         !! Film resistance in Ohm.
real(dp), intent(in) :: wmax      !! Angular frequency the -ImZ is maximal 
real(dp) :: C
C = ieee_value(1.0_dp, ieee_quiet_nan)
end function

end module
