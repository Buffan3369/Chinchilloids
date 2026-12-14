#!/bin/bash

#########################################################
## ------------------ Species-level ------------------ ##
#########################################################

# Standard analyses
# for pth in 0-NewComb_CARRILLO2026 0-NewComb_UPHAM2019 1-Full 2-Singleton 2-Singleton-NewComb 3-NoCaribbea 7-FossilOnly 8-Biased_extant
# do
#     python ~/Documents/GitHub/CorsaiR/Python/assess_run_convergence.py -dir ../../Results/RJMCMC/species/$pth/pyrate_mcmc_logs
#     Rscript ~/Documents/GitHub/CorsaiR/R/plot_ess.r ../../Results/RJMCMC/species/$pth/pyrate_mcmc_logs/ESS_summary.txt ../../Results/RJMCMC/species/$pth/pyrate_mcmc_logs/ESS_plot.png
# done

# Sup ana
for pth in 4-Tropical-NewComb 5-Extratropical-NewComb
do
    python ~/Documents/GitHub/CorsaiR/Python/assess_run_convergence.py -dir ../../Results/RJMCMC/species/$pth/pyrate_mcmc_logs
    Rscript ~/Documents/GitHub/CorsaiR/R/plot_ess.r ../../Results/RJMCMC/species/$pth/pyrate_mcmc_logs/ESS_summary.txt ../../Results/RJMCMC/species/$pth/pyrate_mcmc_logs/ESS_plot.png
done

for pth in XS S M L XL XXL
do
    python ~/Documents/GitHub/CorsaiR/Python/assess_run_convergence.py -dir ../../Results/RJMCMC/species/6-BM_Categories-NewComb/$pth/pyrate_mcmc_logs
    Rscript ~/Documents/GitHub/CorsaiR/R/plot_ess.r ../../Results/RJMCMC/species/6-BM_Categories-NewComb/$pth/pyrate_mcmc_logs/ESS_summary.txt ../../Results/RJMCMC/species/6-BM_Categories-NewComb/$pth/pyrate_mcmc_logs/ESS_plot.png
done

#######################################################
## ------------------ Genus-level ------------------ ##
#######################################################

# for pth in 1-Full 2-Singleton 3-Spatially_scaled 4-NoIndet
# do
#     python ~/Documents/GitHub/CorsaiR/Python/assess_run_convergence.py -dir ../../Results/RJMCMC/genus/$pth/pyrate_mcmc_logs
#     Rscript ~/Documents/GitHub/CorsaiR/R/plot_ess.r ../../Results/RJMCMC/genus/$pth/pyrate_mcmc_logs/ESS_summary.txt ../../Results/RJMCMC/genus/$pth/pyrate_mcmc_logs/ESS_plot.png
# done


