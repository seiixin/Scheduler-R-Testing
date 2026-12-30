# Genetic Algorithm scheduler: writes outputs/ga_schedule_formatted.xlsx
# Optional settings (environment variables), see README.md: R_UPC_GA_POP_SIZE, _GENERATIONS, _CROSSOVER_RATE, _MUTATION_RATE, _ELITISM, _TOURNAMENT_SIZE, _SEED
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(script)) setwd(dirname(normalizePath(script)))
source("01_data_loader.R")
source("05_genetic_algorithm.R")
source("r_scheduler_export_helpers.R")
run_scheduler("GA")
