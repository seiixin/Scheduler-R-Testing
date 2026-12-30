###############################################################################
# 07_simulated_annealing.R - Simulated Annealing
#
# Start from one schedule made by dynamic node selection.  Each iteration
# replaces one or more selected classes by other vertices and accepts the new
# schedule when it is better, otherwise with probability exp(-dE / T), where
# dE = current fitness - new fitness.  Cooling (Lundy and Mees):
#     T_k = T0 / (1 + k * beta * T0)
# until the minimum temperature.  As in the proposal, the last accepted schedule
# is the result; the best one seen is reported in the history only.
###############################################################################
if (!exists("prepare_search")) source("04_fitness_calculation.R")

SA_DEFAULTS <- list(T0 = 20, T_min = 0.5, beta = 2e-5)

run_SA <- function(G, params = list(), seed = NULL) {
  p <- modifyList(SA_DEFAULTS, params); if (!is.null(seed)) set.seed(seed)
  stopifnot(p$T0 > p$T_min, p$T_min > 0, p$beta > 0)
  t0 <- proc.time()[["elapsed"]]
  st <- construct_schedule(G); F <- schedule_fitness(st, G); best_F <- F
  n <- ceiling((1 / p$T_min - 1 / p$T0) / p$beta)       # iterations until T_min
  mark <- unique(ceiling(seq(0, n, length.out = 101))); log <- vector("list", length(mark)); accepted <- 0L
  Tk <- p$T0; k <- 0L
  repeat {
    if (k %in% mark) log[[match(k, mark)]] <- data.frame(step = k, temperature = Tk, current = F, best = best_F, accepted = accepted)
    if (k >= n) break
    new <- local_move(st, G)
    if (!is.null(new)) {
      new_F <- schedule_fitness(new, G); dE <- F - new_F
      if (dE < 0 || runif(1) < exp(-dE / Tk)) {
        st <- new; F <- new_F; accepted <- accepted + 1L; best_F <- max(best_F, F)
      }
    }
    k <- k + 1L
    Tk <- p$T0 / (1 + k * p$beta * p$T0)
  }
  list(algorithm = "SA", state = st, fitness = F, time_sec = proc.time()[["elapsed"]] - t0,
       history = do.call(rbind, log), params = p, seed = seed)
}
message("07_simulated_annealing.R loaded.")
