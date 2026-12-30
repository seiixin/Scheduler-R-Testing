###############################################################################
# r_scheduler_export_helpers.R - Independent validation, irregular students,
# and Excel export shared by GA, ACO and SA.
#
# Nothing here creates or changes a schedule.  The checks read only the exported
# table and the input data, not the graph used by the searches.
###############################################################################
if (!exists("calculate_fitness")) source("04_fitness_calculation.R")

# Violations of every rule, one row per offending item: rule, item, detail.
find_violations <- function(s, data) {
  s <- as.data.frame(s); o <- data$offerings; fac <- data$faculty; out <- list()
  add <- function(rule, item, detail) if (length(item))
    out[[length(out) + 1L]] <<- data.frame(rule = rule, item = as.character(item), detail = as.character(detail))
  i <- match(s$offering_id, o$offering_id); f <- match(s$faculty_id, fac$faculty_id)
  r <- match(s$room_id, data$rooms$room_id); day <- match(s$day, DAY_NAMES)
  mg <- o$merge_group_id[i]
  class_key <- ifelse(is.na(mg), paste0("O", s$offering_id), paste0("M", mg))
  one <- !duplicated(paste(class_key, s$meeting_idx))          # one row per actual class meeting

  want <- unlist(Map(function(id, p) paste(id, seq_along(unlist(p)), unlist(p)), o$offering_id, o$meeting_patterns))
  have <- paste(s$offering_id, s$meeting_idx, s$duration)
  add("required_hours_and_meetings", setdiff(want, have), "missing meeting (offering, meeting, hours)")
  add("required_hours_and_meetings", c(setdiff(have, want), have[duplicated(have)]), "extra meeting")
  x <- s$hour_end > 20 | s$hour_start < 7; add("within_7am_to_8pm", s$offering_id[x], s$day[x])
  x <- (s$day == "Monday" & s$hour_start < 8) | (s$day == "Wednesday" & s$hour_start < 13 & s$hour_end > 11)
  add("flag_ceremony_and_campus_break", s$offering_id[x], paste(s$day, s$hour_start)[x])
  x <- is.na(r) | data$rooms$Dept[r] != o$Dept[i]; add("suitable_room", s$offering_id[x], s$room_id[x])
  fc <- data$raw_data$faculty_course
  x <- !(paste(fac$Faculty[f], o$course_num[i]) %in% paste(fc$Faculty, fc$Course))
  add("faculty_teaching_area", s$offering_id[x], s$faculty_id[x])
  size <- tapply(o$student_count[i], paste(class_key, s$meeting_idx), sum)[paste(class_key, s$meeting_idx)]
  x <- one & (size > CLASS_SIZE_CAP | size > data$rooms$capacity[r]); add("room_capacity", class_key[x], size[x])

  hours <- function(rows) unlist(Map(function(a, b) seq.int(a, b - 1L), s$hour_start[rows], s$hour_end[rows]))
  by_day <- function(id, rows, fun) for (g in split(rows, paste(id[rows], s$day[rows]))) fun(g, sort(hours(g)))
  check_day <- function(label, id, rows, vacant) by_day(id, rows, function(g, h) {
    item <- id[g[1L]]; d <- s$day[g[1L]]
    if (anyDuplicated(h)) add(paste0(label, "_overlap"), item, d)
    h <- unique(h)
    if (label == "room") return()
    run <- max(tabulate(cumsum(c(1L, diff(h) != 1L))))
    if (run > 4L) add(paste0(label, "_max_4_straight_hours"), item, paste(d, run, "hours"))
    if (all(10:12 %in% h)) add(paste0(label, "_lunch_hour_10_to_1"), item, d)
    if (vacant && any(diff(h) > 3L)) add("section_vacant_max_2_hours", item, paste(d, max(diff(h)) - 1L, "hours vacant"))
  })
  check_day("section", s$section_id, seq_len(nrow(s)), TRUE)
  check_day("faculty", s$faculty_id, which(one), FALSE)
  check_day("room", s$room_id, which(one), FALSE)

  for (g in split(seq_len(nrow(s)), class_key)) {
    if (length(unique(s$room_id[g])) > 1L) add("same_room_every_meeting", class_key[g[1L]], "")
    if (length(unique(s$faculty_id[g])) > 1L) add("one_faculty_per_class", class_key[g[1L]], "")
    when <- unique(data.frame(m = s$meeting_idx[g], d = s$day[g], h = s$hour_start[g]))
    if (anyDuplicated(when$m)) add("merged_sections_together", class_key[g[1L]], "")
    if (anyDuplicated(when$d)) add("meetings_on_different_days", class_key[g[1L]], "")
  }

  load <- faculty_schedule_rule_summary(s[one, ], data)
  x <- load$teaching_hours < load$FTE
  add("faculty_minimum_FTE_hours", load$faculty_id[x], paste(load$teaching_hours, "of", load$FTE)[x])
  over <- load$overtime - load$max_overtime
  add("faculty_overload_limit", rep(load$faculty_id, pmax(over, 0)), rep(paste(over, "hours above the limit of", load$max_overtime), pmax(over, 0)))
  x <- !is.na(load$max_waiting_time) & load$total_waiting_time > load$max_waiting_time
  add("faculty_waiting_time", load$faculty_id[x], paste(load$total_waiting_time, "of", load$max_waiting_time)[x])
  for (g in split(which(one), s$faculty_id[one])) {
    k <- f[g[1L]]; b <- fac$reporting_start[k]; if (is.na(b)) next
    n <- sum(pmax(0L, pmin(s$hour_end[g], b + 9L) - pmax(s$hour_start[g], b)))
    if (n > fac$FTE[k]) add("admin_overload_outside_reporting_time", fac$faculty_id[k], paste(n, "hours in reporting time, FTE", fac$FTE[k]))
  }
  po <- data$raw_data$pref_overload; q <- match(po$Faculty, fac$Faculty); ot <- load$overtime[q]
  x <- ot < po$Min_OT | ot > po$Max_OT
  add("faculty_preferred_overload", fac$faculty_id[q][x], sprintf("%d hours, prefers %d to %d", as.integer(ot), po$Min_OT, po$Max_OT)[x])
  ft <- data$raw_data$faculty_time
  x <- vapply(which(one), function(j) {
    w <- ft[ft$Faculty == fac$Faculty[f[j]], ]
    nrow(w) > 0L && !any(w$Day == day[j] & s$hour_start[j] >= w$Time_from & s$hour_end[j] <= w$Time_to)
  }, NA)
  j <- which(one)[x]; add("faculty_preferred_time", s$faculty_id[j], paste(s$day, s$hour_start)[j])
  if (length(out)) do.call(rbind, out) else data.frame(rule = character(), item = character(), detail = character())
}

