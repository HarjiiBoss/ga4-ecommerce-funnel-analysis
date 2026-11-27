# Phase 0 — Scoping & Project Setup

This document records what was done and decided during Phase 0. The scoping decisions themselves (business question, hypotheses, metrics, decision rules, scope, risks and assumptions) are kept in [PROJECT_INFO.md](../PROJECT_INFO.md) so they exist in one place only.

<!-- Record what happened here and link to PROJECT_INFO.md for the decisions. Do not copy charter content into this file. -->

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-10-30 |
| Completed | 2026-11-28 |
| Owner | Taofeek Salami |
| Branch | `phase-0-scoping` |

---

# Decisions Made

| Decision | Where it is recorded |
|----------|----------------------|
| The primary question asks which funnel step loses the most sessions and whether segments differ at that step | PROJECT_INFO.md → Primary Business Question |
| Three decision outcomes: a segment test, an all-visitor test, or fixing the tracking first | PROJECT_INFO.md → Primary Business Question |
| Session-based ordered funnel as primary, user-based funnel as a sensitivity check | PROJECT_INFO.md → Planned Success Metrics |
| Steps ranked by sessions lost, with drop-off reported alongside | PROJECT_INFO.md → Planned Success Metrics |
| Each metric defined with the ten questions of the Business Metric Design Framework | PROJECT_INFO.md → Planned Success Metrics |
| Segments: device category, traffic medium, new versus returning; country exploratory only | PROJECT_INFO.md → Analysis Rules; Scope |
| Minimum segment size of 400 sessions | PROJECT_INFO.md → Analysis Rules |
| Benjamini-Hochberg correction at q = 0.10 | PROJECT_INFO.md → Analysis Rules |
| A gap counts only at 10% relative or more, after the correction | PROJECT_INFO.md → Analysis Rules |
| Black Friday and Cyber Monday weeks excluded as a sensitivity check | PROJECT_INFO.md → Analysis Rules |
| Engagement measures out of scope | PROJECT_INFO.md → Scope |
| Blinding statement | PROJECT_INFO.md → Analysis Rules |

All Analysis Rules were set on 27 November 2026, before any query returned outcome data. The only queries run in Phase 0 read metadata, the schema and a dry-run cost estimate (`notebooks/00_connection_check.ipynb`).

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

# Methods Explained

### Session-based ordered funnel

- **Decision:** a session reaches a step only if it reached the previous step and has the step's event at or after that step's first event, within the same session. The first step is all sessions.
- **Alternatives considered:** a user-based funnel counts a step done on any visit; it is kept as a sensitivity check because it answers a different question (completion across visits). An unordered funnel was not used because it can count a purchase with no cart event.
- **How to read the result:** step conversion describes one visit's path, so it is lower than the user-based figure; a skipped step counts as a stop at that step.

### Ranking steps by sessions lost

- **Decision:** steps are ranked by the number of sessions that reach the previous step but not this one, with the drop-off rate reported alongside.
- **Alternatives considered:** ranking by drop-off rate ignores how many sessions reach each step; ranking by purchases lost assumes lost sessions would have converted like those that carried on, which the data cannot confirm.
- **How to read the result:** the top-ranked step is where the most visits end, not necessarily where the rate is worst.

### Segment definitions and the comparison point

- **Decision:** segments are device category, traffic medium (session-level if filled, otherwise first-touch, decided in Phase 1 from fill rates) and new versus returning status. Each level is compared with all other sessions at the step with the most sessions lost. Country is descriptive only.
- **Alternatives considered:** comparing segments at every step would multiply the number of corrected comparisons; including country would add many small segments with placeholder values (A-001).
- **How to read the result:** a gap at the chosen step is a lead for testing; gaps at other steps are exploratory.

### Minimum segment size

- **Decision:** 400 sessions reaching the previous step, in the segment and in the rest.
- **Alternatives considered:** 100 sessions gives intervals up to about ±9.8 percentage points; 1,000 gives about ±3.1 but leaves more segments out.
- **How to read the result:** at 400, the widest possible 95% interval for a proportion is about ±4.9 percentage points. Smaller segments are reported but not tested.

### Multiple-comparison correction

- **Decision:** Benjamini-Hochberg at q = 0.10 across every comparison that meets the minimum size.
- **Alternatives considered:** Bonferroni controls the chance of any false positive and would miss real gaps; q = 0.05 is stricter than needed when each lead is tested before any change ships.
- **How to read the result:** among the gaps reported, up to 10% are expected to be false leads.

### Gap worth acting on

- **Decision:** a gap counts if its adjusted p-value is at most 0.10 and the segment's rate differs from the rest's by at least 10% of the rest's rate.
- **Alternatives considered:** an absolute threshold in percentage points would mean different things at steps with very different base rates.
- **How to read the result:** a gap that passes is large enough and reliable enough to justify a test; 10% is a judgement with no business data behind it.

### Seasonal sensitivity check

- **Decision:** the segment comparisons are repeated without sessions dated 23 November to 6 December 2020.
- **Alternatives considered:** excluding all of December was not chosen, because it would remove a third of the window.
- **How to read the result:** a gap that disappears without those weeks is reported as dependent on the peak period; the primary result is not replaced.

### Cost cap and dry runs

- **Decision:** every query job carries `maximum_bytes_billed` of 1 GB, and large queries are dry-run first.
- **Alternatives considered:** no cap, relying on the console's estimate, which a script does not check.
- **How to read the result:** a query above the cap fails instead of running. The planned clean-layer build (1.77 GB) is above it, and how it stays within the cap is decided at the start of Phase 1.

---

# AI Assistance

| Part | What the AI assistant did | How it was checked |
|------|---------------------------|--------------------|
| Charter text, metric definitions and Analysis Rules | Drafted wording and set out options with their trade-offs | Every rule value was chosen by the author, and each section was reviewed before it was committed |
| `notebooks/00_connection_check.ipynb` | Wrote the notebook | The author ran it from a restarted kernel and reviewed each output; the notebook hook passed |
| Dataset documentation facts | Read Google's dataset page for the date range, placeholder values and licence | Recorded as documentation-based; the date range is checked against the data in Phase 1 (A-005) |

---

# Exit Checklist

## Business

- [x] Business problem clearly defined
- [x] Business question documented
- [x] Success criteria agreed
- [x] Stakeholders identified
- [x] Project scope established
- [x] Decision rules set before data access (experiments): not applicable, the project is observational; Analysis Rules are used instead
- [x] Analysis rules set before any outcome data, each with its reason (observational projects)

## Data

- [x] Required dataset identified
- [x] Data ownership and licence confirmed: Google publishes the data; no dataset-specific licence is stated (PROJECT_INFO.md → Available Data)
- [x] Data availability verified

## Technical

- [x] Repository structure created
- [x] Development environment configured
- [x] Version control initialised and pushed
- [x] Database connection verified

## Documentation

- [x] PROJECT_INFO.md completed
- [x] README initialised
- [x] Phase documentation updated
- [x] Assumption register started
- [x] Security notes started
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] `python3 tools/check_phase.py 0` passes

---

# Phase Outcome

Phase 0 fixed the business question, the metric definitions and the Analysis Rules, including the blinding statement, before any outcome data was examined, and confirmed access to the source with the cost cap in place. One issue carries into Phase 1: the planned clean-layer build scans 1.77 GB, above the 1 GB cap, and how it stays within the cap is decided before the build. The project is ready for Phase 1.
