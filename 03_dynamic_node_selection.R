###############################################################################
# 03_dynamic_node_selection.R - Dynamic node selection shared by GA, ACO, SA
#
# A schedule `st` holds the selected class of every unit plus the occupied hours
# of each section, faculty and room as bit masks.  Selecting a class removes the
# vertices that are no longer adjacent, including those breaking the dynamic
# hard rules: 4 straight hours and a lunch hour (students and faculty), student
# vacant time of at most 2 hours, faculty load and weekly faculty waiting time.
#
# There is no separate repair scheduler.  When no vertex is left for a class,
# "the software must select other vertices" (proposal): classes of the blocking
# sections are released and selected again.
###############################################################################
if (!exists("build_schedule_graph")) source("02_graph_construction.R")

empty_schedule <- function(G) list(
  sec = matrix(0L, length(G$section_ids), 5L), fac = matrix(0L, nrow(G$fac), 5L),
  room = matrix(0L, nrow(G$rooms), 5L), load = integer(nrow(G$fac)),
  uf = integer(G$n_units), ur = integer(G$n_units),          # faculty, room (0 = none)
  us = matrix(0L, G$n_units, max(G$n_meet)), uw = numeric(G$n_units))   # slots, weight

sample1 <- function(x, prob = NULL) if (length(x) == 1L) x else x[sample.int(length(x), 1L, prob = prob)]

set_class <- function(st, G, u, f, r, slots) {
  U <- G$units[[u]]; w <- 0; fi <- match(f, U$facs)
  for (m in seq_along(slots)) {
    S <- G$slots[[U$pattern[m]]]; d <- S$day[slots[m]]; b <- S$mask[slots[m]]
    for (s in U$secs) st$sec[s, d] <- bitwOr(st$sec[s, d], b)
    st$fac[f, d] <- bitwOr(st$fac[f, d], b)
    st$room[r, d] <- bitwOr(st$room[r, d], b)
    w <- w + U$weight[[m]][slots[m], fi]
  }
  st$uf[u] <- f; st$ur[u] <- r; st$us[u, seq_along(slots)] <- slots; st$uw[u] <- w
  st
}

release_class <- function(st, G, u) {
  if (st$ur[u] == 0L) return(st)
  U <- G$units[[u]]; f <- st$uf[u]; r <- st$ur[u]
  for (m in seq_along(U$pattern)) {
    S <- G$slots[[U$pattern[m]]]; k <- st$us[u, m]; d <- S$day[k]; b <- S$mask[k]
    for (s in U$secs) st$sec[s, d] <- st$sec[s, d] - b
    st$fac[f, d] <- st$fac[f, d] - b
    st$room[r, d] <- st$room[r, d] - b
  }
  st$ur[u] <- 0L; st$us[u, ] <- 0L; st$uw[u] <- 0
  st
}

# Hours of faculty f inside the reporting time (0 for faculty without one).
reported_hours <- function(st, G, f) sum(G$rules$count[bitwAnd(st$fac[f, ], G$report[f]) + 1L])
class_inside <- function(G, U, f, k) sum(vapply(seq_along(k), function(m)
  G$rules$count[bitwAnd(G$slots[[U$pattern[m]]]$mask[k[m]], G$report[f]) + 1L], 0L))
reporting_ok <- function(st, G) all(vapply(which(G$report > 0L), function(f) reported_hours(st, G, f) <= G$quota[f], NA))

# Slots of meeting m still adjacent to everything selected, for faculty f.
active_slots <- function(st, G, u, m, f, used_days = integer(0), inside = 0L, section_rule = G$rules$section) {
  U <- G$units[[u]]; S <- G$slots[[U$pattern[m]]]; d <- S$day; b <- S$mask
  x <- st$fac[f, d]
  ok <- bitwAnd(x, b) == 0L & G$rules$faculty[bitwOr(x, b) + 1L]
  if (G$report[f] > 0L)                          # overload outside the reporting time
    ok <- ok & reported_hours(st, G, f) + inside + G$rules$count[bitwAnd(b, G$report[f]) + 1L] <= G$quota[f]
  idle <- G$rules$idle                           # weekly waiting time of the faculty
  short_wait <- sum(idle[st$fac[f, ] + 1L]) - idle[x + 1L] + idle[bitwOr(x, b) + 1L] <= G$wait[f]
  if (length(used_days)) ok <- ok & !(d %in% used_days)
  for (s in U$secs) {
    x <- st$sec[s, d]
    ok <- ok & bitwAnd(x, b) == 0L & section_rule[bitwOr(x, b) + 1L]
  }
  # Later classes can still fill a gap, so a long wait is avoided here and
  # settled by shorten_waiting() when all classes are selected.
  if (any(ok & short_wait)) which(ok & short_wait) else which(ok)
}

