################################################################################
# Name: 1b-Combine_extant_fossils.R
# Author: Lucas Buffan
# E-mail: lucas.l.buffan@gmail.com
# Description: Combine simulated occurrences for extant taxa generated in 
#              `2a-Extant_sampling.R` with occurrence sampled from our fossil 
#              record (`1-PyRate_inputs.R`).
################################################################################

source("~/PyRate/pyrate_utilities.r")
source("./R/useful/helper_functions.R")

library(readxl)

# Fossil occurrence table
fossilOcc <- read.table("./Data/PyRate_inputs/Species/Chinchilloidea_sp_lvl_occ_FossilOnly.txt",
                        header = T)
# Names of Caribbean taxa
caribbea <- c("Amblyrhiza_inundata", "Elasmodontomys_obliquus",
              "Quemisia_gravis", "Clidomys_osborni", "Borikenomys_praecursor")

for(phylo in c("CARRILLO2026", "UPHAM2019")){
  ## Occurrences tables --------------------------------------------------------
  extantOcc <- read.table(paste0("./Data/PyRate_inputs/Species/Combined/", phylo, 
                                 "/Chinchilloidea_sp_lvl_Extant_", phylo,
                                 "_simulated_occ.txt"), header = T)
  ## Merge ---------------------------------------------------------------------
  combined <- rbind.data.frame(fossilOcc, extantOcc)
  combined <- combined |> dplyr::arrange(Species)
  ## Save & extract ages -------------------------------------------------------
  write.table.lucas(combined, 
                    paste0("./Data/PyRate_inputs/Species/Combined/", phylo, 
                           "/Chinchilloidea_sp_lvl_Combined_", phylo, "_occ.txt"))
  extract.ages(file = paste0("./Data/PyRate_inputs/Species/Combined/", phylo, 
                             "/Chinchilloidea_sp_lvl_Combined_", phylo, "_occ.txt"),
               replicates = 20)
  ## Same without Caribbean taxa -----------------------------------------------
  write.table.lucas(combined |> dplyr::filter(Species %in% caribbea == F), 
                    paste0("./Data/PyRate_inputs/Species/Combined/", phylo, 
                           "/Chinchilloidea_sp_lvl_Combined_NoCar_", phylo, "_occ.txt"))
  extract.ages(file = paste0("./Data/PyRate_inputs/Species/Combined/", phylo, 
                             "/Chinchilloidea_sp_lvl_Combined_NoCar_", phylo, "_occ.txt"),
               replicates = 20)
  
}


## Genus-level database --------------------------------------------------------
occdb <- read_xlsx("./Data/OccDB_cleaned/ChinchilloideaOccurrences_cleaned.xlsx")

chinchi_gen <- occdb %>%
  select(genus, gen_lvl_status, min_ma, max_ma) %>%
  rename(Species = "genus", Status = "gen_lvl_status", min_age = "min_ma", max_age = "max_ma")

# Remove occurrences assigned to open nomenclature elements
true_gen <- sapply(X = chinchi_gen$Species,
                   FUN = open_checkR)
chinchi_gen <- chinchi_gen[true_gen, ]

# Add extant genera (from Carrillo et al. 2026)
extant_chinchi <- read.table("./Data/PyRate_inputs/Species/Combined/CARRILLO2026/Chinchilloidea_sp_lvl_Extant_CARRILLO2026_simulated_occ.txt",
                             header = T)

extant_gen <- extant_chinchi %>% 
  mutate(Species = sapply(X = Species,
                          FUN = function(x){strsplit(x, "_")[[1]][1]}))
chinchi_gen <- rbind(chinchi_gen, extant_gen)

write.table.lucas(chinchi_gen, "./Data/PyRate_inputs/Genus/Chinchilloidea_gen_lvl_Combined_CARRILLO2026_occ.txt")
extract.ages(file = "./Data/PyRate_inputs/Genus/Chinchilloidea_gen_lvl_Combined_CARRILLO2026_occ.txt", replicates = 10)
