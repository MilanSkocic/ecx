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


elemental function q2c_stcd(Q, a, Rt, Re)result(C)
    !! Compute the effective capacitance from the CPE parameters Q and a.
    !! The Surface Time-Constant Distribution is given by the Burg et a. equation.
    real(dp), intent(in) :: Q         !! CPE parameter in S.s^a or Ohm.s^a.
    real(dp), intent(in) :: a         !! CPE exponent.
    real(dp), intent(in) :: Rt        !! Charge transfer in Ohm.
    real(dp), intent(in) :: Re        !! Electrolyte resistance in Ohm.
    real(dp) :: C                     !! Effective capacitance in F.
    C = Q**(1.0_dp/a) * ((Re*Rt)/(Re+Rt))**((1.0_dp-a)/a)
end function

elemental function q2c_ntcd(Q, a, Rf)result(C)
    !! Compute the effective capacitance from the CPE parameters Q and a.
    !! The Normal Time-Constant Distribution is given by the Hsu and Mansfeld equation.
    real(dp), intent(in) :: Q         !! CPE parameter in S.s^a or Ohm.s^a.
    real(dp), intent(in) :: a         !! CPE exponent.
    real(dp), intent(in) :: Rf        !! Film resistance in Ohm.
    real(dp) :: C                     !! Effective capacitance in F.
    C = Q**(1.0_dp/a) * Rf**((1.0_dp-a)/a)
end function

elemental function q2c_wmax(Q,a,wmax)result(C)
    !! Compute the effective capacitance from the CPE parameters Q and a.
    !! Semi-circle peak is given by the Hsu and Manfeld equation.
    real(dp), intent(in) :: Q         !! CPE parameter in S.s^a or Ohm.s^a.
    real(dp), intent(in) :: a         !! CPE exponent.
    real(dp), intent(in) :: wmax      !! Angular frequency the -ImZ is maximal 
    real(dp) :: C                     !! Effective capacitance in F.
    C = 1.0_dp/Q * wmax**(a-1.0_dp)
end function

end module
