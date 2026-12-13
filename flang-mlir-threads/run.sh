#!/bin/bash
#
# amdflang starts one MLIR thread pool per compilation, sized to the number of
# hardware threads, and aborts when a thread cannot be created:
#
#   LLVM ERROR: pthread_create failed: Resource temporarily unavailable
#   ... llvm::StdThreadPool::grow(int)
#   ... mlir::verify / mlir::detail::OpToOpPassAdaptor::runOnOperationAsyncImpl
#   flang-24: error: unable to execute command: Aborted
#
# A parallel build (make -j 64) on a 128-core login node, where each user may
# own at most 4096 processes and threads (ulimit -u), runs 64 x ~100 threads
# and fails at random on large Fortran files. This was seen building IAL with
# AFAR 24.4.0 on Belenos (21 files failed in one build). The C/C++ compilers do
# not do this, and flang does not fall back to fewer threads when
# pthread_create fails.
#
# Here: a module with 200 procedures, compiled at -O1 with ulimit -u set to the
# number of threads the user already owns plus 32 (default), then with
# -mmlir --mlir-disable-threading (workaround).
#
# Results on Belenos login node (AMD EPYC, 128 hardware threads), 2026-12-13,
# AFAR 24.4.0 (flang 24.0.0git af5d6a9790939cc301486abeec5a51ee48f59c18):
#   default                         -> abort, "pthread_create failed" (needs 64-100 threads)
#   -mmlir --mlir-disable-threading -> OK
#
# AFAR 24.3.0 (flang 24.0.0git 3ba19712e9fbf709f6c93d33394211ed4eeec8a7): OK, even with
# 4 spare threads; it creates no compiler threads at all (4 clone calls for the
# driver, as 24.4.0 with --mlir-disable-threading). The option is accepted by
# 24.3.0 too: 24.4.0 enables MLIR multithreading by default, 24.3.0 did not.

. ../prolog.sh

set -x

{
  echo "MODULE M"
  echo "CONTAINS"
  for i in $(seq 1 200)
  do
    printf 'SUBROUTINE S%d (X)\nREAL :: X (:)\nX = X + %d.\nEND SUBROUTINE\n' $i $i
  done
  echo "END MODULE"
} > test.F90

nproc

rc=0

n=$(ps -L -u $(id -u) -o lwp= | wc -l)
( ulimit -u $((n+32)); amdflang -c -O1 test.F90 -o test.o ) || rc=1

n=$(ps -L -u $(id -u) -o lwp= | wc -l)
( ulimit -u $((n+32)); amdflang -c -O1 -mmlir --mlir-disable-threading test.F90 -o test.o ) || exit 2

exit $rc
