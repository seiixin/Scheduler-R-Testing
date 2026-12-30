###############################################################################
# 04_fitness_calculation.R - Fitness = sum of the adjusted class weights
#
# Per class hour of each section:
#   weight = 100 + multiplier x (2 preferred section + 2 preferred day/time
#                                + 5 hard course outside 7-8 am and 4 pm onward)
# Deductions: 10 per hard class directly after another hard class (per section),
# 2 per preparation per faculty, 1 per extra room of an offering, 10 per
# lecture of three or more hours that meets only once a week.
#
# schedule_fitness() is the fast version used inside the searches.
# calculate_fitness() recomputes the score from the exported table alone, so the
# reported fitness always belongs to the exported schedule.
###############################################################################
if (!exists("construct_schedule")) source("03_dynamic_node_selection.R")

MISSING_HOUR_PENALTY <- 1000   # search only: complete schedules always win

schedule_fitness <- function(st, G) {
  placed <- st$ur > 0L
  hard <- which(G$hard & placed)
  from <- to <- integer(0)
  for (m in seq_len(ncol(st$us))) {
    x <- G$hard_index[[m]]; x <- x[placed[x$u], ]
    if (!nrow(x)) next
    row <- st$us[cbind(x$u, m)] + G$slot_offset[x$dur]
    a <- x$sec * 1000L + G$slot_day[row] * 100L + G$slot_start[row]
    from <- c(from, a); to <- c(to, a + x$dur)
  }
  preps <- length(unique(st$uf[placed] * 10000 + G$course[placed]))
  sum(st$uw) - 10 * sum(from %in% to) - 2 * preps - MISSING_HOUR_PENALTY * sum(G$hours[!placed])
}

# Graph with everything the searches need.
prepare_search <- function(data) {
  G <- prepare_faculty(build_schedule_graph(data))
  n <- vapply(G$slots, nrow, 0L); G$slot_offset <- c(0L, cumsum(n))[1:4]
  G$slot_day <- unlist(lapply(G$slots, `[[`, "day")); G$slot_start <- unlist(lapply(G$slots, `[[`, "start"))
  G$first_section <- vapply(G$units, function(U) U$secs[1L], 0L)
  G$hard_index <- lapply(seq_len(max(G$n_meet)), function(m) {
    u <- which(G$hard & G$n_meet >= m)
    do.call(rbind, c(list(data.frame(u = integer(), sec = integer(), dur = integer())),
      lapply(u, function(v) data.frame(u = v, sec = G$units[[v]]$secs, dur = G$units[[v]]$pattern[m]))))
  })
  G
}

calculate_fitness <- function(schedule, data) {
  s <- as.data.frame(schedule); o <- data$offerings; i <- match(s$offering_id, o$offering_id)
  fac <- data$faculty; f <- match(s$faculty_id, fac$faculty_id); ft <- data$raw_data$faculty_time
  mult <- rank_multiplier(fac$academic_rank, fac$has_admin_function)[f]
  day <- match(s$day, DAY_NAMES); hard <- o$is_hard[i]
  pref_sec <- mapply(function(a, b) a %in% fac$preferred_sections[[b]], s$section_id, f)
  points <- vapply(seq_len(nrow(s)), function(r) {
    h <- seq.int(s$hour_start[r], s$hour_end[r] - 1L)
    win <- ft[ft$Faculty == fac$Faculty[f[r]] & ft$Day == day[r], ]
    in_pref <- vapply(h, function(x) any(x >= win$Time_from & x < win$Time_to), NA)
    c(2 * length(h) * pref_sec[r], 2 * sum(in_pref), if (hard[r]) 5 * sum(h != 7L & h < 16L) else 0)
  }, numeric(3))
  base <- 100 * sum(s$duration); bonus <- points %*% mult
  k <- paste(s$section_id, s$day)
  consecutive <- sum(paste(k, s$hour_start)[hard] %in% paste(k, s$hour_end)[hard])
  preps <- nrow(unique(data.frame(s$faculty_id, s$course_code)))
  extra_rooms <- sum(tapply(s$room_id, s$offering_id, function(x) length(unique(x)) - 1L))
  lec <- !o$is_lab[i] & o$total_units[i] >= 3L
  once <- if (any(lec)) sum(tapply(s$day[lec], s$offering_id[lec], function(x) length(unique(x)) < 2L)) else 0L
  parts <- data.frame(
    Component = c("Base weight (100 per class hour)", "Preferred section", "Preferred day and time",
                  "Hard course at a good time", "Consecutive hard courses", "Faculty preparations",
                  "Different rooms for one class", "Lecture of 3+ hours once a week"),
    Points = c(base, bonus, -10 * consecutive, -2 * preps, -extra_rooms, -10 * once))
  list(F = sum(parts$Points), breakdown = parts)
}
message("04_fitness_calculation.R loaded.")
