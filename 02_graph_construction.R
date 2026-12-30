###############################################################################
# 02_graph_construction.R - Vertex-weighted graph of all feasible classes
#
# Vertex  = a class: day, time, section(s), course, faculty, room.
# Edge    = the two classes may be selected together (no hard conflict).
# Weight  = 100 + multiplier x points of the satisfied soft constraints, per
#           class hour (proposal, Chapter 3).
#
# The complete graph has about three million vertices, so it is stored by
# factors (unit x slot x faculty x room) and nothing is sampled away.  Edges
# are evaluated when a class is selected (03_dynamic_node_selection.R).
# build_adjacency_matrix() writes out the 0/1 matrix for any set of vertices.
#
# Eliminated vertices never enter the graph: faculty outside the teaching area,
# courses the section does not take, rooms of another department or too small,
# Monday 7-8 am and Wednesday 11 am-1 pm.
###############################################################################
if (!exists("read_tupc_data")) source("01_data_loader.R")

DAY_NAMES <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday")
FIRST_HOUR <- 7L          # hour h is bit (h - 7); 13 one-hour periods, 7..19
N_HOURS <- 13L
CLASS_SIZE_CAP <- 56L

hours_mask <- function(start, duration)
  as.integer(bitwShiftL(bitwShiftL(1L, duration) - 1L, start - FIRST_HOUR))

# Day-pattern rules for every possible set of occupied hours (2^13 masks), so a
# rule check during selection is a table lookup.
build_day_rule_tables <- function() {
  n <- 2L^N_HOURS
  bits <- vapply(0:(N_HOURS - 1L), function(b) bitwAnd(0:(n - 1L), bitwShiftL(1L, b)) != 0L, logical(n))
  run <- integer(n); gap <- integer(n); seen <- logical(n)
  straight <- rep(TRUE, n); vacant <- rep(TRUE, n)
  for (h in seq_len(N_HOURS)) {
    on <- bits[, h]
    vacant[on & seen & gap > 2L] <- FALSE        # vacant at most 2 hours straight
    run <- ifelse(on, run + 1L, 0L)
    straight[run > 4L] <- FALSE                  # at most 4 straight hours
    gap <- ifelse(on, 0L, gap + 1L)
    seen <- seen | on
  }
  lunch <- !(bits[, 4L] & bits[, 5L] & bits[, 6L])   # one free hour in 10 am-1 pm
  first <- max.col(cbind(bits, TRUE), "first"); last <- N_HOURS + 1L - max.col(cbind(bits[, N_HOURS:1], TRUE), "first")
  idle <- as.integer(pmax(0, last - first + 1L - rowSums(bits)))   # vacant hours between classes
  list(faculty = straight & lunch, section = straight & lunch & vacant, idle = idle, count = as.integer(rowSums(bits)))
}

rank_multiplier <- function(rank, admin) {
  m <- c(Instructor = 1, "Associate Professor" = 2, "Assistant Professor" = 3,
         Professor = 4, "Full Professor" = 4)[rank]
  m[is.na(m)] <- 1
  unname(m) * ifelse(admin, 2, 1)
}

