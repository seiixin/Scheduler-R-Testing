# Ant Colony Optimization scheduler: writes outputs/aco_schedule_formatted.xlsx
# Optional settings (environment variables), see README.md: R_UPC_ACO_N_ANTS, _N_ITERATIONS, _ALPHA, _BETA, _RHO, _SEED
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(script)) setwd(dirname(normalizePath(script)))
source("01_data_loader.R")
source("06_ant_colony.R")
source("r_scheduler_export_helpers.R")
run_scheduler("ACO")
