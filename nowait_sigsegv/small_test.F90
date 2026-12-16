! Reproducer - AFAR flang 24.4.0, 24.3.0 and 23.2.1 on MI300A (gfx942): SIGSEGV in targetDataMapper.
! TARGET NOWAIT and TEAMS DISTRIBUTE PARALLEL DO are on two lines because 24.4.0 refuses NOWAIT on the combined
! directive (see ../nowait_combined_refused).
! Needs all of: NOWAIT, a mapped structure with an allocatable component, and an array size known only at run
! time (A(N)). Correct without NOWAIT, or with a fixed-size component, or with constant bounds (A(100)).
!
! Cause seen in the host LLVM IR (flang -S -emit-llvm --offload-host-only): the target task stores the offload
! arrays in the order base pointers, pointers, MAPPERS, SIZES, but the outlined task function receives them as
! base pointers, pointers, SIZES, MAPPERS. The runtime then calls the size of A as a mapper function.
! The crash address is the size of A in bytes: N=100 0x320 (800), N=150 0x4b0 (1200), N=1000 0x1f40 (8000):
!   gdb -batch -ex run -ex 'p/d $rip' ./small_test.x
MODULE G
TYPE T
  INTEGER :: N
  REAL(8), ALLOCATABLE :: ARR(:)
END TYPE
CONTAINS
SUBROUTINE KER(YD, A, N)
  INTEGER, INTENT(IN) :: N
  TYPE(T), INTENT(INOUT) :: YD
  REAL(8), INTENT(INOUT) :: A(N)
  INTEGER :: K
  !$OMP TARGET NOWAIT MAP(TOFROM: A, YD)
  !$OMP TEAMS DISTRIBUTE PARALLEL DO
  DO K = 1, N
    A(K) = A(K) + YD%N
  ENDDO
  !$OMP END TARGET
  !$OMP TASKWAIT
END SUBROUTINE
END MODULE

PROGRAM SMALL_TEST
  USE G
  INTEGER, PARAMETER :: N = 100
  TYPE(T) :: YD
  REAL(8) :: A(N)
  YD%N = 100
  ALLOCATE(YD%ARR(10)); YD%ARR = 2
  A = 1
  CALL KER(YD, A, N)
  IF (ALL(A == 101)) THEN
    PRINT *, 'PASS'
  ELSE
    PRINT *, 'FAIL'
  ENDIF
END PROGRAM
