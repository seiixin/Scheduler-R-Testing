###############################################################################
# 05_genetic_algorithm.R - Genetic Algorithm
#
# Chromosome = a complete class schedule; gene = one selected class.
# Each generation: elites survive unchanged, parents are selected by fitness
# (tournament), offspring inherit classes from both parents, and random classes
# mutate.  An inherited class that would break a hard constraint is not
# exchanged; the dynamic node selection picks another vertex for it.
###############################################################################
if (!exists("prepare_search")) source("04_fitness_calculation.R")

GA_DEFAULTS <- list(pop_size = 20L, generations = 40L, crossover_rate = 0.88,
                    mutation_rate = 0.02, elitism = 2L, tournament_size = 3L)

ga_crossover <- function(a, b, G) {
  # Exchange whole sections or single classes, with equal chance.
  from_b <- if (runif(1) < .5) (runif(length(G$section_ids)) < .5)[G$first_section] else runif(G$n_units) < .5
  child <- list(start = a$uf, uf = a$uf, ur = a$ur, us = a$us)
  child$uf[from_b] <- b$uf[from_b]; child$ur[from_b] <- b$ur[from_b]; child$us[from_b, ] <- b$us[from_b, ]
  construct_schedule(G, child)
}

ga_mutate <- function(st, G, rate) {
  for (i in seq_len(rbinom(1L, G$n_units, rate))) {
    new <- local_move(st, G)
    if (!is.null(new)) st <- new
  }
  st
}

run_GA <- function(G, params = list(), seed = NULL) {
  p <- modifyList(GA_DEFAULTS, params); if (!is.null(seed)) set.seed(seed)
  t0 <- proc.time()[["elapsed"]]
  pop <- lapply(seq_len(p$pop_size), function(i) construct_schedule(G))
  F <- vapply(pop, schedule_fitness, 0, G = G)
  pick <- function() { i <- sample.int(p$pop_size, p$tournament_size, TRUE); i[which.max(F[i])] }
  history <- data.frame(step = 0L, best = max(F), mean = mean(F))
  for (gen in seq_len(p$generations)) {
    elite <- order(F, decreasing = TRUE)[seq_len(min(p$elitism, p$pop_size))]
    kids <- lapply(seq_len(p$pop_size - length(elite)), function(i) {
      a <- pop[[pick()]]
      if (runif(1) < p$crossover_rate) a <- ga_crossover(a, pop[[pick()]], G)
      ga_mutate(a, G, p$mutation_rate)
    })
    pop <- c(pop[elite], kids); F <- c(F[elite], vapply(kids, schedule_fitness, 0, G = G))
    history <- rbind(history, data.frame(step = gen, best = max(F), mean = mean(F)))
  }
  list(algorithm = "GA", state = pop[[which.max(F)]], fitness = max(F),
       time_sec = proc.time()[["elapsed"]] - t0, history = history, params = p, seed = seed)
}
message("05_genetic_algorithm.R loaded.")
