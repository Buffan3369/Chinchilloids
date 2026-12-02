################################################################################
# Name: 2b-Combine_extant_fossils.R
# Author: Lucas Buffan
# E-mail: lucas.l.buffan@gmail.com
# Description: Combine simulated occurrences for extant taxa generated in 
#              `2a-Extant_sampling.R` with occurrence sampled from our fossil 
#              record (`1-PyRate_inputs.R`).
################################################################################

source("~/PyRate/pyrate_utilities.r")
source("./R/useful/helper_functions.R")

# Fossil occurrence table
fossilOcc <- read.table("./Data/PyRate_inputs/Species/2-Chinchilloidea_sp_lvl_occ_FossilOnly.txt",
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