# Select vertices for all meetings of unit u (same faculty and room, different
# days).  score(u, m, f, slots, rooms) gives relative probabilities as a
# rooms x slots matrix; NULL selects uniformly.  Returns NULL when none is left.
select_class <- function(st, G, u, f, score = NULL, tries = 4L) {
  U <- G$units[[u]]; nm <- length(U$pattern)
  for (t in seq_len(tries)) {
    chosen <- integer(nm); days <- integer(0); inside <- 0L; rooms <- U$rooms
    for (m in seq_len(nm)) {
      S <- G$slots[[U$pattern[m]]]
      k <- active_slots(st, G, u, m, f, days, inside)
      if (!length(k)) break
      free <- matrix(bitwAnd(as.integer(st$room[rooms, S$day[k], drop = FALSE]), rep(S$mask[k], each = length(rooms))) == 0L,
                     length(rooms))
      j <- which(free)
      if (!length(j)) break
      p <- if (is.null(score)) NULL else score(u, m, f, k, rooms)[j]
      if (!is.null(p) && !(sum(p) > 0)) p <- NULL
      j <- sample1(j, p) - 1L
      chosen[m] <- k[j %/% length(rooms) + 1L]
      rooms <- rooms[j %% length(rooms) + 1L]
      days <- c(days, S$day[chosen[m]])
      inside <- inside + G$rules$count[bitwAnd(S$mask[chosen[m]], G$report[f]) + 1L]
    }
    if (all(chosen > 0L)) return(set_class(st, G, u, f, rooms, chosen))
    if (nm == 1L) break
  }
  NULL
}

# Starting faculty assignment within the overload limits (12 hours plus the
# exceptions in FacultyInfo).  If the limits cannot be met, the assignment with
# the least excess is used by every algorithm and validation reports the excess.
prepare_faculty <- function(G, restarts = 40L) {
  old <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
  on.exit(if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, globalenv()))
  set.seed(2025)
  h <- G$hours; facs <- lapply(G$units, `[[`, "facs"); ne <- lengths(facs); best <- NULL
  for (r in seq_len(restarts)) {
    if (!is.null(best) && best$cost == 0L) break
    uf <- integer(G$n_units); load <- integer(length(G$cap))
    todo <- order(ne, -h, runif(G$n_units)); tries <- 0L
    while (length(todo)) {
      u <- todo[1L]; todo <- todo[-1L]; fs <- facs[[u]]; tries <- tries + 1L
      over <- pmax(0L, load[fs] + h[u] - G$cap[fs])
      if (any(over == 0L) || tries > 3000L) {
        short <- load[fs] < G$fte[fs]
        f <- fs[order(over, !short, runif(length(fs)))[1L]]
      } else {
        f <- sample1(fs); own <- which(uf == f)
        for (v in own[order(-ne[own] + runif(length(own)) * 6)]) {
          uf[v] <- 0L; load[f] <- load[f] - h[v]; todo <- c(todo, v)
          if (load[f] + h[u] <= G$cap[f]) break
        }
      }
      uf[u] <- f; load[f] <- load[f] + h[u]
    }
    for (pass in 1:3) for (f in which(load < G$fte)) {
      can <- which(vapply(facs, function(x) f %in% x, NA) & uf != f)
      for (u in can[sample.int(length(can))]) if (load[f] < G$fte[f] && load[uf[u]] - h[u] >= G$fte[uf[u]]) {
        load[uf[u]] <- load[uf[u]] - h[u]; load[f] <- load[f] + h[u]; uf[u] <- f
      }
    }
    cost <- sum(pmax(0L, load - G$cap)) + sum(pmax(0L, G$fte - load))
    if (is.null(best) || cost < best$cost) best <- list(cost = cost, uf = uf, load = load)
  }
  G$cap_rule <- G$cap; G$cap <- pmax(G$cap, best$load); G$fte_rule <- G$fte; G$fte <- pmin(G$fte, best$load)
  G$base_faculty <- best$uf
  G
}

