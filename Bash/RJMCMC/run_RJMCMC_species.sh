#!/bin/bash

## RJMCMC analyses at the species level
#echo "python3 ~/PyRate/PyRate.py ../RJMCMC/species/1-Full/*_PyRate.py -qShift ../geological_stages.txt -pL 1.1 0 -pM 1.1 0 -pP 2 0 -mG -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
#/usr/local/bin/parallel -j 20 bash tmp_script_species.sh ::: {1..20}

## Singleton
# echo "python3 ~/PyRate/PyRate.py ../RJMCMC/species/2-Singleton/*_PyRate.py -qShift ../geological_stages.txt -pL 1.1 0 -pM 1.1 0 -pP 2 0 -singleton 1 -mG -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
# /usr/local/bin/parallel -j 20 bash tmp_script_species.sh ::: {1..20}

# Without Pleistocene Caribbean taxa (sensitivity)
#echo "python3 ~/PyRate/PyRate.py ../RJMCMC/species/3-NoCaribbea/3-Chinchilloidea_sp_lvl_NoCar_PyRate.py -qShift ../geological_stages.txt -pL 1.1 0 -pM 1.1 0 -pP 2 0 -mG -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
#/usr/local/bin/parallel -j 20 bash tmp_script_species.sh ::: {1..20}

################
### Supp Ana ###
################

# Singleton (New Comb)

echo "python3 ~/PyRate/PyRate.py ../../Results/RJMCMC/species/2-Singleton-NewComb/*_PyRate.py -qShift ../../Data/time_bins/geological_stages.txt -pL 1.1 0 -pM 1.1 0 -pP 2 0 -singleton 1 -mG -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
/usr/local/bin/parallel -j 10 bash tmp_script_species.sh ::: {1..10}

## No Car / No Fos
#echo "python3 ~/PyRate/PyRate.py -d ../../Results/RJMCMC/species/3b-NoCar-Noextant/*se_est.txt -pL 1.1 0 -pM 1.1 0 -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
#/usr/local/bin/parallel -j 10 bash tmp_script_species.sh ::: {1..10}

## Tropical
# echo "python3 ~/PyRate/PyRate.py -d ../../Results/RJMCMC/species/4-Tropical-NewComb/*se_est.txt -pL 1.1 0 -pM 1.1 0 -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
# /usr/local/bin/parallel -j 10 bash tmp_script_species.sh ::: {1..10}

## Extratropical
# echo "python3 ~/PyRate/PyRate.py -d ../../Results/RJMCMC/species/5-Extratropical-NewComb/*se_est.txt -pL 1.1 0 -pM 1.1 0 -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
# /usr/local/bin/parallel -j 10 bash tmp_script_species.sh ::: {1..10}

## Singleton
# echo "python3 ~/PyRate/PyRate.py ../RJMCMC/species/2-Singleton/*_PyRate.py -qShift ../geological_stages.txt -pL 1.1 0 -pM 1.1 0 -pP 2 0 -singleton 1 -mG -j \$1 -n 10000000 -s 10000" > tmp_script_species.sh
# /usr/local/bin/parallel -j 20 bash tmp_script_species.sh ::: {1..20}

rm tmp_script_species.sh
