# Simulated Annealing scheduler: writes outputs/sa_schedule_formatted.xlsx
# Optional settings (environment variables), see README.md: R_UPC_SA_T0, _T_MIN, _BETA, _SEED
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(script)) setwd(dirname(normalizePath(script)))
source("01_data_loader.R")
source("07_simulated_annealing.R")
source("r_scheduler_export_helpers.R")
run_scheduler("SA")
