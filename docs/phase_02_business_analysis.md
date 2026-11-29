# Phase 2 — Business Analysis

> This document records the descriptive and diagnostic business analysis performed during **Phase 2 — Business Analysis** of the Data Analysis Playbook.
>
> The objective of this phase is to translate business questions into measurable analytical questions and determine **what happened, where it happened, to whom it happened, and how large the business impact is**.
>
> This phase should rely on descriptive and diagnostic analysis only. Advanced statistical modelling and predictive methods belong in later phases unless explicitly justified.

---

# Phase Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Phase | Phase 2 — Business Analysis |
| Status | Not Started |
| Started | |
| Completed | |
| Analyst | Taofeek Salami |
| Last Updated | 2026-10-30 |

---

# Phase Objective

Describe the objective of this business analysis.

---

# Business Questions

List the business questions this phase aims to answer.

### Primary Question

To be defined in Phase 0

### Supporting Questions

-

-

-

---

# Analytical Questions

Translate each business question into measurable analytical questions.

| Business Question | Analytical Question |
|-------------------|---------------------|
| | |

---

# Business Metrics

Identify the KPIs and business metrics used in this phase.

| Metric | Definition | Unit of Analysis | Denominator | Time Window | Business Purpose |
|--------|------------|------------------|-------------|-------------|------------------|
| | | | | | |

<!-- A rate divides by the group's own size; a share divides by the total. Name each metric by what it divides by (Playbook Principle 6). -->

---

# Analysis Plan

Describe how the business questions will be investigated.

Include, where appropriate:

- Segmentation
- Aggregation
- Trend analysis
- Cohort analysis
- Funnel analysis
- Geographic analysis
- Customer analysis
- Product analysis
- Operational analysis
- SQL analysis
- Cross-tabulation

---

# Data Used

| Dataset | Purpose | Notes |
|----------|---------|-------|
| | | |

---

# SQL Queries

List the SQL scripts or notebooks supporting this phase.

| File | Purpose |
|------|---------|
| | |

---

# Visualizations Produced

Record all visualizations created during this phase.

| Visualization | Purpose | Status |
|--------------|---------|--------|
| | | |

---

# Business Findings

Document the major findings supported by the analysis.

| Finding | Supporting Evidence | Business Impact |
|----------|---------------------|-----------------|
| | | |

---

# Segment Analysis

Record notable findings by customer, product, geographic region, risk segment, or other relevant business groups.

| Segment | Observation | Business Interpretation |
|---------|-------------|-------------------------|
| | | |

---

# Trend Analysis

Document important trends identified during the analysis.

| Trend | Evidence | Business Interpretation |
|-------|----------|-------------------------|
| | | |

---

# Unexpected Observations

Record any unusual patterns that require further investigation.

| Observation | Possible Explanation | Follow-up Required |
|-------------|----------------------|--------------------|
| | | |

---

# Initial Recommendations

Based only on the evidence collected so far, document preliminary recommendations.

Recommendations should remain descriptive unless stronger evidence exists.

-

-

-

---

# Questions Remaining

Identify business questions that could not be answered through descriptive analysis alone.

These questions may justify progressing to **Phase 3 — Analytical Method Selection**.

-

-

-

---

# Limitations

Document limitations affecting interpretation.

Examples include:

- Data availability
- Data quality
- Missing variables
- Time period covered
- Measurement limitations

-

-

-

---

# Phase Deliverables

- [ ] Business questions answered
- [ ] KPIs calculated
- [ ] SQL analysis completed
- [ ] Visualizations produced
- [ ] Business findings documented
- [ ] Initial recommendations prepared

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in financial-model-foundation. Delete the example block if the phase used none. -->

### [Method, rule or definition]

- **Decision:** what was used, with its settings
- **Alternatives considered:** and why they were not used
- **How to read the result:** what the output means for the business question, and its limits

---

# Exit Checklist

Proceed only when:

- [ ] Primary business questions have been answered descriptively.
- [ ] Findings are supported by analytical evidence.
- [ ] Business metrics have been documented, each with its unit of analysis, denominator and time window.
- [ ] Plausibility checks passed: row counts after every filter, joins checked against what drives them, additive totals reconcile, distinct counts not summed across groups, extreme values investigated.
- [ ] Each metric's name matches its definition (rate or share, lost or at risk).
- [ ] No segment defined using the outcome is described as predicting it.
- [ ] Remaining unanswered questions have been identified.
- [ ] Any need for advanced analytical methods has been clearly justified.
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] `python3 tools/check_phase.py 2` passes (includes every notebook run from a fresh kernel)

---

# Notes

Charts from Phase 2 onwards follow Chart Selection and are registered in `docs/charts.md`, as set out in Data Analysis Playbook v3.6.8 (Part IV → Chart Selection; `tools/check_charts.py`). The project was created with v3.6.4 and keeps that as its recorded version.
