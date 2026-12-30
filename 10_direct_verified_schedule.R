# Independent check of finished workbooks.  Reads only the Schedule sheet and
# files/Scheduling.xlsx, then recomputes violations and fitness.
# Usage: Rscript --vanilla 10_direct_verified_schedule.R [workbook.xlsx ...]
#        (default: the GA, ACO and SA workbooks in outputs/)
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
files <- commandArgs(TRUE); if (length(files)) files <- normalizePath(files)
if (!is.na(script)) setwd(dirname(normalizePath(script)))
source("01_data_loader.R")
source("r_scheduler_export_helpers.R")
if (!length(files)) files <- file.path("outputs", paste0(c("ga", "aco", "sa"), "_schedule_formatted.xlsx"))
data <- suppressMessages(read_tupc_data()); failed <- FALSE; tables <- list()
for (f in files) {
  s <- as.data.frame(readxl::read_excel(f, sheet = "Schedule")); v <- validate_r_schedule(s, data)
  sheet <- grep("_Metrics$", readxl::excel_sheets(f), value = TRUE)[1]
  m <- as.data.frame(readxl::read_excel(f, sheet = sheet)); reported <- as.numeric(m$Value[m$Metric == "Fitness score"])
  fit <- calculate_fitness(s, data)$F; hard <- sum(v$violations[v$type == "Hard"])
  ok <- hard == 0L && isTRUE(all.equal(fit, reported)); failed <- failed || !ok
  cat(sprintf("%-40s %s  meetings=%d hard=%d overload_above_limit=%d fitness=%.0f reported=%.0f\n", basename(f),
              if (ok) "PASS" else "FAIL", nrow(s), hard, v$violations[v$rule == OVERLOAD_RULE], fit, reported))
  tables[[f]] <- sort(paste(s$offering_id, s$meeting_idx, s$faculty_id, s$day, s$hour_start, s$room_id))
}
if (length(files) > 1L) for (p in combn(files, 2, simplify = FALSE))
  cat(sprintf("%s vs %s: %d of %d class meetings identical\n", basename(p[1]), basename(p[2]),
              length(intersect(tables[[p[1]]], tables[[p[2]]])), length(tables[[p[1]]])))
if (failed) quit(status = 1L)
