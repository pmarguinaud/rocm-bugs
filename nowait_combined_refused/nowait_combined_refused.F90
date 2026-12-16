! Reproducer - AFAR flang 24.4.0: valid directive refused at compile time (accepted by 24.3.0 and 23.2.1):
!   error: This compound directive does not allow NOWAIT clause
! 24.4.0 accepts it only with -fopenmp-version=60; its default is OpenMP 5.2.
! OpenMP 5.2, section 17.2: "The effect of the nowait clause is as if it is applied to the outermost leaf construct
! that permits it", here TARGET. Section 17.4 forbids NOWAIT only when the first directive name is PARALLEL.
! The OpenMP Examples documents (4.5 to 6.0) use the same directive: devices/sources/async_target.3.f90.
PROGRAM NOWAIT_COMBINED_REFUSED
  REAL(8) :: A(100)
  INTEGER :: K
  A = 1
  !$OMP TARGET TEAMS DISTRIBUTE PARALLEL DO NOWAIT
  DO K = 1, 100
    A(K) = A(K) + 100
  ENDDO
  !$OMP TASKWAIT
  IF (ALL(A == 101)) THEN
    PRINT *, 'PASS'
  ELSE
    PRINT *, 'FAIL'
  ENDIF
END PROGRAM