build_schedule_graph <- function(data) {
  o <- as.data.frame(data$offerings[, setdiff(names(data$offerings), "meeting_patterns")])
  pat <- data$offerings$meeting_patterns
  fac <- as.data.frame(data$faculty); rooms <- as.data.frame(data$rooms)
  fc <- data$raw_data$faculty_course
  blocked <- data$time_slots[data$time_slots$time_slot_id %in% data$blocked_slots, ]
  blocked_mask <- integer(5)
  for (i in seq_len(nrow(blocked))) {
    d <- match(blocked$day[i], DAY_NAMES)
    blocked_mask[d] <- bitwOr(blocked_mask[d], hours_mask(blocked$hour_start[i], 1L))
  }

  # Points per faculty x day x hour for a preferred day and time.
  nf <- nrow(fac)
  pref_time <- array(0, c(nf, 5L, N_HOURS))
  ft <- data$raw_data$faculty_time
  for (i in seq_len(nrow(ft))) {
    f <- match(ft$Faculty[i], fac$Faculty); h <- seq.int(ft$Time_from[i], ft$Time_to[i] - 1L)
    h <- h[h >= FIRST_HOUR & h < FIRST_HOUR + N_HOURS]
    if (!is.na(f)) pref_time[f, ft$Day[i], h - FIRST_HOUR + 1L] <- 2
  }
  good_hard <- c(0, rep(5, 8), rep(0, 4))        # not 7-8 am, not 4 pm onward
  mult <- rank_multiplier(fac$academic_rank, fac$has_admin_function)

  slots <- lapply(1:4, function(d) {
    s <- expand.grid(day = 1:5, start = FIRST_HOUR:(FIRST_HOUR + N_HOURS - d))
    s$mask <- hours_mask(s$start, d)
    s <- s[bitwAnd(s$mask, blocked_mask[s$day]) == 0L, ]
    rownames(s) <- NULL
    s$hard <- vapply(s$start, function(h) sum(good_hard[h - FIRST_HOUR + seq_len(d)]), 0)
    s
  })
  time_pts <- lapply(1:4, function(d) {
    s <- slots[[d]]
    t(vapply(seq_len(nrow(s)), function(k)
      rowSums(pref_time[, s$day[k], s$start[k] - FIRST_HOUR + seq_len(d), drop = FALSE]), numeric(nf)))
  })

  key <- ifelse(is.na(o$merge_group_id), paste0("O", o$offering_id), paste0("M", o$merge_group_id))
  sec_ids <- as.character(data$sections$section_id)
  units <- lapply(unique(key), function(k) {
    i <- which(key == k); a <- i[1L]
    size <- sum(o$student_count[i])
    f <- match(intersect(fc$Faculty[fc$Course == o$course_num[a]], fac$Faculty), fac$Faculty)
    gap <- !length(f)
    if (gap) f <- match(o$faculty_num[i], fac$Faculty)[1L]   # reported as a data gap
    p <- as.integer(unlist(pat[a]))
    secs <- match(o$section_id[i], sec_ids)
    r <- which(rooms$Dept == o$Dept[a] & rooms$capacity >= size)
    npref <- vapply(f, function(x) sum(o$section_id[i] %in% fac$preferred_sections[[x]]), 0)
    # weight[slot, faculty] of a meeting, one matrix per meeting
    w <- lapply(p, function(d) {
      pts <- length(i) * (time_pts[[d]][, f, drop = FALSE] + if (o$is_hard[a]) slots[[d]]$hard else 0)
      pts <- sweep(pts, 2L, 2 * d * npref, "+")
      length(i) * 100 * d + sweep(pts, 2L, mult[f], "*")
    })
    list(key = k, offerings = o$offering_id[i], secs = secs, course = o$course_num[a],
         dept = o$Dept[a], hard = isTRUE(o$is_hard[a]), lab = isTRUE(o$is_lab[a]),
         units_hours = sum(p), pattern = p, facs = f, rooms = r, weight = w, size = size, gap = gap)
  })
  bad <- vapply(units, function(u) !length(u$rooms) || !length(u$facs), NA)
  if (any(bad)) stop("No feasible room or faculty for: ", paste(vapply(units[bad], `[[`, "", "key"), collapse = ", "))
  n_vertices <- sum(vapply(units, function(u)
    sum(vapply(u$pattern, function(d) nrow(slots[[d]]), 0L)) * length(u$facs) * length(u$rooms), 0))
  G <- list(units = units, slots = slots, rules = build_day_rule_tables(), blocked = blocked_mask,
            n_units = length(units), n_vertices = n_vertices,
            hours = vapply(units, `[[`, 0L, "units_hours"), fac = fac, rooms = rooms,
            section_ids = sec_ids, fte = as.integer(fac$FTE), cap = as.integer(fac$max_workload), wait = as.integer(fac$max_waiting_hours),
            # Admin faculty: hours inside the 9-hour reporting time stay within the
            # FTE, so all overload falls outside of it.
            report = ifelse(is.na(fac$reporting_start), 0L, hours_mask(ifelse(is.na(fac$reporting_start), 7L, fac$reporting_start), 9L)),
            quota = as.integer(fac$FTE), multiplier = mult, course = vapply(units, `[[`, 0L, "course"),
            hard = vapply(units, `[[`, NA, "hard"),
            n_meet = lengths(lapply(units, `[[`, "pattern")),
            by_section = split(rep(seq_along(units), lengths(lapply(units, `[[`, "secs"))),
                               factor(unlist(lapply(units, `[[`, "secs")), levels = seq_along(sec_ids))))
  message(sprintf("Vertex-weighted graph: %s vertices, %d classes to schedule, %d section-hours.",
                  format(n_vertices, big.mark = ","), G$n_units, sum(o$total_units)))
  G
}

# 0/1 adjacency matrix for a table of class vertices.  An entry is 1 only when
# both classes can be in one schedule.  Rows of one merged class are compatible.
build_adjacency_matrix <- function(nodes, data) {
  n <- nrow(nodes)
  mg <- data$offerings$merge_group_id[match(nodes$offering_id, data$offerings$offering_id)]
  same <- function(x) outer(x, x, function(a, b) !is.na(a) & !is.na(b) & a == b)
  s <- nodes$hour_start; e <- nodes$hour_end
  overlap <- same(nodes$day) & outer(s, e, "<") & outer(e, s, ">")
  joint <- same(mg) & same(nodes$meeting_idx)
  same_class <- same(nodes$offering_id) | same(mg)
  bad <- (overlap & (same(nodes$section_id) | ((same(nodes$faculty_id) | same(nodes$room_id)) & !joint))) |
    (same(nodes$offering_id) & same(nodes$meeting_idx)) |
    (same_class & !joint & same(nodes$day)) |
    (same_class & (!same(nodes$faculty_id) | !same(nodes$room_id))) |
    (joint & !(same(nodes$day) & same(s)))
  A <- matrix(as.integer(!bad), n, n); diag(A) <- 0L
  dimnames(A) <- list(nodes$node_id, nodes$node_id)
  A
}
message("02_graph_construction.R loaded.")
