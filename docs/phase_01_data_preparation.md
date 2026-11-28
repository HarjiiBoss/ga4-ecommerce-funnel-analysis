# Phase 1 — Data Loading, Cleaning & Exploration

<!-- This document records all activities completed during **Phase 1 — Data Loading, Cleaning & Exploration**. The objective of this phase is to understand the available evidence, evaluate data quality, prepare the dataset for analysis, and generate initial hypotheses. -->

---

# Phase Objective

Understand the dataset before attempting to answer business questions.

The purpose of exploratory work is **not** to produce business conclusions.

It is to understand the evidence available for later analysis.

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | In Progress |
| Started | 2026-11-28 |
| Completed | |
| Owner | Taofeek Salami |
| Last Updated | 2026-11-28 |

---

# Data Acquisition

| Dataset | Source | Owner | Extraction Date | Refresh Frequency | Notes |
|----------|--------|-------|-----------------|-------------------|------|
| GA4 obfuscated sample e-commerce | `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, queried in place in BigQuery | Google | First query 2026-11-27; snapshot 2026-11-28 | Historical sample; checked for changes by the Warehouse Snapshot Check | 92 daily tables, `events_20201101` to `events_20210131` |

## Provenance

| Source tables | Licence | Publisher | Snapshot file | Accessed | Tables and rows |
|---------------|---------|-----------|---------------|----------|-----------------|
| `events_20201101` to `events_20210131` | No dataset-specific licence stated in Google's documentation; the documentation page is under Creative Commons Attribution 4.0 | Google | `data/raw/WAREHOUSE_SNAPSHOT.csv` | 2026-11-27 | 92 tables, 4,295,584 rows, 3.34 GiB stored |

The loading notebook stops if a source table is added, removed or changes row count compared with the snapshot (Playbook Phase 1 → Data Provenance).

---

# Dataset Overview

The source is Google's obfuscated GA4 export for the Google Merchandise Store: one BigQuery table per day and one row per event, with event parameters, items, device, geography and traffic source held in nested fields. It records what visitors did on the store's website, which is the evidence for the funnel, segment and retention questions in PROJECT_INFO.md.

The fields this project uses are copied unchanged into two raw-layer tables in the `p10_ga4` dataset: `events_raw` (4,295,584 rows, 0.410 GiB) and `purchase_items_raw` (16,003 rows, 0.002 GiB), both expiring on 27 January 2027. Profiling and cleaning run on these tables, not on the public source.

---

# Initial Data Profiling

Record the initial characteristics of the dataset before any modifications.

| Item | Value |
|------|-------|
| Row Count | |
| Column Count | |
| Observation Unit | |
| Time Coverage | |
| Target Variable | |
| Primary Identifier | |

---

# Variable Summary

Document the major variable groups within the dataset.

| Variable Group | Description |
|---------------|-------------|
| | |

---

# Data Quality Assessment

Evaluate data quality before making any changes.

## Missing Values

Summary:

---

## Duplicate Records

Summary:

---

## Invalid Values

Summary:

---

## Outliers

Summary:

---

## Inconsistent Categories

Summary:

---

## Timestamp Integrity

Summary:

---

## Potential Data Leakage

Summary:

---

## Other Data Quality Issues

Summary:

---

# Cleaning Decisions

Summarize the major cleaning activities performed during this phase.

| Activity | Reason | Related Documentation |
|----------|--------|-----------------------|
| | | Cleaning Log |

---

# Raw-to-Clean Reconciliation

<!-- Every difference must be explained by a logged cleaning decision (Playbook Phase 1 → Reconcile Raw and Clean). -->

| Check | Raw | Clean | Difference | Explained by |
|-------|-----|-------|------------|--------------|
| Row count | | | | |
| Distinct keys | | | | |
| Category counts | | | | |
| Numeric column totals | | | | |
| Values that failed type conversion | | | | |
| Date range (earliest – latest) | | | | |

Date format or locale set at import: <!-- for example, "English (United States), m/d/yyyy" -->

Dates checked against an ordered key (invoice or ID numbers): <!-- yes / not applicable, with the result -->

---

# Supporting Documentation Updated

Confirm supporting documentation has been maintained throughout this phase.

- [ ] Data Dictionary
- [ ] Cleaning Log
- [ ] Assumption Register
- [ ] Project Glossary

---

# Exploratory Data Analysis (EDA)

## Univariate Analysis

Summarize key distributional characteristics.

-

-

-

---

## Bivariate Analysis

Summarize important relationships identified between variables.

-

-

-

---

## Multivariate Analysis (if applicable)

Summarize higher-order relationships explored during EDA.

-

-

-

---

# Initial Observations

Record observations supported directly by the data.

These observations should describe patterns rather than explain causes.

-

-

-

---

# Initial Hypotheses

Document hypotheses generated during exploration.

These should guide later analysis and should **not** be presented as conclusions.

-

-

-

---

# Data Risks

Identify risks that may influence interpretation or later modelling.

-

-

-

---

# Related Documentation

- Project Information
- Data Dictionary
- Cleaning Log
- Assumption Register
- Project Glossary

---

# Phase Deliverables

- [ ] Clean dataset
- [ ] Data Dictionary updated
- [ ] Cleaning Log updated
- [ ] Assumption Register updated
- [ ] EDA completed
- [ ] Initial observations documented
- [ ] Initial hypotheses documented

---

# Methods Explained

### Raw-layer build within the cost cap

- **Decision:** each raw-layer table is written by one `CREATE OR REPLACE TABLE` job. The events build runs with a 2 GB cap (`BUILD_MAX_BYTES_BILLED`) because its dry run was 1.77 GB; the items build keeps the 1 GB default cap, as does every other query. Each build is dry-run first and stops if the scan would exceed its cap.
- **Alternatives considered:** three monthly tables under the 1 GB cap, which the sandbox's lack of `INSERT` would turn into three tables read with a wildcard, for no saving in storage; a local Parquet extract, which protects warehouse storage, not the constraint at 0.41 GiB, and puts 4.3 million rows on an 8 GB laptop.
- **How to read the result:** the builds scanned 1.77 GB and 0.48 GB of the sandbox's 1 TiB monthly query allowance and stored 0.41 GiB of its 10 GiB lifetime storage allowance. The Phase 0 estimate (1.77 GB) covered the event fields only and left out the items needed for revenue by item and category.

### Raw layer copied unchanged and built once

- **Decision:** `events_raw` and `purchase_items_raw` copy the fields the project uses without casting, recoding or filtering; each session parameter keeps both its integer and its string field. A table is built only if it does not exist or `REBUILD` is set, so re-running the notebook does not rebuild it.
- **Alternatives considered:** building a clean table before profiling would fix cleaning choices before the data is understood, and every later change would need a rebuild that uses lifetime storage; querying the public tables at every step would re-read 1.77 GB each time.
- **How to read the result:** `events_raw` has one row per source event (4,295,584), checked by the notebook. The clean layer is built on top of these tables after profiling. If a later phase runs after 27 January 2027, the tables are rebuilt with `REBUILD` and the storage used is recorded.

### [Method, rule or definition]

- **Decision:** what was used, with its settings
- **Alternatives considered:** and why they were not used
- **How to read the result:** what the output means for the business question, and its limits

---

# Exit Checklist

Proceed to **Phase 2 — Business Analysis** only when:

## Data Understanding

- [ ] Dataset fully profiled
- [ ] Variables understood
- [ ] Major business entities identified

---

## Data Quality

- [ ] Missing values assessed
- [ ] Duplicate records assessed
- [ ] Invalid values investigated
- [ ] Outliers reviewed
- [ ] Timestamp integrity verified
- [ ] Date format or locale set explicitly at import, and the date range matches the documented period

---

## Cleaning

- [ ] Cleaning decisions documented
- [ ] Raw data preserved
- [ ] Processed dataset created
- [ ] Raw-to-clean reconciliation recorded, with every difference explained
- [ ] Warehouse snapshot recorded and checked by the loading notebook

---

## Documentation

- [ ] Data Dictionary updated
- [ ] Cleaning Log complete
- [ ] Assumption Register updated
- [ ] Phase documentation complete
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] `python3 tools/check_phase.py 1` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

Summarize the overall condition of the dataset, the major findings from exploratory work, and confirm readiness to proceed to **Phase 2 — Business Analysis**.

---
