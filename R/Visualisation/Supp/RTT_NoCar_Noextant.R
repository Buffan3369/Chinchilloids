################################################################################
# Name: RTT_NoCar_Noextant.R
# Author: Lucas Buffan (Lucas.L.Buffan@gmail.com)
# Aim: Plot RTT & Freq rate shift plot without Caribbean and extant taxa
################################################################################

library(ggpubr)

source("~/Documents/GitHub/CorsaiR/R/1-extract_param_from_PyRate_outputs.R")
source("~/Documents/GitHub/CorsaiR/R/2-plotting_facilities.R")
source("./R/useful/load_GTS.R")
source("./R/useful/helper_functions.R")

# Load input tables
rtt_tbl <- extract_rtt(path = "./Results/RJMCMC/species/3b-NoCar-Noextant/combined_logs/RTT_plots.r", 
                       ana = "RJMCMC")
frs <- extract_histo_tbl(path = "./Results/RJMCMC/species/3b-NoCar-Noextant/combined_logs/RTT_plots.r")

# Work on GTS
gsc1$abbr[which(gsc1$name == "Oligocene")] <- "Oligocene"
gsc1$abbr[which(gsc1$name == "Miocene")] <- "Miocene"
gsc1$max_age[nrow(gsc1)] <- max(rtt_tbl$time)
gsc1$abbr[nrow(gsc1)] <- ""
gsc4 <- gsc4[-c(nrow(gsc4)),]
gsc4$max_age[nrow(gsc4)] <- max(rtt_tbl$time)

# RTT plot
rtt.plot <- rtt_plot(rtt_tbl, type = "SpEx",
                     restrict_y = T,
                     restrict_thr = 2.2,
                     stage_x_breaks = F, 
                     manual_x_breaks = seq(0, 30, 5),
                     display_OliNeo = T,
                     lwd = 0.3,
                     y_limits = c(0, 2.2),
                     y_breaks = seq(0, 2, 0.4),
                     y_lab = "Rate",
                     several_gts = TRUE,
                     geoscale = gsc1,
                     geoscale2 = gsc4,
                     geoscale_height = unit(0.5, "line"),
                     abbr = list(TRUE, TRUE),
                     axes.labelsize = 10,
                     ticks.labelsize = 6,
                     ticks.lwd = 0.25,
                     geoscale_labelsize = list(1, 2),
                     geoscale_lwd = 0.1,
                     panel_border_lwd = 0.1)
ggsave("./Figures/Supp/RTT_NoCar_Noextant_rjMCMC.pdf", plot = rtt.plot,
       height = 120, width = 120, units = "mm")

# Freq rate shift plot
frs.plot <- freq_rate_shift(data = frs[[1]],
                            bf2 = frs[[2]],
                            bf6 = frs[[3]],
                            x_annots = 25,
                            y_annot_bf2 = frs[[2]]+0.01,
                            y_annot_bf6 = frs[[3]]+0.01,
                            y_lab_sp = "Freq. of rate shift",
                            y_lab_ex = NULL,
                            main = c("Speciation Rate", "Extinction Rate"),
                            x_breaks = seq(30, 5, -5),
                            x_limits = c(34, 0),
                            axis_labsize = 7.5,
                            tick_labsize = 5,
                            plot_titlesize = 10,
                            bf_labsize = 1.5,
                            col = c("#4c4cec", "#e34a33"),
                            y_limits = c(0, max(c(frs[[3]]+0.02,
                                                  max(frs[[1]][,1]+0.02), # max freq rate shift for speciation
                                                  max(frs[[1]][,2]+0.02)))), # same for extinction
                            several_gts = TRUE,
                            lwd = 0.1,
                            geoscale = gsc1,
                            geoscale2 = gsc4,
                            geoscale_height = unit(.5, "line"))

frs_final_plt <- ggarrange(plotlist = list(frs.plot[[1]], frs.plot[[2]]), ncol = 2, widths = c(4.7/9, 4.3/9))
ggsave("./Figures/Supp/RTT_NoCar_Noextant/Freq_rate_shift_NoCar_Noextant_rjMCMC.pdf", plot = frs_final_plt,
       height = 80, width = 120, units = "mm")
