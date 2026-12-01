################################################################################
# Title: 4c-BDNN_IMPUTATIONS_FossilOnly.R
# Author: Lucas Buffan
# E-mail: lucas.l.buffan@gmail.com
# Description: Preprocess covariates that will be fed into BDNN + impute missing
#              for fossil taxa lacking trait values and repeat 10 times imputation
#              leaving apart Caribbean taxa.
################################################################################

library(tidyverse)
library(readxl)
library(extraDistr)
source("./R/useful/helper_functions.R")
source("~/PyRate/pyrate_utilities.r")

transf_features_tbl <- data.frame(Temperature = c(NA, NA),
                                  Andean_uplift = c(NA, NA),
                                  Sea_level = c(NA, NA),
                                  Self_diversity = c(NA, NA),
                                  Body_mass = c(NA, NA),
                                  Hypsodonty = c(NA, NA))

## Continuous correlates -------------------------------------------------------
### Regional South American temperature (Tardif et al. 2025) ###
temp <- read.table("./Data/MBD_predictors/SA_regional_temperatures_Tardif_2025.txt", header = T)
# Downscale to a 0.5My time step
selected_indices <- sapply(X = seq(0, 36, 0.5), FUN = select_closer, age_vect = temp$Time)
temp500k <- temp[selected_indices, c(1, 2)] # only retain MAT
temp500k$Time <- seq(0, 36, 0.5) # Harmonise time vector
colnames(temp500k) <- c("Time", "Temperature")
# Save mean and sd in tf table
mean_Temp <- mean(temp500k$Temperature, na.rm = T)
sd_Temp <- sd(temp500k$Temperature, na.rm = T)
transf_features_tbl$Temperature <- c(mean_Temp, sd_Temp)
# Scale
covar_scaled <- temp500k %>% mutate(Temperature = (Temperature - mean_Temp)/sd_Temp)

### Andean Uplift ###
upl <- read.table("./Data/MBD_predictors/2-Average_Andean_uplift_500ky_step.txt", header = T)
# Save moments
mean_upl <- mean(upl$elev, na.rm = T)
sd_upl <- sd(upl$elev, na.rm = T)
transf_features_tbl$Andean_uplift <- c(mean_upl, sd_upl)
# Scale
covar_scaled <- covar_scaled %>% mutate(Andean_uplift = (upl$elev - mean_upl)/sd_upl)

### Sea level ###
slv <- read.table("./Data/MBD_predictors/3-Sea_level_500ky_step.txt", header = T)
# Save moments
mean_slv <- mean(slv$Sea_level, na.rm = T)
sd_slv <- sd(slv$Sea_level, na.rm = T)
transf_features_tbl$Sea_level <- c(mean_slv, sd_slv)
# Scale
covar_scaled <- covar_scaled %>% mutate(Sea_level = (slv$Sea_level - mean_slv)/sd_slv)

### Self-diversity (specific) ###
SelfDiv <- read.table("./Results/RJMCMC/species/0-NewComb_CARRILLO2026/LTT/Chinchilloidea_sp_lvl_COMBINED_CARRILLO2026_occ_10_Grj_KEEP_se_est_ltt.txt",
                      header = T)
# Downscale so it matches the timescale (last 36 Myrs with a 0.5Myr step)
selected_div <- sapply(X = seq(0, 36, 0.5), FUN = select_closer, age_vect = SelfDiv$time)
SelfDiv_down <- SelfDiv[selected_div, ] %>% 
  select(time, diversity) %>% 
  mutate(time = sapply(time, FUN = round, digits = 1)) # the last time is 37.9, we'll approximate to 38
# Save the moments
mean_div <- mean(SelfDiv_down$diversity, na.rm = T)
sd_div <- sd(SelfDiv_down$diversity, na.rm = T)
transf_features_tbl$Self_diversity <- c(mean_div, sd_div)  
# Scale
covar_scaled <- covar_scaled %>% mutate(Self_diversity = (SelfDiv_down$diversity - mean_div)/sd_div)

### Save time-continuous correlate table ###
for(i in 1:10){
  write.table.lucas(covar_scaled, paste0("./Results/BDNN/BDNN_imputation_NoCar-NewComb-4BM/Features/Replicate_", i, 
                                         "/Continuous_correlates.txt"))
}


