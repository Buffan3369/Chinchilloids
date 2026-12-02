################################################################################
# Name: 2a-Extant_sampling.R
# Author: Lucas Buffan
# E-mail: lucas.l.buffan@gmail.com
# Description: Simulate occurrences of extant species with little to no fossil 
#              record using divergence times from extant caviomorph phylogeny
#              (https://vertlife.org/).
################################################################################

library(SpeciesAge)
library(tidyverse)
library(treeio)
library(ape)
source("~/Documents/GitHub/CorsaiR/R/1-extract_param_from_PyRate_outputs.R")
source("./R/useful/helper_functions.R")
source("./R/useful/Poisson_sampling.R")

## 0. Preprocessing ------------------------------------------------------------

# Extract lambda and mu from PyRate analysis of fossil-only species
# --> Average diversification rate prior 6 Ma (when we detect our shift)
rtt_tbl <- extract_rtt(path = "./Results/RJMCMC/species/7-FossilOnly/combined_logs/RTT_plots.r",
                       ana = "RJMCMC")
lambda <- mean(rtt_tbl$sp_rate[which(rtt_tbl$time > 6 & rtt_tbl$time < 30 )])
mu <- mean(rtt_tbl$ex_rate[which(rtt_tbl$time > 6 & rtt_tbl$time < 30 )])

# Preservation rate table (PyRate fossil-only analysis)
meanQ_tbl <- read.table("./Results/RJMCMC/species/7-FossilOnly/Q_SHIFTS/Parsed_Q_rates.txt",
                        header = T)
q_distribs <- combine_q_distribs(MCMC_path = "./Results/RJMCMC/species/7-FossilOnly/pyrate_mcmc_logs/")

for(phylo in c("CARRILLO2026", "UPHAM2019")){
  # Adjust sampling fractions
  rho <- ifelse(phylo == "CARRILLO2026", 6/8, 1)
  # 95% HPD interval for phylogenetic ages
  tbl_path <- paste0("./Data/supp_tbl/95pct_HPD_tbl-", phylo, ".txt")
  df_hpd <- read.table(tbl_path, header = T)
  t_df <- data.frame(t(df_hpd))
  colnames(t_df) <- c("min_HPD", "max_HPD")
  t_df$species_name <- row.names(t_df)
  
  outfile <- data.frame(Species = NA, Status = NA, min_age = NA, max_age = NA)

  for(sp in t_df$species_name){
    ## 1. Sampling a divergence time from phylogeny (v_sp) -------------------------
    # The 95% HPD will be approximated to a N(m, sigma²)
    min_HPD_sp <- t_df$min_HPD[which(t_df$species_name == sp)]
    max_HPD_sp <- t_df$max_HPD[which(t_df$species_name == sp)]
    m <- (max_HPD_sp + min_HPD_sp)/2
    sigma <- sqrt((max_HPD_sp - mu)/1.96) # = sqrt((max_HPD_sp - min_HPD_sp)/2*1.96)
    v_sp <- rnorm(n = 1, mean = mu, sd = sigma)
    # Avoid sampling a negative v_sp
    while(v_sp < 0){
      v_sp <- rnorm(n = 1, mean = mu, sd = sigma)
    }
    
    ## 2. Estimate time of speciation of sp (from Calderón del Cid et al. 2024) ----
    s_sp <- meanAge(v = v_sp,
                    lambda = lambda, 
                    mu = mu,
                    rho = rho)
    
    ## 3. Occurrence sampling following a Poisson Process with piecewise-constant intensity -------
    events_sp <- time_varying_sampling(s_sp = s_sp,
                                       meanQ_tbl = meanQ_tbl,
                                       q_distribs = q_distribs)
    ## 4. Store --------------------------------------------------------------------
    outfile <- outfile |> add_row(Species = rep(sp, length(events_sp)),
                                  Status = rep("extant", length(events_sp)),
                                  min_age = events_sp, max_age = events_sp)
  }
  outfile <- outfile[2:nrow(outfile),] # remove initialising NA-row
  # Save it
  write.table.lucas(outfile, 
                    paste0("./Data/PyRate_inputs/Species/Combined/", phylo, 
                           "/Chinchilloidea_sp_lvl_Extant_", phylo, "_simulated_occ.txt"))
}

