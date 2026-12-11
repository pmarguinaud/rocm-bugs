! Reproducer - AFAR flang 24.4.0 and 24.3.0 on MI300X (gfx942): wrong results (correct with AFAR 23.2.1).
! Not run on MI210 (gfx90a).
! Generic-mode kernel: TARGET TEAMS DISTRIBUTE + inner PARALLEL DO SIMD with an explicit PRIVATE(J) on its
! loop variable, writing to assumed-shape dummy arrays. With 24.x the FIRST store of the loop body is
! complete, but every later store (B here, or any local array) is done only for the LAST iteration J=N
! of each team. Correct when SIMD is removed, or PRIVATE(J) is removed, or A is explicit-shape A(N,NB).
! Build and run: flang -O2 -fopenmp --offload-arch=gfx942 01_simd_private_wrong_results.F90 && ./a.out
! Also wrong on the CPU, even with one thread: OMP_TARGET_OFFLOAD=DISABLED OMP_NUM_THREADS=1 ./a.out
MODULE M
CONTAINS
SUBROUTINE INIT(A, B, N, NB)
  INTEGER, INTENT(IN)  :: N, NB
  INTEGER, INTENT(OUT) :: A(:, :), B(:, :)
  INTEGER :: JB, J
  !$OMP TARGET TEAMS DISTRIBUTE MAP(FROM: A, B)
  DO JB = 1, NB
    !$OMP PARALLEL DO SIMD PRIVATE(J)
    DO J = 1, N
      A(J, JB) = J
      B(J, JB) = J
    ENDDO
  ENDDO
END SUBROUTINE
END MODULE

PROGRAM REPRO
  USE M
  INTEGER, PARAMETER :: N = 32, NB = 100
  INTEGER :: A(N, NB), B(N, NB), REF(N, NB), J
  A = -1; B = -1
  REF = SPREAD([(J, J = 1, N)], 2, NB)
  CALL INIT(A, B, N, NB)
  PRINT '(A,I5,A,I5)', ' A correct:', COUNT(A == REF), ' of', N * NB
  PRINT '(A,I5,A,I5)', ' B correct:', COUNT(B == REF), ' of', N * NB
  PRINT '(A,32I3)',    ' B(:,1)   =', B(:, 1)
  IF (ALL(A == REF) .AND. ALL(B == REF)) THEN
    PRINT *, 'PASS'
  ELSE
    PRINT *, 'FAIL'
  ENDIF
END PROGRAM
