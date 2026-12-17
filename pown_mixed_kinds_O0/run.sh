#!/bin/bash
#
# With -fopenmp --offload-arch=gfx942 and no optimization (-O0, or no -O
# option), flang fails on a file that raises reals to an INTEGER(KIND=8) power
# and to a default INTEGER power:
#
#   loc("pown_mixed_kinds_O0.F90":9:1): error: 'llvm.call' op operand type mismatch:
#     expected operand type 'i64', but provided 'i32' for operand number 1
#   error: Lowering to LLVM IR failed
#
# Both exponentiations are lowered to __ocml_pown_f64 in the device code. The
# first one declares it as f64 (f64, i64); the second one calls it with an i32.
# The order of the two statements does not matter, and REAL(KIND=4)
# (__ocml_pown_f32) fails too. Only the device compilation fails
# (--offload-host-only is OK); -O1 and above are OK. No OpenMP target region
# is needed: the subroutine is plain host code.
#
# Seen building IAL (ifsaux/lfifa/src/fa/api/facadi.F90, lines 136 and 223:
# 10._JPDBLR**FA%NCODGRI(14) and PCLOPO**2) without -O.
#
# Results on muncl01, 2026-12-17:
#   afar/24.4.0 (flang af5d6a97)         -O0 -> error, -O1 -> OK
#   afar/24.3.0 (flang 3ba19712)         -O0 -> error, -O1 -> OK
#   afar/23.2.1.gfx94X (flang 35849413)  -O0 -> OK,    -O1 -> OK

module purge
source /home/afar/modules/use.sh

for m in afar/24.4.0 afar/24.3.0 afar/23.2.1.gfx94X
do
  module purge
  module load $m
  for o in -O0 -O1
  do
    echo "=== $m $o"
    flang $o -fopenmp --offload-arch=gfx942 -c pown_mixed_kinds_O0.F90 -o pown_mixed_kinds_O0.o && echo PASS
  done
done