# Faculty of every unit, always within the limits: start from a valid assignment
# and apply random moves and exchanges.  `want` = preferred faculty per unit,
# `score(u)` = relative probability of each qualified faculty of unit u.
assign_faculty <- function(G, start = G$base_faculty, want = NULL, score = NULL, sweeps = 3L) {
  uf <- start; h <- G$hours
  load <- tabulate(rep(uf, h), length(G$cap))
  for (sweep in seq_len(sweeps)) for (u in sample.int(G$n_units)) {
    fs <- G$units[[u]]$facs; g <- uf[u]
    f <- if (!is.null(want)) want[u] else if (length(fs) == 1L) g else
      sample1(fs, if (is.null(score)) NULL else score(u))
    if (f == g || f == 0L) next
    if (load[f] + h[u] <= G$cap[f] && load[g] - h[u] >= G$fte[g]) {
      uf[u] <- f; load[f] <- load[f] + h[u]; load[g] <- load[g] - h[u]
    } else {                                     # exchange two classes
      v <- which(uf == f)
      v <- v[load[f] - h[v] + h[u] <= G$cap[f] & load[f] - h[v] + h[u] >= G$fte[f] &
             load[g] - h[u] + h[v] <= G$cap[g] & load[g] - h[u] + h[v] >= G$fte[g]]
      v <- v[vapply(G$units[v], function(U) g %in% U$facs, NA)]
      if (!is.null(want)) v <- v[want[v] != f]
      if (!length(v)) next
      v <- sample1(v)
      uf[u] <- f; uf[v] <- g
      load[f] <- load[f] + h[u] - h[v]; load[g] <- load[g] - h[u] + h[v]
    }
  }
  list(uf = uf, load = load)
}

change_faculty <- function(st, G, u, f) {
  g <- st$uf[u]
  if (g > 0L) st$load[g] <- st$load[g] - G$hours[u]
  st$load[f] <- st$load[f] + G$hours[u]; st$uf[u] <- f
  st
}

# Build a complete schedule.  `pref` (uf, ur, us, and `start`, a valid
# faculty assignment) gives the classes to keep
# where they are still compatible; everything else is selected dynamically.
# A selection that keeps running into dead ends is started again, each time
# keeping fewer of the inherited classes.
construct_schedule <- function(G, pref = NULL, score = NULL, faculty_score = NULL, restarts = 40L) {
  for (i in seq_len(restarts)) {
    if (!is.null(pref) && i > 1L) pref$ur[runif(G$n_units) < i / restarts] <- 0L
    if (i > restarts / 2) pref <- NULL
    st <- construct_once(G, pref, score, faculty_score)
    if (all(st$ur > 0L)) break
  }
  st
}

construct_once <- function(G, pref, score, faculty_score, max_release = 800L) {
  st <- empty_schedule(G)
  a <- if (is.null(pref)) assign_faculty(G, score = faculty_score) else
    assign_faculty(G, pref$start, pref$uf, sweeps = 2L)
  st$uf <- a$uf; st$load <- a$load
  if (!is.null(pref)) {
    for (u in sample.int(G$n_units)) {
      if (pref$ur[u] == 0L || pref$uf[u] != st$uf[u]) next
      U <- G$units[[u]]; nm <- length(U$pattern); k <- pref$us[u, seq_len(nm)]; f <- st$uf[u]
      ok <- G$report[f] == 0L || reported_hours(st, G, f) + class_inside(G, U, f, k) <= G$quota[f]
      if (ok) for (m in seq_len(nm)) {
        S <- G$slots[[U$pattern[m]]]; d <- S$day[k[m]]; b <- S$mask[k[m]]
        # vacant time is checked after all inherited classes are in place
        x <- st$sec[U$secs, d]; y <- st$fac[f, d]
        if (bitwAnd(st$room[pref$ur[u], d], b) != 0L || bitwAnd(y, b) != 0L ||
            any(bitwAnd(x, b) != 0L) || !G$rules$faculty[bitwOr(y, b) + 1L] ||
            !all(G$rules$faculty[bitwOr(x, b) + 1L])) { ok <- FALSE; break }
      }
      if (ok) st <- set_class(st, G, u, f, pref$ur[u], k)
    }
    st <- release_invalid_days(st, G)
  }
  st <- fill_schedule(st, G, score, max_release)
  if (all(st$ur > 0L)) shorten_waiting(st, G) else st
}

