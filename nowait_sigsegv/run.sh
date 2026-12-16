#!/bin/bash
# MI300A / MI300X (gfx942). Expected: segmentation fault (exit 139) with the three compilers.

module purge
source /home/afar/modules/use.sh

for m in afar/24.4.0 afar/24.3.0 afar/23.2.1.gfx94X
do
  module purge
  module load $m
  echo "=== $m"
  flang -O2 -fopenmp --offload-arch=gfx942 small_test.F90 -o small_test.x
  ./small_test.x
  echo "exit $?"
done
