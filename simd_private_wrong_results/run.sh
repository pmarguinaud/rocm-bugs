#!/bin/bash

module purge
source /home/afar/modules/use.sh

module load afar/24.4.0
echo "afar 24.4"

flang -O2 -fopenmp --offload-arch=gfx942 01_simd_private_wrong_results.F90
echo "--- GPU"
./a.out
echo "--- CPU"
OMP_TARGET_OFFLOAD=DISABLED OMP_NUM_THREADS=1 ./a.out

module purge
module load afar/24.3.0
echo "afar 24.3"

flang -O2 -fopenmp --offload-arch=gfx942 01_simd_private_wrong_results.F90
echo "--- GPU"
./a.out
echo "--- CPU"
OMP_TARGET_OFFLOAD=DISABLED OMP_NUM_THREADS=1 ./a.out

module purge
module load afar/23.2.1.gfx94X
echo "afar 23.2"

flang -O2 -fopenmp --offload-arch=gfx942 01_simd_private_wrong_results.F90
echo "--- GPU"
./a.out
echo "--- CPU"
OMP_TARGET_OFFLOAD=DISABLED OMP_NUM_THREADS=1 ./a.out