# Move classes of faculty above the weekly waiting limit to other vertices.
shorten_waiting <- function(st, G, tries = 1500L) {
  excess <- function(st) pmax(0, rowSums(matrix(G$rules$idle[st$fac + 1L], nrow(st$fac))) - G$wait)
  e <- excess(st)
  for (i in seq_len(tries)) {
    if (!any(e > 0)) return(st)
    f <- sample1(which(e > 0))
    new <- local_move(st, G, "relocate", sample1(which(st$uf == f)), check_wait = FALSE)
    if (is.null(new)) next
    e2 <- excess(new)
    if (sum(e2) <= sum(e)) { st <- new; e <- e2 }
  }
  for (u in which(st$uf %in% which(e > 0))) st <- release_class(st, G, u)   # not valid: start again
  st
}

faculty_wait_ok <- function(st, G) rowSums(matrix(G$rules$idle[st$fac + 1L], nrow(st$fac))) <= G$wait

section_days_ok <- function(st, G) matrix(G$rules$section[st$sec + 1L], nrow(st$sec))

release_invalid_days <- function(st, G) {
  repeat {
    bad <- which(!section_days_ok(st, G), arr.ind = TRUE)
    if (!nrow(bad)) return(st)
    us <- G$by_section[[bad[1L, 1L]]]; us <- us[st$ur[us] > 0L]
    on_day <- us[vapply(us, function(u) bad[1L, 2L] %in% unit_days(st, G, u), NA)]
    st <- release_class(st, G, sample1(on_day))
  }
}

unit_days <- function(st, G, u) {
  p <- G$units[[u]]$pattern
  vapply(seq_along(p), function(m) G$slots[[p[m]]]$day[st$us[u, m]], 0L)
}

fill_schedule <- function(st, G, score, max_release) {
  todo <- which(st$ur == 0L)
  nsec <- lengths(lapply(G$units, `[[`, "secs"))
  # Classes of 9 hours or more (three long meetings) first, then longest meetings, random within equal length.
  arrange <- function(x) x[order(-(G$hours[x] >= 9L), -(nsec[x] > 1L), -vapply(G$units[x], function(U) max(U$pattern), 0L), runif(length(x)))]
  todo <- arrange(todo); released <- 0L; fails <- integer(G$n_units)
  while (length(todo) && released < max_release) {
    u <- todo[1L]; U <- G$units[[u]]
    new <- select_class(st, G, u, st$uf[u], score)
    if (is.null(new)) {                          # other qualified faculty
      fs <- setdiff(U$facs, st$uf[u])
      fs <- fs[st$load[fs] + G$hours[u] <= G$cap[fs]]
      if (st$load[st$uf[u]] - G$hours[u] < G$fte[st$uf[u]]) fs <- integer(0)
      for (f in fs[sample.int(length(fs))]) {
        new <- select_class(change_faculty(st, G, u, f), G, u, f, score, 1L)
        if (!is.null(new)) break
      }
    }
    if (!is.null(new)) { st <- new; todo <- todo[-1L]; next }
    # Nothing left: release the section's classes; after repeated failures also
    # those sharing the faculty or the rooms.
    fails[u] <- fails[u] + 1L
    out <- unlist(G$by_section[U$secs])
    if (fails[u] %% 3L == 0L) out <- c(out, which(st$uf == st$uf[u]))
    if (fails[u] %% 5L == 0L) { v <- which(st$ur %in% U$rooms); out <- c(out, v[runif(length(v)) < .3]) }
    out <- unique(out[st$ur[out] > 0L])
    for (v in out) st <- release_class(st, G, v)
    before <- st$ur; st <- release_invalid_days(st, G)
    out <- c(out, which(before > 0L & st$ur == 0L))
    released <- released + length(out)
    todo <- unique(c(u, arrange(c(out, todo[-1L]))))
  }
  st
}

