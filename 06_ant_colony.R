###############################################################################
# 06_ant_colony.R - Ant Colony Optimization
#
# Every vertex holds its own pheromone tau, starting as a random number from 0
# to 1.  An ant starts at a random class and selects vertices with
#     P(i) = eta_i^alpha * tau_i^beta / sum(eta^alpha * tau^beta)
# over the vertices still adjacent to its schedule (eta = vertex weight per
# hour).  After each iteration all ants deposit 1/R_k (R_k = fitness rank, ties
# share the average rank) and
#     tau_new = rho * tau_old + sum(deposits).
###############################################################################
if (!exists("prepare_search")) source("04_fitness_calculation.R")

# Weights differ by a few percent only, so alpha = 1 hardly uses them.
ACO_DEFAULTS <- list(n_ants = 10L, n_iterations = 40L, alpha = 20, beta = 1, rho = 0.5)

run_ACO <- function(G, params = list(), seed = NULL) {
  p <- modifyList(ACO_DEFAULTS, params); if (!is.null(seed)) set.seed(seed)
  t0 <- proc.time()[["elapsed"]]
  # tau[[unit]][[meeting]][room, slot, faculty]
  dims <- lapply(G$units, function(U) lapply(U$weight, function(w) c(length(U$rooms), dim(w))))
  tau <- lapply(dims, lapply, function(d) array(runif(prod(d)), d))
  eta <- lapply(G$units, function(U) Map(function(w, d)
    rep((w / (100 * d * length(U$offerings)))^p$alpha, each = length(U$rooms)), U$weight, U$pattern))
  best <- NULL; best_F <- -Inf
  history <- data.frame(step = integer(), best = numeric(), mean = numeric())
  for (it in seq_len(p$n_iterations)) {
    value <- Map(function(a, b) Map(function(x, y) x * y^p$beta, a, b), eta, tau)
    by_faculty <- lapply(value, function(v) Reduce(`+`, lapply(v, function(x) colSums(x, dims = 2L))))
    vertex <- function(u, m, f, slots, rooms) {
      U <- G$units[[u]]
      value[[u]][[m]][match(rooms, U$rooms), slots, match(f, U$facs)]
    }
    ants <- lapply(seq_len(p$n_ants), function(k)
      construct_schedule(G, score = vertex, faculty_score = function(u) by_faculty[[u]]))
    F <- vapply(ants, schedule_fitness, 0, G = G)
    deposit <- 1 / rank(-F, ties.method = "average")
    tau <- lapply(tau, lapply, function(x) p$rho * x)
    for (k in seq_along(ants)) {
      st <- ants[[k]]
      for (u in which(st$ur > 0L)) {
        U <- G$units[[u]]; r <- match(st$ur[u], U$rooms); f <- match(st$uf[u], U$facs)
        for (m in seq_along(U$pattern))
          tau[[u]][[m]][r, st$us[u, m], f] <- tau[[u]][[m]][r, st$us[u, m], f] + deposit[k]
      }
    }
    if (max(F) > best_F) { best_F <- max(F); best <- ants[[which.max(F)]] }
    history <- rbind(history, data.frame(step = it, best = best_F, mean = mean(F)))
  }
  list(algorithm = "ACO", state = best, fitness = best_F,
       time_sec = proc.time()[["elapsed"]] - t0, history = history, params = p, seed = seed)
}
message("06_ant_colony.R loaded.")
