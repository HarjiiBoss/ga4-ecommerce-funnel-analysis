# GA4 E-Commerce Funnel & Retention Analysis

<!-- Project charter. This is the one place where the Phase 0 scoping decisions are recorded: business question, hypotheses, metrics, decision rules, scope, risks and assumptions. Other documents link here instead of repeating them. -->

---

# Project Overview

| Field | Value |
|--------|-------|
| Project Title | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Industry | Ecommerce |
| Analytics Domain | Product Analytics |
| Project Type | Portfolio Project |
| Status | Phase 0 — Scoping |
| Author | Taofeek Salami |
| Date Created | 2026-10-30 |
| Last Updated | 2026-10-30 |

---

# Business Context

The Google Merchandise Store is Google's online shop for Google-branded merchandise. Google publishes an obfuscated sample of the store's Google Analytics 4 (GA4) event data in BigQuery as `bigquery-public-data.ga4_obfuscated_sample_ecommerce`. According to the dataset documentation, the sample covers 1 November 2020 to 31 January 2021, some fields hold placeholder values (`<Other>`, NULL or empty), and internal consistency may be limited. These points come from the documentation and are checked against the data in Phase 1.

This is a portfolio project. The stakeholders are the roles that would normally use this analysis in an e-commerce team; no real stakeholder commissioned it. Every figure describes the sample, not the store's actual performance.

---

# Business Problem

The store's product team needs to know where in the purchase journey sessions end without a purchase, and whether some groups of visitors drop out at a different rate from others, so that improvement and testing effort goes to the step and the group where it can matter most.

---

# Primary Business Question

At which step of the session-based checkout funnel does the sample lose the largest share of sessions, and do device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules?

**Decision supported:** which funnel step to prioritise for an A/B test, and for whom:

- If one or more segment gaps at that step meet the Analysis Rules: prioritise a test at that step aimed at the segment or segments concerned.
- If no segment gap meets the Analysis Rules: prioritise a test at that step for all visitors.
- If Phase 1 finds the events at that step too incomplete or inconsistent to measure: fix the tracking at that step before any test.

A funnel gap in observational data identifies where to test; it does not show that a change at that step would raise conversion.

---

# Supporting Analytical Questions

- How many sessions, users and purchasing users does the sample record, and what is the session conversion rate?
- What share of sessions moves from each funnel step to the next, overall and by device category, traffic medium and new versus returning status?
- How does the funnel vary by country? (Exploratory: reported descriptively, not part of the corrected comparisons.)
- Does the funnel look different when counted per user across the whole window rather than per session (sensitivity check)?
- What share of each weekly cohort of new users returns in later weeks?
- How is the revenue recorded in the sample spread across users, items and item categories?

---

# Hypotheses

<!-- For experiments and statistical tests. State whether tests are one-sided or two-sided. Delete this section if no formal tests are planned. -->

| Metric | Type | Null Hypothesis (H₀) | Alternative Hypothesis (H₁) |
|--------|------|----------------------|-----------------------------|
| | Primary | | |

---

# Decision Rules

<!-- For experiments. Set before the data is downloaded or examined (Playbook Part II, Phase 0). Include: significance level, minimum effect of interest (δ) or why none could be justified, what each outcome means, whether guardrails can block the decision, and whether the author had seen published results for this dataset. Delete this section if the project does not test a change. -->

Set before any data was examined.

**Significance level:**

**Minimum effect of interest:**

| Outcome | Rule | Reason |
|---------|------|--------|
| | | |

**Guardrail:**

**Blinding:**

---

# Analysis Rules

<!-- For observational projects (no randomised change), in place of Decision Rules above. Set before any query or notebook returns outcome data (Playbook Part II, Phase 0 → Analysis Rules for Observational Projects). Typical rules: minimum segment size, how many comparisons are corrected and how, the size of difference worth acting on. Every rule has its reason; a judgement call is stated as one. Delete this section for experiments. -->

Set before any outcome data was examined.

| Rule | Value | Reason |
|------|-------|--------|
| | | |

**Blinding:**

---

# Stakeholders

| Stakeholder | Role | Decision Supported | Needs from the Result |
|-------------|------|--------------------|-----------------------|
| E-commerce product manager | Primary. Owns the purchase journey and the test roadmap | Which funnel step, and which segment if any, to prioritise for an A/B test | Step-to-step drop-off with numerators and denominators; segment gaps with 95% intervals; which gaps meet the Analysis Rules |
| Growth and marketing lead | Secondary. Owns acquisition channels | Whether any traffic medium shows a funnel gap worth raising with the product team | Funnel and session conversion by traffic medium; weekly cohort retention |

---

# Business Objectives

-

---

# Success Criteria

-

---

# Scope

## Included

-

## Excluded

-

---

# Expected Deliverables

<!-- Keep the items that apply. -->

- [ ] README
- [ ] Executive Summary
- [ ] Technical Report
- [ ] SQL Scripts
- [ ] Python Notebooks
- [ ] Dashboard
- [ ] Presentation
- [ ] Data Dictionary
- [ ] Cleaning Log
- [ ] Assumption Register
- [ ] Project Glossary

---

# Available Data

<!-- Copy source, licence, download date and checksum file from data/raw/SOURCE.txt and data/raw/SHA256SUMS.txt (Playbook Phase 1 → Dataset Library). -->

| Dataset | Source | Publisher/uploader | Refresh Frequency | Status |
|----------|--------|--------------------|-------------------|--------|
| | | | | |

---

# Planned Analytical Approach

<!-- One bullet per phase: what will be done and why. -->

- **Phase 1:**
- **Phase 2:**
- **Phase 3:**
- **Phase 4:**
- **Phase 5:**

---

# Planned Success Metrics

| Metric | Business Meaning | Notes |
|---------|------------------|-------|
| | | |

<!-- For each metric, add a block answering the six questions below. -->

## [Metric name] ([primary / secondary / guardrail])

| Question | Answer |
|----------|--------|
| What is measured? | |
| Why does it matter? | |
| How is it calculated? | |
| What assumptions exist? | |
| What are the limitations? | |
| How will decisions change? | |

---

# Known Risks

| Risk | Potential Impact | Mitigation |
|------|------------------|------------|
| | | |

---

# Constraints

<!-- Data, time, tool and resource limits, for example platform quotas or missing variables. -->

-

---

# Initial Assumptions

| Assumption | Reason | Validation Planned |
|------------|--------|--------------------|
| | | |

This table is the Phase 0 snapshot. Validation results are tracked in [docs/assumption_register.md](docs/assumption_register.md).

---

# Dependencies

<!-- Anything required before analysis can begin: access, accounts, credentials, data. Tick each when it is in place. -->

- [ ]

---

# Planned Workflow

- [ ] Phase 0 — Scoping & Project Setup
- [ ] Phase 1 — Data Loading, Cleaning & Exploration
- [ ] Phase 2 — Business Analysis
- [ ] Phase 3 — Analytical Method Selection
- [ ] Phase 4 — Advanced Analytics & Modelling
- [ ] Phase 5 — Reporting, Communication & Publication

---

# Project Notes

<!-- Facts confirmed during the project, with where they were confirmed, kept separate from points that can only be taken from documentation. -->

---

# Revision History

| Date | Version | Summary |
|------|---------|---------|
| 2026-10-30 | 1.0 | Initial project charter created. |