# Replace one or more selected classes by other vertices (SA neighbor, GA
# mutation).  Returns NULL when the result would break a hard constraint.
MOVE_TYPES <- c("relocate", "swap", "exchange", "remove")
local_move <- function(st, G, type = sample(MOVE_TYPES, 1L, prob = c(.4, .2, .2, .2)),
                       u = sample.int(G$n_units, 1L), check_wait = TRUE) {
  U <- G$units[[u]]; g <- st$uf[u]
  if (type == "relocate") {                      # other day, time or room
    st <- select_class(release_class(st, G, u), G, u, g, NULL, 2L); out <- u
  } else if (type == "remove") {                 # drop classes of a section, refill
    own <- G$by_section[[sample1(U$secs)]]; out <- unique(c(u, own[sample.int(length(own), min(2L, length(own)))]))
    for (v in out) st <- release_class(st, G, v)
    for (v in out[sample.int(length(out))]) {
      st <- select_class(st, G, v, st$uf[v], NULL, 2L)
      if (is.null(st)) return(NULL)
    }
  } else {                                       # other faculty, same time if possible
    fs <- setdiff(U$facs, g); if (!length(fs)) return(NULL)
    f <- sample1(fs); h <- G$hours; out <- u
    if (type == "exchange") {                    # trade classes between two faculty
      v <- which(st$uf == f)
      v <- v[vapply(G$units[v], function(X) g %in% X$facs, NA)]
      v <- v[st$load[f] - h[v] + h[u] <= G$cap[f] & st$load[f] - h[v] + h[u] >= G$fte[f] &
             st$load[g] - h[u] + h[v] <= G$cap[g] & st$load[g] - h[u] + h[v] >= G$fte[g]]
      if (!length(v)) return(NULL)
      out <- c(u, sample1(v))
    } else if (st$load[f] + h[u] > G$cap[f] || st$load[g] - h[u] < G$fte[g]) return(NULL)
    old <- lapply(out, function(x) list(r = st$ur[x], k = st$us[x, seq_len(G$n_meet[x])]))
    for (x in out) st <- release_class(st, G, x)
    st <- change_faculty(st, G, u, f)
    if (length(out) == 2L) st <- change_faculty(st, G, out[2L], g)
    for (i in seq_along(out)) {
      x <- out[i]; fx <- st$uf[x]; k <- old[[i]]$k
      free <- all(vapply(seq_along(k), function(m) {
        T <- G$slots[[G$units[[x]]$pattern[m]]]
        k[m] %in% active_slots(st, G, x, m, fx) && bitwAnd(st$room[old[[i]]$r, T$day[k[m]]], T$mask[k[m]]) == 0L
      }, NA)) && (G$report[fx] == 0L || reported_hours(st, G, fx) + class_inside(G, G$units[[x]], fx, k) <= G$quota[fx])
      st <- if (free) set_class(st, G, x, fx, old[[i]]$r, k) else select_class(st, G, x, fx, NULL, 2L)
      if (is.null(st)) return(NULL)
    }
  }
  if (is.null(st)) return(NULL)
  secs <- unique(unlist(lapply(G$units[out], `[[`, "secs")))
  if (all(G$rules$section[st$sec[secs, ] + 1L]) && (!check_wait || all(faculty_wait_ok(st, G)))) st else NULL
}

is_complete <- function(st, G) all(st$ur > 0L) && all(section_days_ok(st, G)) && all(faculty_wait_ok(st, G)) && reporting_ok(st, G)

# One row per offering meeting, ready for validation, scoring and export.
schedule_table <- function(st, G, data) {
  rows <- lapply(which(st$ur > 0L), function(u) {
    U <- G$units[[u]]; nm <- length(U$pattern); no <- length(U$offerings)
    k <- st$us[u, seq_len(nm)]
    data.frame(offering_id = rep(U$offerings, each = nm), meeting_idx = rep(seq_len(nm), no),
               faculty_id = G$fac$faculty_id[st$uf[u]], room_id = G$rooms$room_id[st$ur[u]],
               day = DAY_NAMES[rep(mapply(function(d, x) G$slots[[d]]$day[x], U$pattern, k), no)],
               hour_start = rep(mapply(function(d, x) G$slots[[d]]$start[x], U$pattern, k), no),
               duration = rep(U$pattern, no))
  })
  s <- do.call(rbind, rows); o <- data$offerings; i <- match(s$offering_id, o$offering_id)
  s$hour_end <- s$hour_start + s$duration
  s$course_code <- o$course_code[i]; s$section_id <- o$section_id[i]; s$Dept <- o$Dept[i]
  s$student_count <- o$student_count[i]
  s$room_cap <- data$rooms$capacity[match(s$room_id, data$rooms$room_id)]
  s
}
message("03_dynamic_node_selection.R loaded.")
