! SPDX-License-Identifier: MIT

module ecx__common
    !! Common module for ecx.
    use, intrinsic :: ieee_arithmetic, only: ieee_quiet_nan, &
                                             ieee_value, &
                                             ieee_is_nan
    use, intrinsic :: iso_c_binding, only: c_size_t, &
                                           c_int,    &
                                           c_double, &
                                           c_double_complex, &
                                           c_char,   &
                                           c_ptr,    &
                                           c_null_char, &
                                           c_loc, &
                                           c_associated, &
                                           c_f_pointer
    use stdlib_kinds, only: int64, dp, int32, sp
    use stdlib_optval, only: optval
    use stdlib_codata, only: PLANCK_CONSTANT_IN_EV_HZ, &      ! CODATA 2022
                             SPEED_OF_LIGHT_IN_VACUUM, &
                             BOLTZMANN_CONSTANT_IN_EV_K, &
                             BOLTZMANN_CONSTANT, &
                             ELEMENTARY_CHARGE
    use stdlib_constants, only: PI_dp
    use stdlib_math, only: linspace, logspace, deg2rad, rad2deg
    implicit none(type,external)
    public

    real(dp), parameter :: PI = PI_dp !< PI
    real(dp), parameter :: T_K=273.15_dp !< 0°C in Kelvin.
    real(dp), parameter :: kB = BOLTZMANN_CONSTANT%value
    real(dp), parameter :: kB_eV = BOLTZMANN_CONSTANT_IN_EV_K%value
    real(dp), parameter :: h_eV = PLANCK_CONSTANT_IN_EV_HZ%value
    real(dp), parameter :: c = SPEED_OF_LIGHT_IN_VACUUM%value
    real(dp), parameter :: qe = ELEMENTARY_CHARGE%value

    real(c_double), bind(C, name="ecx_PI") :: capi_PI = PI
    real(c_double), bind(C, name="ecx_T_K") :: capi_T_K = T_K
    real(c_double), bind(C, name="ecx_kB") :: capi_kB = kB
    real(c_double), bind(C, name="ecx_kB_eV") :: capi_kB_eV = kB_eV
    real(c_double), bind(C, name="ecx_qe") :: capi_qe = qe

contains

subroutine fstr_to_cstr(fstr, c_char_p, c_char_p_size)
    !! Pass a f string to C char buffer.
    character(len=*), intent(in) :: fstr
    type(c_ptr), intent(in), value :: c_char_p
    integer(c_size_t), intent(in), value :: c_char_p_size

    integer(c_size_t) :: copy_len, i
    character(kind=c_char, len=1), pointer :: f_char_p(:)

    if (c_associated(c_char_p) .and. (c_char_p_size > 0_c_size_t))then

        call c_f_pointer(c_char_p, f_char_p, [c_char_p_size])
        copy_len = min(int(len(fstr), c_size_t), c_char_p_size - 1_c_size_t)

        do i = 1_c_size_t, copy_len
            f_char_p(i) = fstr(i:i)
        end do
        f_char_p(copy_len + 1_c_size_t) = c_null_char
    end if
end subroutine

end module ecx__common
