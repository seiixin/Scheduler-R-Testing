# Automated Class Scheduling System

Gumagawa ng class schedule ng TUP Cavite gamit ang Genetic Algorithm (GA), Ant Colony Optimization (ACO) at Simulated Annealing (SA), at pinaghahambing ang tatlo. Batayan ang `.readme/revised-proposal.md`.

Ang algorithm mismo ang gumagawa ng kumpletong schedule. Wala nang hiwalay na repair scheduler.

## Paano patakbuhin

Buksan ang PowerShell sa project folder. Kailangan ang `files/Scheduling.xlsx`.

```powershell
$R = 'C:\Program Files\R\R-4.6.1\bin\Rscript.exe'
& $R --vanilla ga_scheduler.R      # outputs/ga_schedule_formatted.xlsx
& $R --vanilla aco_scheduler.R     # outputs/aco_schedule_formatted.xlsx
& $R --vanilla sa_scheduler.R      # outputs/sa_schedule_formatted.xlsx
& $R --vanilla 10_direct_verified_schedule.R   # hiwalay na pagsusuri ng tatlong workbook
& $R --vanilla 08_main_execution.R             # 35 trials bawat algorithm at ANCOVA
```

Ibang script: ang `09_generate_verified_schedule.R` ay gumagawa ng baseline na walang metaheuristic. Ang `tests/test_scheduler.R` ang automated tests.

## Laman ng workbook

| Sheet | Laman |
|---|---|
| `Schedule` | Lahat ng class meeting |
| `Constraint_Verification` | Bilang ng violations bawat rule. Dapat 0 ang lahat ng `Hard`. |
| `Constraint_Verification_Detail` | Bawat violation o hindi nasunod na preference |
| `Fitness_Breakdown` | Pinagmulan ng fitness score |
| `Faculty_Load` | Oras, overload at bakante ng bawat faculty |
| `Baseline_Parameters` | Mga configured value at status ng validation |
| `Faculty_Course_Gaps` | Mga course na walang faculty sa `FacultyCourse` |
| `Coverage` | Naka-schedule at hindi naka-schedule |
| `Irregular_Summary`, `Irregular_Enrollment` | Mga request ng irregular students at dahilan kapag hindi na-enroll |
| `Adjacency_Sample` | Adjacency matrix ng unang 60 napiling class meetings |
| `Search_History` | Fitness habang tumatakbo ang search |
| `GA_Metrics`, `ACO_Metrics`, `SA_Metrics` | Fitness, computation time, seed at parameters |

Iisang formula ang fitness ng tatlong algorithm at galing ito sa mismong exported schedule, kaya puwede silang direktang ihambing.

## Parameters

I-set bago patakbuhin ang script, halimbawa `$env:R_UPC_GA_GENERATIONS = "20"`. Kapag hindi valid ang value, default ang gagamitin at may lalabas na mensahe.

| Variable | Default | Kahulugan |
|---|---|---|
| `R_UPC_GA_POP_SIZE` | 20 | Bilang ng schedules sa population |
| `R_UPC_GA_GENERATIONS` | 40 | Bilang ng generations |
| `R_UPC_GA_CROSSOVER_RATE` | 0.88 | Tsansa ng crossover |
| `R_UPC_GA_MUTATION_RATE` | 0.02 | Bahagi ng classes na sinusubukang palitan |
| `R_UPC_GA_ELITISM` | 2 | Bilang ng pinakamagandang schedules na hindi binabago |
| `R_UPC_GA_TOURNAMENT_SIZE` | 3 | Laki ng tournament sa selection |
| `R_UPC_ACO_N_ANTS` | 10 | Bilang ng ants |
| `R_UPC_ACO_N_ITERATIONS` | 40 | Bilang ng iterations |
| `R_UPC_ACO_ALPHA` | 20 | Bigat ng class weight |
| `R_UPC_ACO_BETA` | 1 | Bigat ng pheromone |
| `R_UPC_ACO_RHO` | 0.5 | Natitirang pheromone bawat iteration |
| `R_UPC_SA_T0` | 20 | Panimulang temperature |
| `R_UPC_SA_T_MIN` | 0.5 | Minimum temperature |
| `R_UPC_SA_BETA` | 0.00002 | Cooling rate; mas maliit, mas matagal |
| `R_UPC_GA_SEED`, `R_UPC_ACO_SEED`, `R_UPC_SA_SEED` | random | Ilagay kung gustong ulitin ang isang run. Nakasulat sa metrics ang ginamit. |

Para sa `08_main_execution.R`: `R_UPC_N_TRIALS` (35), `R_UPC_WORKERS` (4 na sabay na proseso) at `R_UPC_QUICK_TEST=1` (maikling test ng script, hindi para sa report). Sa `outputs/experiment_*/` napupunta ang resulta.

## Input workbook

Kailangan ang mga sheet na `SectionCourse`, `SectionInfo`, `CourseInfo`, `DeptRoom`, `FacultyInfo`, `FacultyCourse`, `FacultyTime` at `FacultySection`. Ginagamit din ang `Irregular` at `PrefOverload` kapag mayroon.

Mga column para sa baseline parameters: `AcademicRank`, `ReportingStart` (7 o 8, para sa may admin function) at `OverloadException` sa `FacultyInfo`; `RoomCapacity` sa `DeptRoom`; `Status` sa `FacultyCourse`. Nakalista ang lahat sa sheet na `BaselineParameters`.

## Baseline parameters (pending final client validation)

| Parameter | Value |
|---|---|
| Faculty-course mappings | 93 rows na may `Status`, courses 206 at 208-214 |
| Overload exceptions | Faculty 43: 14 oras, 44: 2, 65: 3, 69: 1 (20 oras lampas sa standard limit) |
| Academic rank | Instructor ang lahat |
| Room capacity | 60 bawat room |
| Reporting time ng admin faculty | 8-5 ang faculty 3; 7-4 ang iba |

Kapag nagbago ang alinman dito, baguhin ang `files/Scheduling.xlsx` at patakbuhin ulit ang mga algorithm at ang eksperimento.

Limitado ng bakanteng upuan ang irregular students: 12,191 ang request at mga 5,700 ang upuan.
