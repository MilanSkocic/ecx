module testsuite__core
use testdrive, only : new_unittest, unittest_type, error_type, check
use ecx__common
use ecx__core
implicit none
private

public :: collect_suite_core

contains

subroutine collect_suite_core(testsuite)
!{{{
type(unittest_type), allocatable, intent(out) :: testsuite(:)
testsuite = [new_unittest('nm2eV', test_nm2eV), &
             new_unittest('eV2nm', test_eV2nm) &
             ]
end subroutine
!}}}

subroutine test_nm2eV(error)
!{{{
type(error_type), allocatable, intent(out) :: error 
real(dp) :: value, expected

value = nm2eV(1.0d0)
expected = 1239.84d0

call check(error, value*1d-3, expected*1d-3, thr=1d-5)
if (allocated(error)) return
end subroutine
!}}}

subroutine test_eV2nm(error)
!{{{
type(error_type), allocatable, intent(out) :: error 
real(dp) :: value, expected

value = eV2nm(1239.84d0)
expected = 1.0d0

call check(error, value, expected, thr=1d-5)
if (allocated(error)) return
end subroutine
end module
!}}}
