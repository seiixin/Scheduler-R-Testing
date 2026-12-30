###############################################################################
# 08_main_execution.R - Comparison of GA, ACO and SA (Objectives 4 and 5)
#
# 35 trials per algorithm.  The trials are spread over five settings of the
# parameter that controls computation time, each trial has its own seed, and
# every schedule is validated independently.  Fitness is compared with ANCOVA,
# with computation time as the covariate.
#
# Options: R_UPC_N_TRIALS (default 35), R_UPC_WORKERS (parallel processes,
# default 4), R_UPC_QUICK_TEST=1 (5 short trials each, to test the script only).
###############################################################################
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!is.na(script)) setwd(dirname(normalizePath(script)))
load_all <- function() {
  for (f in c("01_data_loader.R", "05_genetic_algorithm.R", "06_ant_colony.R",
              "07_simulated_annealing.R", "r_scheduler_export_helpers.R")) source(f)
  assign("data", read_tupc_data(), globalenv()); assign("G", prepare_search(get("data", globalenv())), globalenv())
}
env_int <- function(n, d) { v <- suppressWarnings(as.integer(Sys.getenv(n))); if (is.na(v) || v < 1L) d else v }
quick <- Sys.getenv("R_UPC_QUICK_TEST") %in% c("1", "TRUE", "true")
n_trials <- if (quick) 5L else env_int("R_UPC_N_TRIALS", 35L)
workers <- env_int("R_UPC_WORKERS", 4L)
levels <- if (quick) list(GA = 1:5, ACO = 1:5, SA = 1000 * 1:5) else
  list(GA = c(3, 6, 12, 18, 24), ACO = c(4, 8, 16, 24, 32), SA = c(15000, 30000, 60000, 90000, 120000))

.libPaths(c(file.path(getwd(), "R_libs"), .libPaths()))
library(parallel); library(ggplot2)
out <- file.path("outputs", paste0("experiment_", format(Sys.time(), "%Y%m%d_%H%M%S")))
dir.create(out, recursive = TRUE)

plan <- expand.grid(trial = seq_len(n_trials), algorithm = c("GA", "ACO", "SA"), stringsAsFactors = FALSE)
plan$level <- (plan$trial - 1L) %% 5L + 1L
plan$budget <- mapply(function(a, l) levels[[a]][l], plan$algorithm, plan$level)
plan$seed <- 1000L * match(plan$algorithm, names(levels)) + plan$trial
set.seed(35); plan <- plan[sample(nrow(plan)), ]      # mixed order: equal machine load

run_trial <- function(x) tryCatch({
  p <- switch(x$algorithm, GA = list(generations = as.integer(x$budget)), ACO = list(n_iterations = as.integer(x$budget)),
              SA = list(beta = (1 / SA_DEFAULTS$T_min - 1 / SA_DEFAULTS$T0) / x$budget))
  r <- get(paste0("run_", x$algorithm))(G, p, x$seed)
  s <- schedule_table(r$state, G, data); v <- validate_r_schedule(s, data)
  saveRDS(r, file.path(x$out, sprintf("%s_%02d.rds", x$algorithm, x$trial)))
  data.frame(x[c("algorithm", "trial", "level", "budget", "seed")], fitness = calculate_fitness(s, data)$F,
             time_sec = r$time_sec, meetings = nrow(s), hard_violations = sum(v$violations[v$type == "Hard"]),
             overload_hours = v$violations[v$rule == OVERLOAD_RULE], schedule = rlang::hash(s), error = "")
}, error = function(e) data.frame(x[c("algorithm", "trial", "level", "budget", "seed")], fitness = NA, time_sec = NA,
                                  meetings = NA, hard_violations = NA, overload_hours = NA, schedule = NA, error = conditionMessage(e)))

cl <- makeCluster(workers)
clusterExport(cl, "load_all"); invisible(clusterCall(cl, setwd, getwd()))
invisible(clusterEvalQ(cl, { suppressMessages(load_all()); NULL }))
jobs <- lapply(seq_len(nrow(plan)), function(i) c(as.list(plan[i, ]), out = out))
trials <- do.call(rbind, clusterApplyLB(cl, jobs, run_trial)); stopCluster(cl)
trials <- trials[order(trials$algorithm, trials$trial), ]
write.csv(trials, file.path(out, "trials.csv"), row.names = FALSE)

sink(file.path(out, "statistics.txt"), split = TRUE)
cat("Trials per algorithm:", n_trials, if (quick) "(QUICK TEST - not for reporting)", "\n")
cat("Failed:", sum(trials$error != ""), " Hard violations in all trials:", sum(trials$hard_violations, na.rm = TRUE),
    " Different schedules:", length(unique(na.omit(trials$schedule))), "of", nrow(trials), "\n\n")