HARD_RULES <- c("required_hours_and_meetings", "within_7am_to_8pm", "flag_ceremony_and_campus_break",
  "suitable_room", "faculty_teaching_area", "room_capacity", "section_overlap", "faculty_overlap", "room_overlap",
  "section_max_4_straight_hours", "faculty_max_4_straight_hours", "section_lunch_hour_10_to_1",
  "faculty_lunch_hour_10_to_1", "section_vacant_max_2_hours", "same_room_every_meeting", "one_faculty_per_class",
  "merged_sections_together", "meetings_on_different_days", "faculty_minimum_FTE_hours", "faculty_waiting_time",
  "admin_overload_outside_reporting_time", "faculty_overload_limit")
OVERLOAD_RULE <- "faculty_overload_limit"
SOFT_RULES <- c("faculty_preferred_time", "faculty_preferred_overload")

validate_r_schedule <- function(schedule, data, found = find_violations(schedule, data)) {
  rules <- c(HARD_RULES, SOFT_RULES)
  stopifnot(all(found$rule %in% rules))
  data.frame(rule = rules,
             type = rep(c("Hard", "Soft (reported)"), c(length(HARD_RULES), length(SOFT_RULES))),
             violations = as.integer(table(factor(found$rule, levels = rules))))
}

# Irregular students: each one is a section of a single student who joins
# existing classes.  Requests are filled while seats remain and only when the
# student's own week keeps every student hard constraint.
enroll_irregular_students <- function(schedule, data, rules = build_day_rule_tables()$section) {
  irr <- as.data.frame(data$raw_data$irregular); s <- as.data.frame(schedule); o <- data$offerings
  if (!nrow(irr)) return(NULL)
  mg <- o$merge_group_id
  cls <- ifelse(is.na(mg), paste0("O", o$offering_id), paste0("M", mg))
  first <- !duplicated(cls); keys <- cls[first]; course <- o$course_num[first]
  seats <- CLASS_SIZE_CAP - as.integer(tapply(o$student_count, cls, sum)[keys])
  week <- matrix(0L, length(keys), 5L)
  use <- s[s$offering_id %in% o$offering_id[first], ]
  a <- match(use$offering_id, o$offering_id[first]); d <- match(use$day, DAY_NAMES)
  for (j in seq_len(nrow(use))) week[a[j], d[j]] <- bitwOr(week[a[j], d[j]], hours_mask(use$hour_start[j], use$duration[j]))
  options <- split(seq_along(keys), course)
  demand <- table(irr$Course)
  irr$class <- NA_integer_; irr$reason <- ""
  for (rows in split(seq_len(nrow(irr)), irr$Student)) {
    mine <- integer(5)
    rows <- rows[order(-demand[as.character(irr$Course[rows])])]
    repeat {                                     # an added class can close a gap for another
      added <- FALSE
      for (q in rows[is.na(irr$class[rows])]) {
        k <- options[[as.character(irr$Course[q])]]
        if (is.null(k)) { irr$reason[q] <- "Course not offered"; next }
        k <- k[seats[k] > 0L]
        if (!length(k)) { irr$reason[q] <- "No seat left"; next }
        fits <- vapply(k, function(x) all(bitwAnd(mine, week[x, ]) == 0L) && all(rules[bitwOr(mine, week[x, ]) + 1L]), NA)
        if (!any(fits)) { irr$reason[q] <- "Conflict with the student's other classes"; next }
        k <- k[fits]; k <- k[which.max(seats[k])]
        mine <- bitwOr(mine, week[k, ]); seats[k] <- seats[k] - 1L
        irr$class[q] <- k; irr$reason[q] <- "Enrolled"; added <- TRUE
      }
      if (!added) break
    }
  }
  out <- data.frame(Student = irr$Student, Course = irr$Course, Status = irr$reason,
                    offering_id = o$offering_id[first][irr$class], section_id = o$section_id[first][irr$class])
  need <- table(factor(irr$Course, levels = names(options)))
  room <- vapply(names(options), function(c) sum(CLASS_SIZE_CAP - tapply(o$student_count, cls, sum)[keys[options[[c]]]]), 0)
  summary <- data.frame(Course = as.integer(names(options)), Requests = as.integer(need), Free_Seats = as.integer(room),
                        Enrolled = as.integer(table(factor(irr$Course[!is.na(irr$class)], levels = names(options)))))
  summary$Not_Enrolled <- summary$Requests - summary$Enrolled
  summary$Seat_Shortage <- pmax(0L, summary$Requests - summary$Free_Seats)
  list(detail = out, summary = summary[summary$Requests > 0L, ][order(-summary$Not_Enrolled[summary$Requests > 0L]), ])
}

