module testsuite__eis
    use testdrive, only : new_unittest, unittest_type, error_type, check
    use ecx__common
    use ecx
    implicit none

    
    public :: collect_suite_eis

contains

subroutine collect_suite_eis(testsuite)
    implicit none
    type(unittest_type), allocatable, intent(out) :: testsuite(:)
    testsuite = [new_unittest('test zr', test_zr), &
                 new_unittest('test zc', test_zc), &
                 new_unittest('test zl', test_zl), &
                 new_unittest('test q2c surface', test_q2c_stcd),&
                 new_unittest('test q2c normal', test_q2c_ntcd)&
                 ]
end subroutine

subroutine test_zr(error)
    implicit none
    type(error_type), allocatable, intent(out) :: error 

    integer(int32) :: errstat
    character(len=:), pointer :: errmsg
    real(dp) :: w(1) = 1.0d0
    real(dp) :: p(3) = [100.0d0, 0.0d0, 0.0d0]
    complex(dp) :: zv(1)
    complex(dp) :: value, expected

    call z(p, w, zv, "R", errstat, errmsg)
    value = zv(1)
    expected = (100.0d0, 0.0d0)

    call check(error, value*1d-2, expected*1d-2, thr=1d-16)
    if (allocated(error)) return
end subroutine

subroutine test_zc(error)
    implicit none
    type(error_type), allocatable, intent(out) :: error 

    integer(int32) :: errstat
    character(len=:), pointer :: errmsg
    real(dp) :: w(1) = 0.01d0
    real(dp) :: p(3) = [100.0d0, 0.0d0, 0.0d0]
    complex(dp) :: zv(1)
    complex(dp) :: value, expected

    call z(p, w, zv, "C", errstat, errmsg)
    value = zv(1)
    expected = (0.0d0, -1.0d0)

    call check(error, value, expected, thr=1d-16)
    if (allocated(error)) return

end subroutine

subroutine test_zl(error)
    implicit none
    type(error_type), allocatable, intent(out) :: error 

    integer(int32) :: errstat
    character(len=:), pointer :: errmsg
    real(dp) :: w(1) = 0.010d0
    real(dp) :: p(3) = [100.0d0, 0.0d0, 0.0d0]
    complex(dp) :: zv(1)
    complex(dp) :: value, expected

    call z(p, w, zv, "L", errstat, errmsg)
    value = zv(1)
    expected = (0.0d0, 1.0d0)

    call check(error, value, expected, thr=1d-16)
    if (allocated(error)) return
end subroutine


subroutine test_q2c_stcd(error)
    implicit none
    type(error_type), allocatable, intent(out) :: error 

    integer(int32) :: ierr
    character(len=256), pointer :: errmsg
    
    real(dp) :: value(1), expected(1), Q(1), a(1), p(3) 

    Q(1) = 1.0d-6
    a(1) = 0.5_dp
    p(:) = [100.0_dp, 100.0_dp, 0.0_dp]
    
    expected = 10.0_dp**-12.0_dp * 50.0_dp ! Q**1/a * ( (Rt*Re))/(Rt+Re) )**((1-a)/a)
    call Q2C(Q, a, p, value, ierr, errmsg) 

    call check(error, value(1), expected(1), thr=1d-16)
    if (allocated(error)) return
end subroutine


subroutine test_q2c_ntcd(error)
    implicit none
    type(error_type), allocatable, intent(out) :: error 

    integer(int32) :: ierr
    character(len=256), pointer :: errmsg
    
    real(dp) :: value(1), expected(1), Q(1), a(1), p(3)

    Q(1) = 1.0d-6
    a(1) = 0.5
    p(:) = [100.0_dp, 0.0_dp, 0.0_dp]

    expected = 1d-10 ! Q**1/a * R**((1-a)/a)
    call Q2C(Q, a, p, value, ierr, errmsg) 

    call check(error, value(1), expected(1), thr=1d-15)
    if (allocated(error)) return
end subroutine


end module
