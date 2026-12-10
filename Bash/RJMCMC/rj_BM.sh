#!/bin/bash

## BM cat
for cat in XS S M L XL XXL
do
    echo "python3 ~/PyRate/PyRate.py -d ../../Results/RJMCMC/species/6-BM_Categories-NewComb/$cat/*se_est.txt -pL 1.1 0 -pM 1.1 0 -j \$1 -n 10000000 -s 10000" > tmp_script_BM.sh
    /usr/local/bin/parallel -j 10 bash tmp_script_BM.sh ::: {1..10}
done
