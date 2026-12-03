#!/bin/bash

#echo "python3 ~/PyRate/PyRateMBD.py -d ../../MBD_scaled_hsp0/*se_est.txt -var ../../MBD_predictors_scaled/ -hsp 0 -j \$1 -n 5000000 -s 5000" > tmp_script_MBD.sh
#parallel -j 20 bash tmp_script_MBD.sh ::: {0..19}

#echo "python3 ~/PyRate/PyRateMBD.py -d ../../MBD_scaled_hsp0_rmdd/*se_est.txt -var ../../MBD_predictors_scaled/ -hsp 0 -rmDD 1 -j \$1 -n 5000000 -s 5000" > tmp_script_MBD.sh
#parallel -j 20 bash tmp_script_MBD.sh ::: {0..19}

#echo "python3 ~/PyRate/PyRateMBD.py -d ../../MBD_scaled_unphased_hsp0/*se_est.txt -var ../../MBD_predictors_scaled_unphased/ -hsp 0 -j \$1 -n 5000000 -s 5000" > tmp_script_MBD.sh
#parallel -j 20 bash tmp_script_MBD.sh ::: {0..19}

#echo "python3 ~/PyRate/PyRateMBD.py -d ../../MBD_scaled_unphased/*se_est.txt -var ../../MBD_predictors_scaled_unphased/ -j \$1 -n 5000000 -s 5000" > tmp_script_MBD.sh
#parallel -j 20 bash tmp_script_MBD.sh ::: {0..19}

## NEW COMB ##
echo "python3 ~/PyRate/PyRateMBD.py -d ../../Results/MBD/MBD_scaled_hsp0-NewComb/*se_est.txt -var ../../Data/MBD_predictors_Scaled_for_plot/ -hsp 0 -j \$1 -n 5000000 -s 5000" > tmp_script_MBD.sh
parallel -j 20 bash tmp_script_MBD.sh ::: {0..19}

rm tmp_script_MBD.sh
