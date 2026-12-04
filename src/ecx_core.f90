! SPDX-License-Identifier: MIT

module ecx__core
!! Core.
use ecx__common
implicit none(type,external)
private
public :: nm2eV, eV2nm, kTe_

contains

pure elemental function kTe_(T)result(r) 
    !! Compute the thermal voltage.
    implicit none
    real(dp), intent(in) :: T        !! Temperature in °C.
    real(dp) :: r                    !! Thermal voltage in V.
    r = (T+T_K) * kB_eV
end function

pure elemental function nm2eV(lambda)result(E)
    !! Convert wavelength to energy
    implicit none
    real(dp), intent(in) :: lambda
        !! Wavelength in nm.
    real(dp) :: E
        !! Energy in eV.

    E = h_eV * c / (lambda*1.0d-9)
end function


pure elemental function eV2nm(E)result(lambda)
    !! Convert wavelength to energy
    implicit none
    real(dp), intent(in) :: E
        !! Energy in eV.
    real(dp) :: lambda
        !! Wavelength in nm.

    lambda = h_eV * c / (E * 1.0d-9)
end function

end module
