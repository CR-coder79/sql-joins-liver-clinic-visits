-- =============================================================================
-- create_tables.sql - Three related tables from a liver disease clinic
-- =============================================================================
-- What I did: Split the Mayo Clinic primary biliary cholangitis (PBC) data
--   into three tables: one row per patient, one row per clinic visit, and a
--   small lookup table for the trial treatment codes.
-- Why: Real health data is usually stored like this, in separate tables linked
--   by an ID, so joins are an essential skill.

CREATE TABLE patients (
    id     INTEGER PRIMARY KEY,
    trt    INTEGER,   -- treatment code (1 or 2); missing for patients not in the trial
    age    REAL,      -- age at enrolment (years)
    sex    TEXT,      -- 'f' or 'm'
    edema  REAL       -- 0 none, 0.5 untreated or resolved, 1 despite diuretics
);

CREATE TABLE visits (
    id        INTEGER,  -- links to patients.id
    day       INTEGER,  -- days since enrolment
    status    INTEGER,  -- final status: 0 alive, 1 transplant, 2 died
    bili      REAL,     -- bilirubin (mg/dL)
    albumin   REAL,     -- albumin (g/dL)
    alk_phos  REAL,     -- alkaline phosphatase (U/L)
    protime   REAL,     -- prothrombin time (seconds)
    platelet  INTEGER   -- platelet count
);

CREATE TABLE treatments (
    trt        INTEGER PRIMARY KEY,
    treatment  TEXT
);

INSERT INTO treatments VALUES (1, 'D-penicillamine'), (2, 'Placebo');
