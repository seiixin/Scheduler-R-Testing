# Baseline without a metaheuristic: one schedule from dynamic node selection only.
# Useful to show how much GA, ACO and SA improve on a merely valid schedule.
# Writes outputs/baseline_schedule_formatted.xlsx
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(script)) setwd(dirname(normalizePath(script)))
source("01_data_loader.R")
source("r_scheduler_export_helpers.R")
suppressPackageStartupMessages(library(writexl))
data <- read_tupc_data(); G <- prepare_search(data)
seed <- sample.int(1e6L, 1L); set.seed(seed)
t0 <- proc.time()[["elapsed"]]; st <- construct_schedule(G)
export_r_algorithm_result(list(algorithm = "Baseline", state = st, fitness = schedule_fitness(st, G),
  time_sec = proc.time()[["elapsed"]] - t0, history = NULL, params = list(method = "dynamic node selection only"), seed = seed),
  G, data, file.path("outputs", "baseline_schedule_formatted.xlsx"))
