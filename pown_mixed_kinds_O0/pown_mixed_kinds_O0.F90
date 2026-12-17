SUBROUTINE POWN_MIXED_KINDS (P, K8, KREP)
! A real raised to an INTEGER(KIND=8) power, then to a default INTEGER power:
! both become calls to __ocml_pown_f64 in the device code, with an i64 and
! an i32 exponent.
INTEGER (KIND=8) :: K8
REAL (KIND=8) :: P
INTEGER :: KREP
IF (P ** K8 > 1._8) KREP = 1
IF (P ** 2 > 1._8) KREP = 2
END SUBROUTINE
