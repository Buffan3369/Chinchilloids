################################################################################
# Title: extract_shap_dlik.R
# Author: Lucas Buffan
# E-mail: lucas.l.buffan@gmail.com
# Description: Extract SHAP and delta likelihood values from the 10 BDNN 
#              replicates.
################################################################################

get_bdnn_metric <- function(metric=c("shap", "delta_lik"),
                            feature, 
                            rate=c("sp", "ex"),
                            nreplicates=10){
  mtr <- c()  # metric value across replicates
  for(i in 1:nreplicates){
    pth <- paste0("./Results/BDNN/BDNN_imputation_NoCar-NewComb/Input/Replicate_", i,
                  "/combined_logs/combined_10KEEP_", rate, "_predictor_influence.csv")
    predimp_tbl <- read.csv(pth)
    mtr <- c(mtr, predimp_tbl[which(predimp_tbl[, "feature1"] == feature), metric][1])
  }
  return(mtr)
}

get_bdnn_metric(metric = "shap", feature = "Body_mass", rate = "ex")
get_bdnn_metric(metric = "shap", feature = "Andean_uplift", rate = "ex")

featurelist <- c("Andean_uplift", "Body_mass", "Hypsodonty", "Tropicality", "Sea_level", "Temperature", "time")
shap_table_ex <- data.frame(feature = featurelist,
                            mean_shap = sapply(X = featurelist,
                                               FUN = function(x){
                                                 metric <- get_bdnn_metric(metric = "shap",
                                                                           feature = x,
                                                                           rate = "ex")
                                                 return(mean(metric))
                                               }),
                            max_shap = sapply(X = featurelist,
                                               FUN = function(x){
                                                 metric <- get_bdnn_metric(metric = "shap",
                                                                           feature = x,
                                                                           rate = "ex")
                                                 return(max(metric))
                                               }),
                            min_shap = sapply(X = featurelist,
                                               FUN = function(x){
                                                 metric <- get_bdnn_metric(metric = "shap",
                                                                           feature = x,
                                                                           rate = "ex")
                                                 return(min(metric))
                                               }))

dlik_table_ex <- data.frame(feature = featurelist,
                            mean_shap = sapply(X = featurelist,
                                               FUN = function(x){
                                                 metric <- get_bdnn_metric(metric = "delta_lik",
                                                                           feature = x,
                                                                           rate = "ex")
                                                 return(mean(metric))
                                               }),
                            max_delta_lik = sapply(X = featurelist,
                                              FUN = function(x){
                                                metric <- get_bdnn_metric(metric = "delta_lik",
                                                                          feature = x,
                                                                          rate = "ex")
                                                return(max(metric))
                                              }),
                            min_delta_lik = sapply(X = featurelist,
                                              FUN = function(x){
                                                metric <- get_bdnn_metric(metric = "delta_lik",
                                                                          feature = x,
                                                                          rate = "ex")
                                                return(min(metric))
                                              }))
