# Phase 0 — Scoping & Project Setup

This document records what was done and decided during Phase 0. The scoping decisions themselves (business question, hypotheses, metrics, decision rules, scope, risks and assumptions) are kept in [PROJECT_INFO.md](../PROJECT_INFO.md) so they exist in one place only.

<!-- Record what happened here and link to PROJECT_INFO.md for the decisions. Do not copy charter content into this file. -->

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Not Started |
| Started | |
| Completed | |
| Owner | Taofeek Salami |
| Branch | `phase-0-scoping` |

---

# Decisions Made

<!-- One row per decision. State the decision in one line and point to the section of PROJECT_INFO.md that holds it. -->

| Decision | Where it is recorded |
|----------|----------------------|
| | PROJECT_INFO.md → |

<!-- For experiments, state whether all decision rules were set before the dataset was downloaded or examined. -->

---

# Environment Setup

| Component | Setting |
|-----------|---------|
| Repository | `ga4-ecommerce-funnel-analysis`, created with `new_project.py --source bigquery` from Playbook v3.6.4; private until Phase 5 |
| Branching | Work on `phase-N-description` branches, merged into `main` by pull request |
| Python | Version in a project virtual environment (`.venv`), packages from `requirements.txt` |
| Database / warehouse | BigQuery sandbox, in the GCP project used for Project 9 (ID in `.env`). Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, location US. Project 10 tables go in their own dataset, `p10_ga4`, created in Phase 1 in location US |
| Authentication | Application Default Credentials from `gcloud auth application-default login`; no service-account key file |
| Configuration | `.env` (not committed) holds local settings. `.env.example` is committed as a template |
| Connection test | `notebooks/00_connection_check.ipynb`: `SELECT 1` through the Python client with `maximum_bytes_billed` set from `BQ_MAX_BYTES_BILLED` (1 GB), the source dataset's location, a dry-run cost estimate for the Phase 1 clean-layer build, and the schema of `events_20210131` saved to `outputs/ga4_columns.csv`. First run 27 November 2026; results are in the notebook's saved outputs |

---

# Issues and Resolutions

| Issue | What happened | Resolution |
|-------|---------------|------------|
| Planned clean-layer scan is above the cost cap | A dry run of the planned clean-layer columns (`event_date`, `event_timestamp`, `event_name`, `user_pseudo_id`, `event_params`, `device.category`, `traffic_source.medium`, `geo.country`, `ecommerce`) over 1 November 2020 to 31 January 2021 estimated 1.77 GB, above the 1 GB cap | Open: decided at the start of Phase 1, before the build (build one month at a time under the cap, or raise the cap for that one job and record why) |
| No session-level traffic columns | The schema has `traffic_source` (the user's first acquisition) and no session-level source columns | A session-level medium can only come from `event_params`; whether it is filled is checked in Phase 1 (PROJECT_INFO.md → Analysis Rules → Segment definitions) |
| `user_properties` value types | `user_properties.key` and every `user_properties.value` field, including `string_value`, are typed INT64 | Not used by any planned metric; recorded in the Phase 1 data dictionary |

---

# Concept Notes

<!-- Short explanations of concepts used for the first time in this project, written for a reader who has not met them. Delete this section if not needed. -->

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in financial-model-foundation. Delete the example block if the phase used none. -->

### [Method, rule or definition]

- **Decision:** what was used, with its settings
- **Alternatives considered:** and why they were not used
- **How to read the result:** what the output means for the business question, and its limits

---

# Exit Checklist

## Business

- [ ] Business problem clearly defined
- [ ] Business question documented
- [ ] Success criteria agreed
- [ ] Stakeholders identified
- [ ] Project scope established
- [ ] Decision rules set before data access (experiments)
- [ ] Analysis rules set before any outcome data, each with its reason (observational projects)

## Data

- [ ] Required dataset identified
- [ ] Data ownership and licence confirmed
- [ ] Data availability verified

## Technical

- [ ] Repository structure created
- [ ] Development environment configured
- [ ] Version control initialised and pushed
- [ ] Database connection verified

## Documentation

- [ ] PROJECT_INFO.md completed
- [ ] README initialised
- [ ] Phase documentation updated
- [ ] Assumption register started
- [ ] Security notes started
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] `python3 tools/check_phase.py 0` passes

---

# Phase Outcome

<!-- Two to four sentences: what Phase 0 settled and whether the project is ready for Phase 1. Note any checklist item moved to a later phase and why. -->
