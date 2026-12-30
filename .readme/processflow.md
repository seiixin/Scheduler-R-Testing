# Process flow ng system (kasalukuyang code)

Batayan: `revised-proposal.md`. Pinalitan nito ang dating flow na may hiwalay na repair scheduler.

```text
files/Scheduling.xlsx
        |
01_data_loader.R              basahin ang data, i-merge ang maliliit na section (hanggang 56 students)
        |
02_graph_construction.R       buong vertex-weighted graph (mga 2.8 milyong classes)
        |                     tinatanggal agad: maling faculty, course, room; Mon 7-8; Wed 11-1
        |
03_dynamic_node_selection.R   pagpili ng classes; bawat pili ay nag-aalis ng vertices na hindi na adjacent
        |
   +----+--------------+----------------------+     dito nagsisimula at natatapos ang computation time
   |                   |                      |
05 GA               06 ACO                 07 SA
   |                   |                      |
   +-------------------+----------------------+
        |
04_fitness_calculation.R      fitness ng mismong schedule na ie-export
        |
r_scheduler_export_helpers.R  hiwalay na validation, irregular students, Excel
```

**Walang repair scheduler.** Kapag wala nang mapipiling vertex para sa isang class, binibitawan ang mga
classes na humaharang at pumipili ulit, gaya ng nasa proposal ("the software must select other vertices").
Bahagi ito ng dynamic node selection na ginagamit ng tatlong algorithms sa parehong paraan.

## Hard constraints habang pumipili
- Walang overlap sa section, faculty at room
- Hindi lalampas sa 4 na sunod-sunod na oras (students at faculty)
- May 1 oras na bakante mula 10 am hanggang 1 pm (students at faculty)
- Hindi lalampas sa 2 sunod-sunod na oras ang bakante ng students
- Iisang faculty at room sa lahat ng meeting ng isang class; magkakaibang araw ang meetings
- FTE bilang minimum, at FTE + 12 oras na overload bilang maximum (35 oras sa part-time), dagdag ang nakatalang `OverloadException`
- Overload ng faculty na may admin function: sa labas ng reporting time (7-4 o 8-5)
- Lingguhang bakante ng faculty: 17 oras (full-time at part-time), 50 - FTE (may admin function)

## Fitness
Bawat class hour ng bawat section: `100 + multiplier x (2 preferred section + 2 preferred time + 5 hard course sa tamang oras)`

Bawas: 10 sa bawat hard course na kasunod agad ng hard course, 2 sa bawat preparation ng faculty,
1 kapag magkaiba ang room, 10 kapag isang beses lang sa isang linggo ang lecture na 3 oras pataas.

## Mga algorithm
| | Paano gumagana |
|---|---|
| GA | Chromosome = buong schedule. Elitism, tournament selection, crossover ng classes o sections, mutation. Hindi ipinapasa ang class na lalabag sa hard constraint. |
| ACO | `P = eta^alpha * tau^beta / sum`, panimulang tau na random mula 0 hanggang 1, deposit na `1/rank`, `tau = rho * tau + deposits`. |
| SA | Isa o higit pang class ang pinapalitan. Tinatanggap ang mas mababa nang may tsansang `exp(-dE/T)`. `Tk = T0 / (1 + k * beta * T0)` hanggang minimum temperature. Ang huling tinanggap na schedule ang resulta. |

## Eksperimento (`08_main_execution.R`)
35 trials bawat algorithm sa limang antas ng computation time, sariling seed bawat trial, at ANCOVA na
computation time ang covariate.
