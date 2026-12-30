###############################################################################
# 01_data_loader.R — Data Loading & Synthetic Data Generation for TUPC UCTP
# SY 2025-2026 First Semester
###############################################################################

require_packages <- function(pkgs) {
  lib_dir <- Sys.getenv("R_UPC_LIBDIR", unset = file.path(getwd(), "R_libs"))
  if (!dir.exists(lib_dir)) {
    dir.create(lib_dir, showWarnings = FALSE, recursive = TRUE)
  }
  if (!(lib_dir %in% .libPaths())) {
    .libPaths(c(lib_dir, .libPaths()))
  }
  for (p in pkgs) {
    if (!requireNamespace(p, quietly = TRUE)) {
      install.packages(p,
                       repos = "https://cloud.r-project.org",
                       quiet = TRUE,
                       lib = .libPaths()[1])
    }
    library(p, character.only = TRUE, quietly = TRUE)
  }
}

require_packages(c("dplyr", "tidyr", "stringr", "readxl"))

generate_meeting_patterns <- function(total_units, is_lab = FALSE) {
  if (is_lab) {
    if (total_units == 3)  return(list(c(3)))
    if (total_units == 6)  return(list(c(3, 3)))
    if (total_units == 9)  return(list(c(3, 3, 3)))
    if (total_units == 12) return(list(c(4, 4, 4)))
    return(list(c(total_units)))
  } else {
    if (total_units <= 2) return(list(c(total_units)))
    if (total_units == 3) return(list(c(2, 1), c(3)))
    if (total_units == 4) return(list(c(2, 2), c(3, 1), c(4)))
    if (total_units == 5) return(list(c(3, 2), c(4, 1)))
    return(list(c(total_units)))
  }
}

# The client workbook's w/admin(0)_or_none(1) field is a three-way
# classification: 0 = with administrative duties, 1 = full time, 2 = part
# time.  Derived fields keep the limit interpretation consistent everywhere.
apply_faculty_scheduling_rules <- function(faculty) {
  admin_flag <- if ("AdminFlag" %in% names(faculty)) as.integer(faculty$AdminFlag) else
    dplyr::case_when(faculty$category == 0L ~ 0L, faculty$category == 2L ~ 2L, TRUE ~ 1L)
  faculty$AdminFlag <- admin_flag
  faculty$category <- dplyr::case_when(admin_flag == 0L ~ 0L, admin_flag == 1L ~ 1L,
                                        admin_flag == 2L ~ 2L, TRUE ~ 1L)
  faculty$category_label <- c("With Admin", "Full-Time", "Part-Time")[faculty$category + 1L]
  faculty$has_admin_function <- faculty$category == 0L
  faculty$FTE <- as.integer(faculty$FTE)
  faculty$min_teaching_hours <- faculty$FTE
  # Proposal, "Overload": at most 12 overload hours for full-time faculty and
  # faculty with administrative function.  Part-time faculty have no FTE; 35 is
  # the maximum the client lists for them in the PrefOverload sheet.
  # FacultyInfo column OverloadException adds hours for named faculty.
  if (!"overload_exception" %in% names(faculty)) faculty$overload_exception <- 0L
  faculty$standard_overtime_hours <- ifelse(faculty$category == 2L, 35L, 12L)
  faculty$max_overtime_hours <- faculty$standard_overtime_hours + faculty$overload_exception
  faculty$max_workload <- faculty$FTE + faculty$max_overtime_hours
  # Weekly vacant hours between classes.  The proposal asks to lessen this for
  # part-time faculty without a number, so they get the full-time limit.
  faculty$max_waiting_hours <- dplyr::case_when(faculty$category == 0L ~ 50L - faculty$FTE,
                                                 TRUE ~ 17L)
  faculty
}

