# SQL joins: linking patients, clinic visits and treatments

**Learning path: SQL 2 of 3** · previous: [SQL basics](https://github.com/CR-coder79/sql-basics-diabetes-queries) · next: [window functions](https://github.com/CR-coder79/sql-window-functions-lab-trends)

In my first SQL project everything was in one table. Real health records are usually split across several tables linked by a patient ID, so here I practised joining them, using data from a clinical trial in a liver disease called primary biliary cholangitis (PBC).

## The question

Did patients given the drug D-penicillamine do better than patients given a placebo?

## The three tables

| Table | One row per | Rows |
|---|---|---|
| `patients` | patient | 418 |
| `visits` | clinic visit (blood tests) | 1,945 |
| `treatments` | treatment code (lookup table) | 2 |

## What I found

- **A LEFT JOIN found 106 patients with no visits.** These were exactly the 106 patients who were eligible for the trial but did not take part (Query 3). An INNER JOIN would have hidden them.
- Trial patients had between 1 and 16 visits each (6.2 on average).
- Deaths were almost identical in the two groups: 44.9% with D-penicillamine and 44.8% with placebo (Query 7). This matches the trial's conclusion that the drug did not improve survival.
- Men had a much higher death rate than women (over 70% compared with about 41%), but there were only 36 men, so this is uncertain.

## Things I learned

- After a join, `COUNT(*)` counts rows (visits), not patients; `COUNT(DISTINCT id)` counts patients (Query 5).
- Two tables can come from different dates. The visits table records 140 deaths, the original patient table 125, because the visits were extracted later with longer follow-up.

## Skills practised

`INNER JOIN` · `LEFT JOIN` · joining three tables · `IS NULL` · `COUNT(DISTINCT ...)` · subqueries · `UNION ALL` · `GROUP BY` on joined tables

## How to run it

```bash
python run.py
```

## Data

The Mayo Clinic PBC data (`pbc` and `pbcseq`) from the R `survival` package, exported to CSV. Fleming, T.R. and Harrington, D.P. (1991) *Counting Processes and Survival Analysis*. New York: Wiley.
