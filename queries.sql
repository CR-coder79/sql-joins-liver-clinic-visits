-- =============================================================================
-- queries.sql - Joining patient, visit and treatment tables
-- =============================================================================
-- Skills practised: INNER JOIN, LEFT JOIN, joining three tables, IS NULL,
--   COUNT(DISTINCT), subqueries, GROUP BY across joined tables.


-- Query 1: How many rows are in each table?
-- What I did: Counted the rows in each table with UNION ALL.
-- Why: Before joining, it helps to know how many rows to expect.
SELECT 'patients' AS table_name, COUNT(*) AS rows FROM patients
UNION ALL
SELECT 'visits', COUNT(*) FROM visits
UNION ALL
SELECT 'treatments', COUNT(*) FROM treatments;


-- Query 2: Each patient's treatment name (INNER JOIN)
-- What I did: Joined patients to the treatments lookup on the treatment code.
-- Why: The patients table only stores a code; the join swaps it for a name.
SELECT p.id, p.age, p.sex, t.treatment
FROM patients AS p
INNER JOIN treatments AS t ON p.trt = t.trt
ORDER BY p.id
LIMIT 10;


-- Query 3: Which patients have no clinic visits recorded? (LEFT JOIN)
-- What I did: Kept every patient with a LEFT JOIN, then looked for those
--   where no matching visit was found (the visit columns are NULL).
-- Why: An INNER JOIN would silently drop these patients. Finding who is
--   missing is one of the most common uses of a LEFT JOIN.
SELECT COUNT(*)                                        AS patients_without_visits,
       SUM(CASE WHEN p.trt IS NULL THEN 1 ELSE 0 END)  AS of_whom_not_in_trial
FROM patients AS p
LEFT JOIN visits AS v ON p.id = v.id
WHERE v.id IS NULL;
-- How I checked the results: the 106 patients without visits are exactly the
--   106 who did not take part in the trial, which matches the documentation.


-- Query 4: Number of visits per patient
-- What I did: Grouped the visits table by patient.
-- Why: To see how much follow-up each patient had.
SELECT MIN(visit_count)            AS fewest_visits,
       MAX(visit_count)            AS most_visits,
       ROUND(AVG(visit_count), 1)  AS average_visits
FROM (SELECT id, COUNT(*) AS visit_count FROM visits GROUP BY id);


-- Query 5: Visits and patients per treatment group (joining three tables)
-- What I did: Joined visits to patients, then patients to treatments.
-- Why: The treatment name is two "steps" away from the visits table.
SELECT t.treatment,
       COUNT(DISTINCT p.id)  AS patients,
       COUNT(*)              AS visits
FROM visits AS v
INNER JOIN patients AS p   ON v.id = p.id
INNER JOIN treatments AS t ON p.trt = t.trt
GROUP BY t.treatment;
-- Issues I came across: COUNT(*) counts visits, not patients, after a join,
--   because each patient now appears once per visit. COUNT(DISTINCT p.id)
--   counts each patient once.


-- Query 6: Average bilirubin at the first visit, by treatment group
-- What I did: Kept only the enrolment visit (day 0), then joined and grouped.
-- Why: In a randomised trial the groups should look similar at the start.
SELECT t.treatment,
       COUNT(*)                AS patients,
       ROUND(AVG(v.bili), 2)   AS avg_bilirubin_at_start,
       ROUND(AVG(v.albumin), 2) AS avg_albumin_at_start
FROM visits AS v
INNER JOIN patients AS p   ON v.id = p.id
INNER JOIN treatments AS t ON p.trt = t.trt
WHERE v.day = 0
GROUP BY t.treatment;


-- Query 7: Outcome by treatment group
-- What I did: Took each patient's final status (the same on every visit row)
--   once per patient, then counted deaths by treatment.
-- Why: This was the main question of the original trial.
SELECT t.treatment,
       COUNT(*)                                          AS patients,
       SUM(CASE WHEN s.status = 2 THEN 1 ELSE 0 END)     AS died,
       ROUND(100.0 * AVG(CASE WHEN s.status = 2 THEN 1.0 ELSE 0 END), 1) AS percent_died
FROM (SELECT DISTINCT id, status FROM visits) AS s
INNER JOIN patients AS p   ON s.id = p.id
INNER JOIN treatments AS t ON p.trt = t.trt
GROUP BY t.treatment;
-- How I checked the results: 158 + 154 = 312 patients, the size of the trial.
-- Issues I came across: this gives 140 deaths, not the 125 in the main PBC
--   table. The visits data (pbcseq) were extracted later with longer
--   follow-up, so more patients had died by then. The two tables are from
--   different dates, which is worth knowing before combining them.


-- Query 8: Death rate by sex and treatment
-- What I did: Grouped by two columns from two different tables.
SELECT p.sex,
       t.treatment,
       COUNT(*)                                                         AS patients,
       ROUND(100.0 * AVG(CASE WHEN s.status = 2 THEN 1.0 ELSE 0 END), 1) AS percent_died
FROM (SELECT DISTINCT id, status FROM visits) AS s
INNER JOIN patients AS p   ON s.id = p.id
INNER JOIN treatments AS t ON p.trt = t.trt
GROUP BY p.sex, t.treatment
ORDER BY p.sex, t.treatment;