faculty_schedule_rule_summary <- function(schedule, data) {
  faculty <- data$faculty
  total_hours <- setNames(numeric(nrow(faculty)), as.character(faculty$faculty_id))
  if (nrow(schedule)) {
    scheduled <- rowsum(as.numeric(schedule$duration), as.character(schedule$faculty_id), reorder = FALSE)
    matched_faculty <- intersect(rownames(scheduled), names(total_hours))
    total_hours[matched_faculty] <- scheduled[matched_faculty, 1]
  }
  waiting <- setNames(numeric(nrow(faculty)), names(total_hours))
  if (nrow(schedule)) for (day_schedule in split(schedule, paste(schedule$faculty_id, schedule$day, sep = "|"))) {
    fid <- as.character(day_schedule$faculty_id[1])
    waiting[fid] <- waiting[fid] + max(0, max(day_schedule$hour_end) - min(day_schedule$hour_start) - sum(day_schedule$duration))
  }
  overtime <- total_hours[as.character(faculty$faculty_id)] - as.numeric(faculty$FTE)
  waiting_limit <- as.numeric(faculty$max_waiting_hours)
  data.frame(faculty_id = faculty$faculty_id, classification = faculty$category_label,
             FTE = as.numeric(faculty$FTE), teaching_hours = unname(total_hours[as.character(faculty$faculty_id)]),
             overtime = overtime, standard_limit = as.numeric(faculty$standard_overtime_hours),
             baseline_exception = as.numeric(faculty$overload_exception), max_overtime = as.numeric(faculty$max_overtime_hours),
             total_waiting_time = unname(waiting[as.character(faculty$faculty_id)]),
             max_waiting_time = waiting_limit, stringsAsFactors = FALSE)
}

# files/Scheduling.xlsx is the only data source.  A missing workbook is an error:
# results must never come from generated data.
read_tupc_data <- function(workbook = file.path("files", "Scheduling.xlsx")) {
  if (!file.exists(workbook)) stop("Input workbook not found: ", workbook)
  build_workbook_tupc_data(workbook, file.path("files", "Section Course Not Included.xlsx"),
                           file.path("files", "Faculty Load Comments.xlsx"))
}

