! amdflang -O2 (gfx90a): OPTIONAL assumed-shape dummy (present) mishandled by OpenMP target
! data/update: TARGET UPDATE FROM(X) uses a null host address, or the result is lost.
! Expected output: "sum = 10000.0 ... OK"; exits with ERROR STOP 1 when wrong.
!   -DOPT    : the array is an OPTIONAL dummy argument
!   -DVIEW   : device memory created as "map(alloc:)" of an int32 view (c_f_pointer),
!              otherwise "map(alloc:)" of the array itself
MODULE M
USE ISO_C_BINDING
IMPLICIT NONE
CONTAINS
SUBROUTINE DEVICE_CREATE(P, NBYTES)
  TYPE(C_PTR), INTENT(IN) :: P
  INTEGER, INTENT(IN) :: NBYTES
  INTEGER(4), POINTER :: PP(:)
  CALL C_F_POINTER(P, PP, [NBYTES/4])
  !$OMP TARGET ENTER DATA MAP(ALLOC:PP)
END SUBROUTINE
SUBROUTINE S(N, X)
  INTEGER, INTENT(IN) :: N
#ifdef OPT
  REAL(8), OPTIONAL, INTENT(OUT), TARGET :: X(:,:)
#else
  REAL(8), INTENT(OUT), TARGET :: X(:,:)
#endif
  INTEGER :: I, J
#ifdef VIEW
  CALL DEVICE_CREATE(C_LOC(X), 8*SIZE(X))
#else
  !$OMP TARGET ENTER DATA MAP(ALLOC:X)
#endif
  !$OMP TARGET TEAMS DISTRIBUTE PARALLEL DO COLLAPSE(2)
  DO J=1,N
    DO I=1,N
      X(I,J) = 1.0_8
    ENDDO
  ENDDO
  !$OMP TARGET UPDATE FROM(X)
END SUBROUTINE
END MODULE
PROGRAM MINI
USE M
IMPLICIT NONE
INTEGER, PARAMETER :: N = 100
REAL(8), ALLOCATABLE :: Z(:,:)
ALLOCATE(Z(N,N)); Z = 0
CALL S(N, Z)
WRITE(*,'(A,F10.1,A,I0,A)') 'sum = ', SUM(Z), ' (expected ', N*N, ')  '//MERGE('OK   ','WRONG',SUM(Z)==N*N)
IF (SUM(Z) /= N*N) ERROR STOP 1
END PROGRAM