format_schedule_for_export <- function(s) {
  hour <- function(x) sprintf("%02d:00 %s", ifelse(x %% 12L == 0L, 12L, x %% 12L), ifelse(x < 12L, "AM", "PM"))
  s$time_formatted <- paste(hour(s$hour_start), hour(s$hour_end), sep = " - ")
  s <- s[order(match(s$day, DAY_NAMES), s$hour_start, s$room_id, s$offering_id), ]
  s[, c("offering_id", "meeting_idx", "course_code", "section_id", "faculty_id", "Dept", "day", "hour_start",
        "hour_end", "time_formatted", "duration", "room_id", "room_cap", "student_count")]
}

export_r_algorithm_result <- function(result, G, data, output_file) {
  alg <- result$algorithm
  s <- format_schedule_for_export(schedule_table(result$state, G, data))
  fit <- calculate_fitness(s, data)                # score of exactly the exported rows
  if (is_complete(result$state, G) && abs(fit$F - result$fitness) > 1e-6)
    stop(alg, ": search fitness and exported fitness differ.")
  found <- find_violations(s, data); check <- validate_r_schedule(s, data, found)
  nodes <- transform(s, node_id = paste0(offering_id, "-", meeting_idx))
  A <- build_adjacency_matrix(nodes, data)
  clique <- all(A[upper.tri(A)] == 1L)
  sample_n <- seq_len(min(60L, nrow(A)))
  irr <- enroll_irregular_students(s, data)
  need <- sum(lengths(lapply(data$offerings$meeting_patterns, unlist)))
  hard <- sum(check$violations[check$type == "Hard"]); load <- faculty_schedule_rule_summary(s[!duplicated(paste(s$faculty_id, s$day, s$hour_start)), ], data)
  over <- sum(pmax(0, load$overtime - load$standard_limit))
  gaps <- data$faculty_assignment_gaps
  if (is.null(gaps) || !nrow(gaps)) gaps <- data.frame(Status = "Every course has qualified faculty in FacultyCourse.")
  metrics <- data.frame(
    Metric = c("Schedule source", "Fitness score", "Computation time (seconds)", "Random seed",
               paste("Parameter:", names(result$params)), "Scheduled meetings", "Unscheduled meetings",
               "Hard constraint violations", "Overload hours above the standard limit (baseline exceptions, pending final client validation)",
               "Selected classes are all adjacent to each other", "Vertices in the graph",
               "Irregular student requests enrolled", "Irregular student requests"),
    Value = c(paste(alg, "search result, no repair scheduler"), fit$F, round(result$time_sec, 2),
              if (is.null(result$seed)) "random" else result$seed, vapply(result$params, as.character, ""),
              nrow(s), need - nrow(s), hard, over, if (clique) "Yes" else "No", G$n_vertices,
              if (is.null(irr)) 0 else sum(irr$summary$Enrolled), if (is.null(irr)) 0 else sum(irr$summary$Requests)))
  sheets <- list(Schedule = s, Constraint_Verification = check, Constraint_Verification_Detail = found,
                 Fitness_Breakdown = rbind(fit$breakdown, data.frame(Component = "Fitness score", Points = fit$F)),
                 Faculty_Load = load, Baseline_Parameters = data$raw_data$baseline_parameters,
                 Faculty_Course_Gaps = gaps,
                 Coverage = data.frame(Status = c("Scheduled", "Unscheduled"), Meetings = c(nrow(s), need - nrow(s))),
                 Irregular_Summary = irr$summary, Irregular_Enrollment = irr$detail,
                 Adjacency_Sample = data.frame(Class = rownames(A)[sample_n], A[sample_n, sample_n], check.names = FALSE),
                 Search_History = result$history)
  sheets[[paste0(alg, "_Metrics")]] <- metrics
  dir.create(dirname(output_file), showWarnings = FALSE, recursive = TRUE)
  writexl::write_xlsx(Filter(Negate(is.null), sheets), output_file)
  cat(sprintf("%s: fitness=%.0f time=%.1fs scheduled=%d/%d hard_violations=%d overload_hours_in_exceptions=%.0f adjacent=%s\n",
              alg, fit$F, result$time_sec, nrow(s), need, hard, over, clique))
  invisible(check)
}