# Build operational data directly from the revised client workbooks.
build_workbook_tupc_data <- function(workbook, omitted_workbook, load_comments_workbook) {
  read_sheet <- function(sheet) as_tibble(readxl::read_excel(workbook, sheet = sheet, guess_max = 1e5))
  section_course <- read_sheet("SectionCourse") %>% transmute(Section = as.integer(Section), Course = as.integer(Course))
  omitted <- if (file.exists(omitted_workbook)) {
    as_tibble(readxl::read_excel(omitted_workbook)) %>% transmute(Section = as.integer(Section), Course = as.integer(Course))
  } else tibble(Section = integer(), Course = integer())
  # The omitted workbook adds offerings; duplicates are mappings to the same
  # offering and must never create a second class.
  section_course <- bind_rows(section_course, omitted) %>% distinct(Section, Course, .keep_all = TRUE)
  section_info <- read_sheet("SectionInfo") %>% transmute(Section = as.integer(Section), student_count = as.integer(NoOfStudents))
  course_info <- read_sheet("CourseInfo")
  dept_room <- read_sheet("DeptRoom") %>% 
    { if (!"RoomCapacity" %in% names(.)) .$RoomCapacity <- 60L; . } %>%
    transmute(Dept = as.integer(Dept), No_of_Rooms = as.integer(No_of_Rooms), RoomCapacity = as.integer(RoomCapacity))
  faculty_info <- read_sheet("FacultyInfo") %>%
    { if (!"AcademicRank" %in% names(.)) .$AcademicRank <- NA_character_
      if (!"ReportingStart" %in% names(.)) .$ReportingStart <- NA_integer_
      if (!"OverloadException" %in% names(.)) .$OverloadException <- 0L; . } %>%
    transmute(Faculty = as.integer(Faculty), FTE = as.integer(FTE), AdminFlag = as.integer(`w/admin(0)_or_none(1)`),
              eligibility = as.character(eligibility), academic_rank = as.character(AcademicRank),
              reporting_start = ifelse(AdminFlag == 0L, coalesce(as.integer(ReportingStart), 7L), NA_integer_),
              overload_exception = coalesce(as.integer(OverloadException), 0L))
  faculty_course <- read_sheet("FacultyCourse") %>%
    { .[, 1:2, drop = FALSE] } %>%
    setNames(c("Faculty", "Course")) %>%
    transmute(Faculty = as.integer(Faculty), Course = as.integer(Course)) %>%
    distinct()
  faculty_time <- read_sheet("FacultyTime") %>% transmute(Faculty = as.integer(Faculty), Day = as.integer(Day), Time_from = as.integer(Time_from), Time_to = as.integer(Time_to))
  sheets <- readxl::excel_sheets(workbook)
  irregular <- if ("Irregular" %in% sheets) read_sheet("Irregular") %>%
    transmute(Student = as.integer(Student), Course = as.integer(Course)) %>% distinct() else
      tibble(Student = integer(), Course = integer())
  pref_overload <- if ("PrefOverload" %in% sheets) read_sheet("PrefOverload") %>%
    transmute(Faculty = as.integer(Faculty), Min_OT = as.integer(Min_OT), Max_OT = as.integer(Max_OT)) else
      tibble(Faculty = integer(), Min_OT = integer(), Max_OT = integer())
  baseline <- if ("BaselineParameters" %in% sheets) as.data.frame(read_sheet("BaselineParameters")) else NULL
  faculty_section <- read_sheet("FacultySection") %>% transmute(Faculty = as.integer(Faculty), Section = as.integer(Section)) %>% distinct()
  load_comments <- if (file.exists(load_comments_workbook)) as_tibble(readxl::read_excel(load_comments_workbook)) else tibble()

  days <- c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday")
  # 19:00 is the last possible one-hour start; every selected meeting ends no
  # later than 20:00.  This is intentionally not a preference.
  time_slots <- expand.grid(day = days, hour_start = 7:19, stringsAsFactors = FALSE) %>%
    as_tibble() %>% mutate(time_slot_id = row_number(), hour_end = hour_start + 1L)
  blocked_slots <- time_slots %>%
    filter(
      (day == "Monday" & hour_start == 7L) |
        (day == "Wednesday" & hour_start %in% c(11L, 12L))
    ) %>%
    pull(time_slot_id)
  if (length(blocked_slots)) {
    message(sprintf("Blocked %d reserved time slot(s): Mon 07-08 (Flag ceremony) + Wed 11-13 (Campus break).",
                    length(blocked_slots)))
  }
  courses <- course_info %>% transmute(
    Course = as.integer(Course), course_code = paste0("C", str_pad(Course, 4, pad = "0")),
    HrsPerWeek = as.integer(HrsPerWeek), total_units = as.integer(HrsPerWeek),
    is_lab = as.integer(`Lab.1_Lec.2`) == 1L, is_hard = as.integer(Difficulty) >= 2L,
    Dept = as.integer(Dept), room_type_required = "DepartmentRoom",
    requires_twice_weekly = as.integer(HrsPerWeek) == 3L & as.integer(`Lab.1_Lec.2`) != 1L
  )
  sections <- section_info %>% mutate(
    section_id = paste0("SEC", str_pad(Section, 4, pad = "0")), program = "Unspecified",
    college = "Unspecified", year_level = NA_integer_, is_irregular = FALSE
  )
  # Rooms are departmental inventory, not interchangeable campus rooms.  The
  # capacity is the baseline parameter DeptRoom$RoomCapacity.
  rooms <- bind_rows(lapply(seq_len(nrow(dept_room)), function(i) tibble(
    room_id = paste0("D", str_pad(dept_room$Dept[i], 2, pad = "0"), "-R", str_pad(seq_len(dept_room$No_of_Rooms[i]), 2, pad = "0")),
    room_name = paste0("Department ", dept_room$Dept[i], " Room ", seq_len(dept_room$No_of_Rooms[i])),
    Dept = dept_room$Dept[i], room_type = "DepartmentRoom", capacity = dept_room$RoomCapacity[i]
  )))
  faculty <- faculty_info %>% mutate(
    faculty_id = paste0("FAC", str_pad(Faculty, 3, pad = "0")),
    # Optional FacultyInfo column "AcademicRank".  Until the client supplies it,
    # everyone is an Instructor (multiplier 1).
    academic_rank = ifelse(is.na(academic_rank), "Instructor", academic_rank),
    category = case_when(AdminFlag == 0L ~ 0L, AdminFlag == 1L ~ 1L, AdminFlag == 2L ~ 2L, TRUE ~ 1L),
    category_label = c("With Admin", "Full-Time", "Part-Time")[category + 1L],
    has_admin_function = AdminFlag == 0L, max_workload = as.integer(FTE),
    max_idle_hours = 0L
  )
  faculty <- apply_faculty_scheduling_rules(faculty)
  # Same "SEC0001" format as sections$section_id (raw numbers never matched).
  faculty$preferred_sections <- lapply(faculty$Faculty, function(f)
    paste0("SEC", str_pad(faculty_section$Section[faculty_section$Faculty == f], 4, pad = "0")))
  # Preferred day/time lives in raw_data$faculty_time (survey sheet FacultyTime).
  # Faculty absent from that sheet stated no preference and earn no time bonus.

  pairs <- section_course %>% inner_join(courses, by = "Course") %>% inner_join(sections %>% select(Section, section_id, student_count), by = "Section")
  # Assign qualified instructors while balancing weekly hours.  FacultyCourse
  # is authoritative eligibility; FacultySection is used as a tie-breaker,
  # not an exclusion, because the revised omissions may extend a load.
  #
  # Data-gap guard: courses required by SectionCourse but absent from
  # FacultyCourse used to fall back to the FULL faculty pool, which produced
  # schedules where faculty taught courses outside their qualification list
  # (client-reported defect).  For those courses the fallback pool is now
  # narrowed to faculty whose eligibility (educ/eng) matches the dominant
  # eligibility of faculty already teaching that department's courses,
  # preferring faculty who already teach inside the same department.  Such
  # offerings are flagged faculty_assignment_gap = TRUE and are surfaced in
  # the export (Faculty_Course_Gaps sheet) so the data gap stays visible
  # instead of silently passing validation.
  if (!"eligibility" %in% names(faculty)) faculty$eligibility <- NA_character_
  course_dept <- setNames(courses$Dept, courses$Course)
  fac_elig <- setNames(as.character(faculty$eligibility), faculty$Faculty)
  fac_elig[is.na(fac_elig)] <- ""
  fc_dept <- faculty_course %>%
    dplyr::inner_join(dplyr::distinct(courses, Course, Dept), by = "Course")
  dept_ids <- sort(unique(as.integer(courses$Dept)))
  dept_modal_elig <- setNames(rep("", length(dept_ids)), as.character(dept_ids))
  elig_pairs <- paste(fc_dept$Dept, fac_elig[as.character(fc_dept$Faculty)], sep = "|")
  elig_pairs <- elig_pairs[!endsWith(elig_pairs, "|")]
  if (length(elig_pairs)) {
    tab <- table(elig_pairs)
    for (d in dept_ids) {
      keys <- names(tab)[startsWith(names(tab), paste0(d, "|"))]
      if (length(keys))
        dept_modal_elig[[as.character(d)]] <- sub("^[^|]+\\|", "", keys[which.max(tab[keys])])
    }
  }
  dept_faculty <- split(fc_dept$Faculty, fc_dept$Dept)
  running_load <- setNames(rep(0L, nrow(faculty)), faculty$Faculty)
  pick_faculty <- function(course, section, hours) {
    eligible <- faculty_course$Faculty[faculty_course$Course == course]
    eligible <- intersect(eligible, faculty$Faculty)
    eligible <- eligible[!is.na(eligible)]
    gap <- FALSE
    if (!length(eligible)) {
      gap <- TRUE
      dept <- course_dept[[as.character(course)]]
      dept <- if (is.null(dept) || is.na(dept)) NA_integer_ else dept
      elig_key <- dept_modal_elig[[as.character(dept)]]
      elig_key <- if (is.null(elig_key) || is.na(elig_key)) "" else elig_key
      pool <- faculty$Faculty[fac_elig[as.character(faculty$Faculty)] == elig_key & elig_key != ""]
      dept_facs <- dept_faculty[[as.character(dept)]]
      if (length(dept_facs)) {
        in_dept <- intersect(pool, dept_facs)
        if (length(in_dept)) pool <- in_dept
      }
      # FacultySection is historical context, not a hard qualification list.
      # Restricting to it concentrated the revised workload on a few faculty.
      if (!length(pool)) pool <- faculty$Faculty
      eligible <- pool
      message(sprintf(
        "  [faculty-gap] course %s (dept %s) has no FacultyCourse entry; assigning from %s-eligible department pool",
        course, dept, if (nzchar(elig_key)) elig_key else "unrestricted"))
    }
    pool <- eligible
    caps <- faculty$max_workload[match(pool, faculty$Faculty)]
    under_cap <- pool[running_load[as.character(pool)] + hours <= caps]
    if (length(under_cap)) pool <- under_cap
    # Guard: if pool is still empty (all faculty over max_workload), fall back
    # to the least-loaded faculty from the full eligible set so that assigned[i]
    # is never NA (which would produce a "FACNA" faculty_id).
    if (!length(pool)) pool <- eligible
    list(faculty = pool[which.min(running_load[as.character(pool)] / pmax(1, caps[match(pool, eligible)]))],
         gap = gap)
  }
  pairs <- pairs %>% arrange(desc(HrsPerWeek), Course, Section)
  assigned <- integer(nrow(pairs))
  gap_flags <- logical(nrow(pairs))
  for (i in seq_len(nrow(pairs))) {
    pick <- pick_faculty(pairs$Course[i], pairs$Section[i], pairs$HrsPerWeek[i])
    assigned[i] <- pick$faculty
    gap_flags[i] <- pick$gap
    running_load[as.character(assigned[i])] <- running_load[as.character(assigned[i])] + pairs$HrsPerWeek[i]
  }
  offerings <- pairs %>% mutate(
    offering_id = row_number(), course_num = Course, section_num = Section, faculty_num = assigned,
    faculty_id = paste0("FAC", str_pad(assigned, 3, pad = "0")),
    faculty_assignment_gap = gap_flags,
    meeting_patterns = lapply(seq_len(n()), function(i) generate_meeting_patterns(total_units[i], is_lab[i])[[1]])
  ) %>% select(offering_id, course_code, course_num, section_id, section_num, faculty_id, faculty_num,
               faculty_assignment_gap,
               total_units, is_lab, is_hard, room_type_required, requires_twice_weekly, Dept, meeting_patterns,
               student_count)

  ############################################################
  # Merge Groups: Offerings with same (course_num, faculty_num, Dept,
  # total_units, is_lab) and combined student_count <= 49 can be taught
  # as a single merged class (same time, room, faculty).  Assign
  # merge_group_id greedily so all offerings in the same group must share
  # one schedule row.
  ############################################################
  MERGE_CAP_STUDENTS <- 56L
  offerings$merge_group_id <- NA_integer_
  next_mgid <- 1L
  mg_keys <- paste(offerings$course_num, offerings$faculty_num, offerings$Dept,
                   offerings$total_units, offerings$is_lab, sep = "|")
  for (k in unique(mg_keys)) {
    idx <- which(mg_keys == k)
    if (length(idx) <= 1L) next
    # Pack greedily by largest-section-first to fill caps effectively.
    sub <- offerings[idx, c("offering_id", "student_count")] %>% arrange(desc(student_count))
    bins <- integer(nrow(sub))
    bin_sizes <- integer(0)
    for (si in seq_len(nrow(sub))) {
      placed <- FALSE
      for (bi in seq_along(bin_sizes)) {
        if (bin_sizes[bi] + sub$student_count[si] <= MERGE_CAP_STUDENTS) {
          bin_sizes[bi] <- bin_sizes[bi] + sub$student_count[si]
          bins[si] <- bi
          placed <- TRUE
          break
        }
      }
      if (!placed) {
        bin_sizes <- c(bin_sizes, sub$student_count[si])
        bins[si] <- length(bin_sizes)
      }
    }
    for (bi in unique(bins)) {
      mems <- sub$offering_id[bins == bi]
      if (length(mems) <= 1L) next
      offerings$merge_group_id[offerings$offering_id %in% mems] <- next_mgid
      next_mgid <- next_mgid + 1L
    }
  }
  n_merged <- sum(!is.na(offerings$merge_group_id))
  n_groups <- length(unique(na.omit(offerings$merge_group_id)))
  message(sprintf("Merge groups created: %d (covers %d offerings, max merged capacity = %d students)",
                  n_groups, n_merged, MERGE_CAP_STUDENTS))

  # ── Faculty-course data gap summary ────────────────────────────────────────
  # Report (do not hide) offerings whose course had no FacultyCourse entry:
  # these faculty assignments are department-eligibility-based substitutes,
  # not qualifications, and remain visible in every export.
  gap_idx <- which(offerings$faculty_assignment_gap %in% TRUE)
  gap_offerings <- if (length(gap_idx)) offerings[gap_idx, , drop = FALSE] else offerings[0, , drop = FALSE]
  faculty_assignment_gaps <- if (nrow(gap_offerings)) {
    as.data.frame(gap_offerings %>% dplyr::group_by(course_num, Dept) %>%
      dplyr::summarise(
        offerings = dplyr::n(),
        sections = paste(sort(unique(section_num)), collapse = ", "),
        assigned_faculty = paste(sort(unique(faculty_num)), collapse = ", "),
        reason = "No FacultyCourse entry in Scheduling.xlsx; assigned from department eligibility pool",
        .groups = "drop"))
  } else {
    data.frame(course_num = integer(), Dept = integer(), offerings = integer(),
               sections = character(), assigned_faculty = character(),
               reason = character())
  }
  if (nrow(faculty_assignment_gaps)) {
    message(sprintf(
      "FacultyCourse data gaps: %d course(s) [%s] covering %d offering(s) were assigned from department eligibility pools — add the missing FacultyCourse rows to remove these substitute assignments.",
      nrow(faculty_assignment_gaps),
      paste(faculty_assignment_gaps$course_num, collapse = ", "),
      nrow(gap_offerings)))
  }
  list(time_slots = time_slots, blocked_slots = blocked_slots, courses = courses, sections = sections,
       faculty = faculty, rooms = rooms, offerings = offerings,
       faculty_assignment_gaps = faculty_assignment_gaps,
       raw_data = list(section_course = section_course, omitted_section_course = omitted, section_info = section_info,
                       dept_room = dept_room, faculty_course = faculty_course, faculty_time = faculty_time,
                       baseline_parameters = baseline, irregular = irregular, pref_overload = pref_overload,
                       faculty_load_comments = load_comments, section_mapping = sections %>% select(Section, section_id)))
}

message("01_data_loader.R loaded. Call read_tupc_data() to load data.")
