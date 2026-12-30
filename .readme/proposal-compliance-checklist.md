# Proposal Compliance Checklist

Basis: `revised-proposal.md`. Updated: December 30, 2026.

A ticked item is implemented and tested. An unticked item is open. Items marked **[BP]** use a baseline parameter from the table below, pending final client validation.

## A. Graph (Objective 2)
- [x] **A1** Node = day, time, section, course, faculty, room. All qualified faculty are considered.
- [x] **A2** Invalid classes are removed before the search: teaching area, department room, class size, Monday 7-8 am, Wednesday 11 am-1 pm. **[BP: faculty-course mappings, room capacity]**
- [ ] **A2b** Faculty qualification by section ("The faculty is not qualified to teach certain sections"). `FacultyInfo` has the eligibility of some faculty (educ or eng), but `SectionInfo` has no program for each section, so the two cannot be matched yet. Needed: the program of each of the 60 sections.
- [x] **A3** Adjacency matrix. All selected classes are checked to be adjacent to each other.
- [x] **A4** Meeting patterns, with the meetings of a class on different days.
- [x] **A5** Merged sections, up to 56 students per class.
- [x] **A6** Irregular students are treated as one-person sections and enrolled without conflicts while seats remain. **[BP: irregular requests]**

## B. Hard constraints during selection
- [x] **B1** At most 4 straight hours, for students and faculty.
- [x] **B2** One free hour between 10 am and 1 pm, for students and faculty.
- [x] **B3** At most 2 straight vacant hours for students.
- [x] **B4** Weekly vacant hours of faculty. **[BP: part-time limit]**
- [x] **B5** Faculty FTE as minimum and the overload limit as maximum. **[BP: overload exceptions]**
- [x] **B6** Overload of admin faculty falls outside their reporting time. **[BP: reporting time]**

## C. Weights and fitness (Objective 4)
- [x] **C1** Preferred section and preferred time, 2 points each.
- [x] **C2** Hard course outside 7-8 am and before 4 pm, 5 points.
- [x] **C3** Academic rank and admin multiplier. **[BP: academic rank]**
- [x] **C4** Penalties: consecutive hard courses, preparations, different rooms, lectures once a week.
- [x] **C5** The reported fitness is computed from the exported schedule.

## D. Algorithms (Objective 3)
- [x] **D1** Genetic Algorithm: elitism, selection, crossover, mutation.
- [x] **D2** Ant Colony Optimization: proposal probability formula, random starting pheromone, deposit of 1/rank, evaporation.
- [x] **D3** Simulated Annealing: proposal cooling formula, minimum temperature, last accepted schedule as the result.
- [x] **D4** Each algorithm builds its own complete schedule. No separate repair scheduler is used.

## E. Experiment (Objective 5)
- [x] **E1** 35 trials per algorithm. 105 of 105 finished with complete schedules and 0 hard violations.
- [x] **E2** Computation time starts after the graph is built.
- [x] **E3** ANCOVA with computation time (log) as covariate. Equal slopes (p = 0.126), normal residuals (p = 0.949) and equal variances (p = 0.278) are met.
- [x] **E4** Independent trials, each with its own seed. 105 different schedules.

## F. Outputs
- [x] **F1** GA, ACO and SA workbooks: 1,010 of 1,010 meetings scheduled, 0 hard violations, confirmed by the separate checker. **[BP: overload exceptions]**
- [x] **F2** Three different schedules. Any two share at most 4 of 1,010 meetings.
- [x] **F3** Automated tests (`tests/test_scheduler.R`) and a separate checker (`10_direct_verified_schedule.R`).
- [x] **F4** README and process flow match the current code.

## Experiment result

Source: `outputs/experiment_20261230_051002/`. The run in `experiment_20261230_040924` used the data before the baseline parameters and is superseded.

| Algorithm | Mean fitness | Mean time (s) | Adjusted mean fitness at 116 s |
|---|---|---|---|
| SA | 196,469 | 61.7 | 196,685 |
| ACO | 195,598 | 195.6 | 195,497 |
| GA | 195,315 | 198.7 | 195,200 |

H0 is rejected: fitness differs between the algorithms after adjusting for computation time, and every pairwise difference is significant (Holm-adjusted p < 0.001). The result applies to these parameter settings and this data. Times were measured with 8 trials running at once.

## Baseline parameters

The project team set these values where the source data has none, based on the client's consent to use defaults. **Status of all rows: baseline parameter, pending final client validation.** They are also listed in the `BaselineParameters` sheet of `Scheduling.xlsx` and in every output workbook.

| Parameter | Value | Basis |
|---|---|---|
| Faculty-course mappings | 93 rows for courses 206 and 208-214, marked in the `Status` column of `FacultyCourse` | Department and eligibility |
| Overload exceptions | Faculty 43: 14 h, 44: 2 h, 65: 3 h, 69: 1 h; 20 h in total above the standard limit | Smallest total that covers all classes with the listed faculty. Standard limit: 12 h, or 35 h for part-time |
| Academic rank | Instructor for all faculty (multiplier 1) | Gives no faculty an advantage |
| Room capacity | 60 seats per room | Classes are capped at 56 students |
| Admin reporting time | 8 am-5 pm for faculty 3; 7 am-4 pm for the other 19 | Faculty 1 and 3 match `FacultyTime`; the others use 7 am-4 pm |
| Part-time overload limit | 35 h | Highest value in `PrefOverload` |
| Part-time weekly vacant hours | 17 h | Same as full-time faculty |
| Irregular requests | Enrolled while seats remain | 12,191 requests, about 5,700 free seats |

When a value changes, update `Scheduling.xlsx` and run the algorithms and the experiment again.

## How the proposal is applied
- The proposal says the algorithm must not exceed the allowed overload (12 h). The 20 exception hours need the client's validation for this rule to be met.
- Irregular requests are courses the students can enrol in (proposal, Scope and Limitations), so enrolment depends on free seats.
- `FacultyTime` is a preference (2 points), not a fixed limit.
- All meetings of a class use one room, so the different-room penalty is always 0.
- Table 3.1, class 8 shows 128 points; the written formula gives 136. The system follows the formula.