# Numeric parameters from R_UPC_<ALG>_<NAME>; invalid values keep the default.
env_params <- function(alg, defaults, lower, upper) {
  for (n in names(defaults)) {
    raw <- Sys.getenv(paste0("R_UPC_", alg, "_", toupper(n)), ""); if (!nzchar(raw)) next
    v <- suppressWarnings(as.numeric(raw))
    if (is.na(v) || v < lower[[n]] || v > upper[[n]]) { message("Ignored invalid ", alg, " ", n, ": ", raw); next }
    defaults[[n]] <- if (is.integer(defaults[[n]])) as.integer(v) else v
  }
  defaults
}
GA_LIMITS <- list(lower = list(pop_size = 2, generations = 1, crossover_rate = 0, mutation_rate = 0, elitism = 1, tournament_size = 1),
                  upper = list(pop_size = 1e4, generations = 1e6, crossover_rate = 1, mutation_rate = 1, elitism = 1e4, tournament_size = 1e4))
ACO_LIMITS <- list(lower = list(n_ants = 1, n_iterations = 1, alpha = 0, beta = 0, rho = 0),
                   upper = list(n_ants = 1e4, n_iterations = 1e6, alpha = 100, beta = 100, rho = 1))
SA_LIMITS <- list(lower = list(T0 = 1e-3, T_min = 1e-6, beta = 1e-9), upper = list(T0 = 1e9, T_min = 1e9, beta = 10))

run_scheduler <- function(alg) {
  suppressPackageStartupMessages(library(writexl))
  data <- read_tupc_data(); G <- prepare_search(data)   # not timed: graph construction
  lim <- get(paste0(alg, "_LIMITS"))
  p <- env_params(alg, get(paste0(alg, "_DEFAULTS")), lim$lower, lim$upper)
  seed <- suppressWarnings(as.integer(Sys.getenv(paste0("R_UPC_", alg, "_SEED"), "")))
  if (is.na(seed)) seed <- sample.int(1e6L, 1L)         # recorded in the metrics sheet
  export_r_algorithm_result(get(paste0("run_", alg))(G, p, seed), G, data,
                            file.path("outputs", paste0(tolower(alg), "_schedule_formatted.xlsx")))
}
message("r_scheduler_export_helpers.R loaded.")
