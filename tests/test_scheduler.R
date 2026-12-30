# Run from the project folder: Rscript --vanilla tests/test_scheduler.R [part] [seed]
# part: moves | construct | rules | formulas (default: all)
arg <- commandArgs(TRUE); part <- if (length(arg)) arg[1] else "all"; seed <- if (length(arg) > 1) as.integer(arg[2]) else 1L
suppressMessages({
  source("01_data_loader.R"); source("05_genetic_algorithm.R"); source("06_ant_colony.R")
  source("07_simulated_annealing.R"); source("r_scheduler_export_helpers.R")
  data <- read_tupc_data(); G <- prepare_search(data)
})
set.seed(seed); n <- 0L
check <- function(ok, what) { if (!isTRUE(ok)) stop("FAILED: ", what); n <<- n + 1L }
hard <- function(s) { v <- validate_r_schedule(s, data); sum(v$violations[v$type == "Hard"]) }
over <- function(s) { v <- validate_r_schedule(s, data); v$violations[v$rule == OVERLOAD_RULE] }
valid <- function(st, what) {
  s <- schedule_table(st, G, data)
  check(is_complete(st, G), paste(what, "complete"))
  check(hard(s) == 0L, paste(what, "zero hard violations"))
  check(over(s) <= sum(G$cap - G$cap_rule), paste(what, "overload within the proven minimum"))
  check(abs(calculate_fitness(s, data)$F - schedule_fitness(st, G)) < 1e-6, paste(what, "same fitness"))
  s
}
if (part %in% c("all", "construct")) {
  a <- lapply(1:8, function(i) construct_schedule(G)); for (x in a) valid(x, "constructed")
  for (i in 1:8) valid(ga_mutate(ga_crossover(a[[i]], a[[i %% 8 + 1]], G), G, .05), "GA offspring")
}
if (part %in% c("all", "moves")) {
  st <- construct_schedule(G)
  for (type in MOVE_TYPES) { done <- 0L
    for (i in 1:600) { new <- local_move(st, G, type); if (!is.null(new)) { st <- new; done <- done + 1L; if (done %% 25L == 0L) valid(st, type) } }
    check(done > 0L, paste(type, "moves happen")) }
}
if (part %in% c("all", "rules")) {                # each rule must be detected when broken
  s <- valid(construct_schedule(G), "base"); n_of <- function(x, r) sum(find_violations(x, data)$rule == r)
  breaks <- function(rule, x) check(n_of(x, rule) > n_of(s, rule), paste("detects", rule))
  put <- function(i, day = s$day[i], h = s$hour_start[i], ...) { x <- s; x$day[i] <- day; x$hour_start[i] <- h
    x$hour_end[i] <- h + x$duration[i]; e <- list(...); for (k in names(e)) x[[k]][i] <- e[[k]]; x }
  breaks("required_hours_and_meetings", s[-1, ]); breaks("required_hours_and_meetings", rbind(s, s[1, ]))
  breaks("within_7am_to_8pm", put(1, h = 19L + (s$duration[1] == 1L)))
  breaks("flag_ceremony_and_campus_break", put(1, "Monday", 7L)); breaks("flag_ceremony_and_campus_break", put(1, "Wednesday", 12L))
  breaks("suitable_room", put(1, room_id = data$rooms$room_id[data$rooms$Dept != s$Dept[1]][1]))
  course <- data$offerings$course_num[match(s$offering_id[1], data$offerings$offering_id)]; fc <- data$raw_data$faculty_course
  breaks("faculty_teaching_area", put(1, faculty_id = data$faculty$faculty_id[!data$faculty$Faculty %in% fc$Faculty[fc$Course == course]][1]))
  j <- which(s$section_id == s$section_id[1] & s$offering_id != s$offering_id[1])[1]
  breaks("section_overlap", put(j, s$day[1], s$hour_start[1]))
  k <- which(s$offering_id != s$offering_id[1] & s$section_id != s$section_id[1])[1]
  breaks("faculty_overlap", put(k, s$day[1], s$hour_start[1], faculty_id = s$faculty_id[1]))
  breaks("room_overlap", put(k, s$day[1], s$hour_start[1], room_id = s$room_id[1]))
  m <- which(s$meeting_idx == 2L)[1]; other <- data$rooms$room_id[data$rooms$Dept == s$Dept[m] & data$rooms$room_id != s$room_id[m]][1]
  breaks("same_room_every_meeting", put(m, room_id = other)); breaks("meetings_on_different_days", put(m, s$day[m - 1L]))
  breaks("one_faculty_per_class", put(m, faculty_id = setdiff(data$faculty$faculty_id, s$faculty_id[m])[1]))
  big <- data; big$offerings$student_count[1] <- 57L; check(any(find_violations(s, big)$rule == "room_capacity"), "detects room_capacity")
  day_of <- function(st, en) { x <- s; w <- which(x$section_id == x$section_id[1])[seq_along(st)]; x$day[x$section_id == x$section_id[1]] <- "Friday"
    x <- x[-setdiff(which(x$section_id == x$section_id[1]), w), ]; w <- which(x$section_id == s$section_id[1]); x$hour_start[w] <- st; x$hour_end[w] <- en; x$duration[w] <- en - st; x$faculty_id[w] <- "FAC001"; x }
  d <- find_violations(day_of(c(8L, 10L, 12L), c(10L, 12L, 14L)), data)$rule
  for (r in c("section_max_4_straight_hours", "faculty_max_4_straight_hours", "section_lunch_hour_10_to_1", "faculty_lunch_hour_10_to_1")) check(r %in% d, paste("detects", r))
  breaks("section_vacant_max_2_hours", day_of(c(8L, 13L), c(10L, 14L)))
  w <- s[rep(1L, 10L), ]; w$meeting_idx <- 1:10; w$faculty_id <- data$faculty$faculty_id[data$faculty$category == 1L][1]; w$day <- rep(DAY_NAMES, each = 2)
  w$hour_start <- rep(c(8L, 18L), 5); w$hour_end <- w$hour_start + 1L; w$duration <- 1L
  check(any(find_violations(w, data)$rule == "faculty_waiting_time"), "detects faculty_waiting_time")
  mg <- which(!is.na(data$offerings$merge_group_id[match(s$offering_id, data$offerings$offering_id)]))[1]
  breaks("merged_sections_together", put(mg, h = if (s$hour_start[mg] > 12L) 8L else 14L))
  none <- data; none$faculty$overload_exception[] <- 0L; none$faculty$max_overtime_hours <- none$faculty$standard_overtime_hours
  check(sum(find_violations(s, none)$rule == OVERLOAD_RULE) == 20L, "20 overload hours reported when the exceptions are taken out")
  x <- s; i <- which(x$faculty_id == "FAC042"); x$day[i] <- DAY_NAMES[rep_len(1:5, length(i))]; x$hour_start[i] <- 9L; x$hour_end[i] <- 9L + x$duration[i]
  breaks("admin_overload_outside_reporting_time", x)
  A <- build_adjacency_matrix(transform(s, node_id = seq_len(nrow(s))), data); check(all(A[upper.tri(A)] == 1L) && all(diag(A) == 0L), "selected classes are adjacent")
  A <- build_adjacency_matrix(transform(put(k, s$day[1], s$hour_start[1], room_id = s$room_id[1]), node_id = seq_len(nrow(s))), data); check(A[1, k] == 0L, "conflict removes the edge")
  irr <- enroll_irregular_students(s, data)$detail; e <- irr[!is.na(irr$offering_id), ]
  check(nrow(irr) == nrow(data$raw_data$irregular) && nrow(e) > 0L, "every irregular request is reported")
  clash <- 0L; for (q in split(e, e$Student)[1:300]) { w <- s[s$offering_id %in% q$offering_id, ]; h <- unlist(Map(function(d, a, b) paste(d, a:(b - 1L)), w$day, w$hour_start, w$hour_end)); clash <- clash + anyDuplicated(h) }
  check(clash == 0L, "irregular students have no overlaps")
}
if (part %in% c("all", "formulas")) {
  d2 <- data; d2$faculty$academic_rank[] <- "Associate Professor"; d2$faculty$has_admin_function[] <- TRUE   # multiplier 4
  o <- which(data$offerings$is_hard)[1]; sid <- data$offerings$section_id[o]
  d2$faculty$preferred_sections[[1]] <- sid; d2$raw_data$faculty_time <- data.frame(Faculty = data$faculty$Faculty[1], Day = 1L, Time_from = 12L, Time_to = 17L)
  row <- function(h) data.frame(offering_id = data$offerings$offering_id[o], section_id = sid, faculty_id = data$faculty$faculty_id[1], room_id = "x", course_code = "c", day = "Monday", hour_start = h, hour_end = h + 1L, duration = 1L)
  w <- function(h) { b <- calculate_fitness(row(h), d2)$breakdown; sum(b$Points[1:4]) }
  check(w(16L) == 116, "proposal Table 3.1 class 2 = 116"); check(w(15L) == 136, "100 + 4 x (2 + 2 + 5)"); check(w(7L) == 108, "no bonus at 7 am")
  p <- list(T0 = 20, T_min = 1, beta = 1e-3); r <- run_SA(G, p, 3L); h <- r$history
  check(max(abs(h$temperature - 20 / (1 + h$step * 1e-3 * 20))) < 1e-9 && tail(h$temperature, 1) <= 1, "SA cooling formula")
  check(identical(run_SA(G, p, 3L)$state$us, r$state$us) && !identical(run_SA(G, p, 4L)$state$us, r$state$us), "seeds: same repeats, different differs")
  valid(r$state, "SA result")
  x <- run_ACO(G, list(n_ants = 3L, n_iterations = 2L), 3L); valid(x$state, "ACO result")
  y <- run_GA(G, list(pop_size = 4L, generations = 2L), 3L); valid(y$state, "GA result"); check(!is.unsorted(y$history$best), "elitism never loses the best")
  check(!identical(x$state$us, y$state$us), "algorithms give different schedules")
}
cat("PASSED", part, "-", n, "checks\n")
