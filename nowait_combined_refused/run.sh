#!/bin/bash
# Expected: compile error with 24.4.0 (default options), PASS in the three other cases.

module purge
source /home/afar/modules/use.sh

run () {
  rm -f nowait_combined_refused.x
  flang -O2 -fopenmp "$@" --offload-arch=gfx942 nowait_combined_refused.F90 -o nowait_combined_refused.x && ./nowait_combined_refused.x
}

for m in afar/24.4.0 afar/24.3.0 afar/23.2.1.gfx94X
do
  module purge
  module load $m
  echo "=== $m"
  run
  if [ $m = afar/24.4.0 ]
  then
    echo "=== $m -fopenmp-version=60"
    run -fopenmp-version=60
  fi
done