## Species-specific traits -----------------------------------------------------
### Tropicality ###
categorical_traits <- read.table("./Results/BDNN/BDNN_imputation_NoCar-NewComb/Features/Replicate_1/Categorical_traits_Replicate_1.txt",
                                 header = T)
categorical_traits <- categorical_traits |> select(Species, Tropical, Extratropical)

### Other traits ###
BM <- read_xlsx("./Data/Traits/Species_Lists/Chinchilloidea_BodyMass_SpeciesList.xlsx")
BM <- BM %>% filter(name %in% categorical_traits$Species)
BM$`BodyMass category` <- as.numeric(BM$`BodyMass category`)
na_BM <- which(is.na(BM$`BodyMass category`)) # taxa with missing body mass estimate

# Reclassify BM categories : from six to four (merge 1&2 and 5&6)
BM$`BodyMass category` <- sapply(X = BM$`BodyMass category`,
                                 FUN = function(x){
                                   if(is.na(x) == F){
                                     if(x %in% c(1,2)){return(1)}
                                     else if(x == 3){return(2)}
                                     else if(x == 4){return(3)}
                                     else if(x %in% c(5,6)){return(4)}
                                   }
                                   else{return(x)}
                                 })

hypso <- read_xlsx("./Data/Traits/Species_Lists/Chinchilloidea_Hypsodonty_SpeciesList.xlsx")
hypso <- hypso %>% filter(name %in% categorical_traits$Species)
hypso$Hypsodonty_category <- as.numeric(hypso$Hypsodonty_category)
na_HI <- which(is.na(hypso$Hypsodonty_category)) # taxa with missing body mass estimate

for(i in 1:10){
  ### Body Mass ###
  # Impute missing data: randomly sample within c(3,4,5)
  BM$`BodyMass category`[na_BM] <- 
    extraDistr::rdunif(n = length(na_BM), min = 3, max = 5)
  # Save the median
  median_bm_class <- median(BM$`BodyMass category`, na.rm = T)
  transf_features_tbl$Body_mass <- c(median_bm_class, 1) # sd = 1 as discrete categories
  #Scale
  BM <- BM %>% mutate(BM_class_scld = (`BodyMass category` - median_bm_class))
  # Store BM cat
  categorical_traits <- categorical_traits %>% 
    mutate(Body_mass = sapply(X = categorical_traits$Species,
                              FUN = function(x){return(BM$BM_class_scld[which(BM$name == x)])}
    )
    )
  
  ### Hypsodonty Index
  # Impute missing data: sample in a Bernoulli with p=0.4 (either HI = 3 or HI = 4), introducing a light bias towards euhypsodonty
  #   as we believe it to be more likely given our data
  hypso$Hypsodonty_category[na_HI] <- 
    sapply(X = 1:length(na_HI),
           FUN = function(x){
             r <- runif(1)
             vect <- sapply(X = r, FUN = function(a){ifelse(a<=0.4, 2, 3)})
             return(vect)
           }
    )
  # Save the median
  med_hyp <- median(hypso$Hypsodonty_category, na.rm = T)
  transf_features_tbl$Hypsodonty <- c(med_hyp, 1)
  # Scale
  hypso <- hypso %>% mutate(Hypsodonty_category_scld = (Hypsodonty_category - med_hyp))
  
  # Store HI
  categorical_traits <- categorical_traits %>% 
    mutate(Hypsodonty = unlist(sapply(X = Species,
                                      FUN = function(x){
                                        return(hypso$Hypsodonty_category_scld[which(hypso$name == x)])
                                      }
    ))
    )
  
  ### Save species-specific categorical traits as well as transform feature table ###
  write.table.lucas(categorical_traits, paste0("./Results/BDNN/BDNN_imputation_NoCar-NewComb-4BM/Features/Replicate_", i,
                                               "/Categorical_traits_Replicate_", i, ".txt"))
  write.table.lucas(transf_features_tbl, paste0("./Results/BDNN/BDNN_imputation_NoCar-NewComb-4BM/Features/Replicate_", i,
                                                "/Backscale_Replicate_", i, ".txt"))
  
 }

