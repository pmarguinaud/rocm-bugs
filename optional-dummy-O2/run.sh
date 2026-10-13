#!/bin/bash
#
# OPTIONAL assumed-shape dummy argument (present) + OpenMP target data, at -O2
# (found in ectrans trltog_mod/trgtol_mod: grid-point fields come back as zeros).
#
# S(N,X): ENTER DATA MAP(ALLOC:X); kernel X=1; TARGET UPDATE FROM(X); caller checks SUM(X).
#   -DOPT  : X is OPTIONAL
#   -DVIEW : device copy created as in ectrans ext_acc.F90 (MAP(ALLOC:) of an int32
#            pointer view of X, built with C_F_POINTER)
#
# Results on MI210 (gfx90a), 2026-10-13:
#   AFAR 24.3.0.multiarch -O2:  -DOPT         -> abort "Failure to copy data from device
#                                                to host. Pointers: host = 0x0"
#                               -DOPT -DVIEW  -> sum = 0, no error (wrong result)
#   -O0, or without -DOPT: correct. AFAR 22.3.0 to 23.2.1: correct.
#   AFAR 22.1.0/22.2.0 (and sometimes 7.1.1, AOMP 22.0-1): -DOPT abort as above.

. ../prolog.sh

set -x

# run both cases; fail if either fails
rc=0
for D in "-DOPT" "-DOPT -DVIEW"
do
  amdflang -cpp $D -g -O2 -fopenmp --offload-arch=gfx90a $LFLANG_RT_HOSTDEVICE test.F90 -o test.x || exit 1
  runIfpartitionOK MI210 --gres=gpu:1 ./test.x || rc=1
done
exit $rc