ok <- trials[trials$error == "", ]; ok$algorithm <- factor(ok$algorithm, c("GA", "ACO", "SA")); ok$log_time <- log(ok$time_sec)
describe <- function(x) c(mean = mean(x), sd = sd(x), median = median(x), min = min(x), max = max(x))
cat("Fitness\n"); print(round(do.call(rbind, tapply(ok$fitness, ok$algorithm, describe)), 1))
cat("\nComputation time (seconds)\n"); print(round(do.call(rbind, tapply(ok$time_sec, ok$algorithm, describe)), 1))

cat("\n=== ANCOVA: fitness by algorithm, covariate = log(computation time) ===\n")
slopes <- lm(fitness ~ log_time * algorithm, ok); model <- lm(fitness ~ log_time + algorithm, ok)
p_slopes <- anova(model, slopes)[["Pr(>F)"]][2]
cat("Equal slopes assumption: p =", format.pval(p_slopes, 3), "\n"); print(anova(model))
p_alg <- anova(model)["algorithm", "Pr(>F)"]
sw <- shapiro.test(residuals(model))$p.value; bt <- bartlett.test(residuals(model), ok$algorithm)$p.value
cat("Residual normality p =", format.pval(sw, 3), "| equal variances p =", format.pval(bt, 3), "\n")
use <- if (p_slopes < .05) slopes else model
at <- data.frame(log_time = mean(ok$log_time), algorithm = factor(levels(ok$algorithm), levels(ok$algorithm)))
cat(sprintf("\nAdjusted mean fitness at %.0f seconds%s\n", exp(at$log_time[1]), if (p_slopes < .05) " (separate slopes)" else ""))
print(cbind(algorithm = levels(ok$algorithm), round(as.data.frame(predict(use, at, interval = "confidence")), 1)))
if (p_slopes < .05 || sw < .05 || bt < .05) {
  cat("\nAn assumption is not met; rank-based ANCOVA (Quade) as a check:\n")
  q <- residuals(lm(rank(fitness) ~ rank(time_sec), ok)); print(summary(aov(q ~ ok$algorithm)))
}
cat("\nPairwise differences at equal time (Holm)\n")
pairs <- combn(levels(ok$algorithm), 2, simplify = FALSE)
pw <- do.call(rbind, lapply(pairs, function(z) {
  d <- droplevels(ok[ok$algorithm %in% z, ]); d$algorithm <- relevel(d$algorithm, z[1]); d$t0 <- d$log_time - at$log_time[1]
  k <- coef(summary(if (p_slopes < .05) lm(fitness ~ t0 * algorithm, d) else lm(fitness ~ t0 + algorithm, d)))[3, ]
  data.frame(comparison = paste(z[2], "-", z[1]), difference = round(k[[1]], 1), p = k[[4]])
})); pw$p_holm <- p.adjust(pw$p); print(pw, digits = 3)
cat(if (p_alg < .05) "\nH0 rejected: fitness differs between the algorithms after adjusting for computation time.\n" else
      "\nH0 not rejected: no significant difference after adjusting for computation time.\n")
sink()

suppressMessages(load_all()); suppressPackageStartupMessages(library(writexl))
for (a in levels(ok$algorithm)) {
  b <- ok[ok$algorithm == a, ]; b <- b$trial[which.max(b$fitness)]
  export_r_algorithm_result(readRDS(file.path(out, sprintf("%s_%02d.rds", a, b))), G, data, file.path(out, paste0("best_", tolower(a), ".xlsx")))
}
p <- ggplot(ok, aes(time_sec, fitness, colour = algorithm, shape = algorithm)) + geom_point(size = 2.5) +
  geom_smooth(method = "lm", formula = y ~ log(x), se = FALSE) + theme_minimal(12) + scale_colour_brewer(palette = "Dark2") +
  labs(x = "Computation time (seconds)", y = "Fitness score", colour = NULL, shape = NULL)
ggsave(file.path(out, "fitness_vs_time.png"), p, width = 8, height = 5, dpi = 150)
p <- ggplot(ok, aes(algorithm, fitness, fill = algorithm)) + geom_boxplot(show.legend = FALSE) + theme_minimal(12) +
  scale_fill_brewer(palette = "Dark2") + labs(x = NULL, y = "Fitness score")
ggsave(file.path(out, "fitness_boxplot.png"), p, width = 6, height = 5, dpi = 150)
cat("Results:", out, "\n")
