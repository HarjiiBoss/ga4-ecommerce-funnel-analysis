# Phase 4 — Advanced Analytics & Modelling

> This document records all advanced analytical work performed during **Phase 4 — Advanced Analytics & Modelling**.
>
> This phase should only begin after **Phase 3 — Analytical Method Selection** has demonstrated that descriptive and diagnostic analysis alone cannot adequately answer the business question.
>
> Every analytical method used should be explicitly justified, validated, and interpreted within the limits of the available evidence.

---

# Phase Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Phase | Phase 4 — Advanced Analytics & Modelling |
| Status | Complete |
| Started | 2026-11-29 |
| Completed | 2026-11-29 |
| Analyst | Taofeek Salami |
| Last Updated | 2026-11-29 |

---

# Phase Objective

Test whether the segment gaps at `view_item` described in Phase 2 meet the Analysis Rules, using the method, comparison family and sensitivity checks fixed in Phase 3: a difference in proportions with standard errors clustered by user, Benjamini-Hochberg at $q = 0.10$ across 8 comparisons, and a relative gap of at least 10%.

---

# Business Question

At which step of the session-based checkout funnel does the sample lose the most sessions, and do device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules?

Phase 2 answered the first part (`view_item`). This phase answers the second.

---

# Selected Analytical Method

| Item | Description |
|------|-------------|
| Method | Difference in proportions, fitted as an OLS regression of `viewed` on a 0/1 segment indicator, with standard errors clustered by user; naive and robust (HC1) standard errors reported alongside (Phase 3) |
| Business Decision Supported | Which segment or segments an A/B test at `view_item` should target, or whether it should target all sessions (PROJECT_INFO.md → Primary Business Question) |
| Expected Output | For each comparison: gap, 95% interval, relative gap, three standard errors, p-values, BH-adjusted p-value and the Analysis Rules decision, for the primary run and two sensitivity checks |

---

# Data Used

| Dataset | Purpose | Notes |
|----------|---------|-------|
| `p10_ga4.sessions` (view), via query 4.1 in `sql/04_segment_tests.sql` | One row per session: user key, session date, segments, `viewed` | 360,129 sessions from 270,154 users; 0.325 GB scanned; held in memory only, not saved |
| `outputs/q2_4_segments_view_item.csv` | Reconciliation with Phase 2 | Sessions and view rate per level |

---

# Feature Engineering

| Feature | Purpose | Creation Logic | Notes |
|---------|----------|----------------|------|
| `user_key` | Cluster identifier | `FARM_FINGERPRINT(user_pseudo_id)` in BigQuery | The identifier never leaves BigQuery; 270,154 distinct keys confirm no two users merged |
| `viewed` | Outcome | 1 if the session has a `view_item` event, else 0 | Same definition as query 2.4 |
| `in_level` | Predictor | 1 if the session is in the tested level, else 0 | Built in the notebook for each comparison |

---

# Analytical Workflow

1. Dry run of query 4.1 (0.325 GB against the 1 GB cap), then download of one row per session.
2. Checks: 360,129 sessions and 270,154 users; 47,364 users (17.53%) have more than one session, and 42,879 have both a new and a returning session.
3. Reconciliation: sessions and view rate for all 8 levels match Phase 2 exactly.
4. 8 primary tests, BH across the 8, Analysis Rules decision (`outputs/q4_segment_tests.csv`).
5. Investigation of the one ratio below 1 by splitting each ratio into its robust and clustering parts.
6. Seasonal sensitivity check, 8 tests (`outputs/q4_sensitivity_seasonal.csv`).
7. Placeholder sensitivity check, 4 tests (`outputs/q4_sensitivity_no_placeholder.csv`).

---

# Model Development

- **Inputs:** one row per session from query 4.1.
- **Target variable:** `viewed` (0/1).
- **Independent variable:** `in_level` (0/1), one model per comparison.
- **Parameter choices:** two-sided tests; 95% intervals; normal-based inference (`use_t=False`) with 270,154 clusters; BH at $q = 0.10$; relative gap threshold 10%; minimum 400 sessions in the level and the rest.
- **Software:** `statsmodels` OLS (`cov_type="cluster"`, grouped by `user_key`; `cov_type="HC1"` for the robust check), `multipletests(method="fdr_bh")`; `notebooks/04_segment_tests.ipynb`.

---

# Statistical Analysis

| Analysis | Purpose | Result |
|----------|---------|--------|
| Primary tests, 8 comparisons, BH across 8 | Which gaps meet the Analysis Rules | New versus returning only: −5.16 points (95% interval −5.53 to −4.79), −20.5% relative, BH-adjusted $p = 2.30 \times 10^{-164}$. Organic, referral and cpc pass the correction (BH-adjusted $p \le 0.001$) but are 3.0% to 5.4% relative. `(none)` and device levels: BH-adjusted $p$ 0.16 to 0.78 |
| Seasonal sensitivity, 8 comparisons | Dependence on 23 Nov to 6 Dec 2020 | All 8 decisions unchanged; new versus returning −5.65 points (−6.05 to −5.25), −22.6% relative |
| Placeholder sensitivity, 4 comparisons | Dependence on placeholder-medium sessions | All 4 decisions unchanged; new versus returning −5.10 points (−5.51 to −4.69), −20.3% relative |

---

# Model Validation

| Validation Method | Purpose | Result |
|-------------------|---------|--------|
| Row and user counts against the clean layer | Complete data, no merged users | 360,129 sessions, 270,154 user keys |
| Reconciliation with `q2_4_segments_view_item.csv` | Same numbers as Phase 2 | All 8 levels match exactly |
| Slope equals difference in rates (assert in every fit) | Confirms the regression is the difference in proportions | Passed for every comparison in all three runs |
| Clustered against naive standard error | Measures A-003 | Ratio 0.983 to 1.231 |
| Split of the ratio into robust-to-naive and clustered-to-robust | Investigates the ratio below 1 (cpc), as the Validation Plan requires | cpc: robust 0.3293 against naive 0.3355 points; clustering adds 0.2%. The ratio below 1 comes from separate group variances, not clustering |
| Decision with naive p-values | Whether clustering changes the outcome | Same single comparison meets the rules |
| Minimum size in every run | Analysis Rules | Smallest level: tablet, 6,319 sessions (placeholder check) |

---

# Performance Metrics

No predictive model was built; these are the measures of the tests.

| Metric | Value | Interpretation |
|--------|-------|----------------|
| Comparisons meeting the Analysis Rules | 1 of 8 (primary); 1 of 8 (seasonal); 1 of 4 (placeholder) | The same comparison in every run |
| Clustering effect on the standard error (clustered to robust) | 18.7% wider for new versus returning; 10.8% to 12.5% for device; under 1% for medium | Naive intervals were too narrow where sessions of one user fall in the compared groups |
| Reconciliation with Phase 2 | 8 of 8 levels match | Phase 4 tested the figures Phase 2 described |

---

# Key Findings

| Finding | Supporting Evidence | Business Interpretation |
|----------|---------------------|-------------------------|
| New-visitor sessions view an item less often than returning sessions, and the gap meets the Analysis Rules | 19.97% against 25.13%; −5.16 points (−5.53 to −4.79); −20.5% relative; BH-adjusted $p = 2.30 \times 10^{-164}$; holds without the peak weeks and without placeholder-medium sessions | New-visitor sessions are where a `view_item` test is aimed |
| Organic, referral and cpc differ from the rest, but by less than the gap worth acting on | Relative gaps 3.0%, 4.5%, 5.4%, all with BH-adjusted $p \le 0.001$; same in the seasonal check | Medium does not set the target of the test |
| Device category shows no gap at `view_item` | Gaps within ±0.15 points; BH-adjusted $p$ 0.42 to 0.78 | A test does not need to be split by device |
| Repeated sessions from the same user made naive intervals too narrow | Clustering alone widened the standard error by 18.7% for new versus returning and 10.8% to 12.5% for device | Session-level comparisons in this data need user-clustered standard errors (A-003 rejected) |

---

# Business Interpretation

Of the segments fixed in Phase 0, only new versus returning status separates sessions that view an item from those that do not by more than the threshold set before the analysis. In this sample, about one in five new-visitor sessions views an item, against one in four returning sessions, and that holds without the Black Friday and Cyber Monday weeks and without sessions whose traffic medium is a placeholder. Device does not separate them, and medium does so only by small amounts. Under the decision rule fixed in Phase 0, the gap points to where a test should be aimed; it does not show what a change would achieve, because no change was randomised in this data (A-002).

---

# Recommendations

| Recommendation | Evidence | Expected Impact |
|----------------|----------|-----------------|
| Prioritise an A/B test at the `view_item` step aimed at new-visitor sessions | The only gap meeting the Analysis Rules: −5.16 points, −20.5% relative, holding in both sensitivity checks | Not estimable from this data (A-002); the test measures it |
| Do not split that test's target by device or traffic medium | No device gap after correction; medium gaps 3.0% to 5.4% relative, under the 10% threshold | Keeps the test to one target segment |
| Use user-clustered standard errors for any session-level comparison in this data | Clustering alone widened the standard error by up to 18.7% | Intervals that reflect repeated sessions from the same user |

---

# Assumptions

| Assumption | Reason | Potential Impact |
|------------|--------|------------------|
| Different `user_pseudo_id` values behave independently (A-007) | Clustered standard errors treat users as independent | One person on several browsers or devices counts as several users, so intervals could still be slightly too narrow |
| `FARM_FINGERPRINT` gives each user a distinct key | A collision would merge two users' clusters | Checked: 270,154 distinct keys, equal to the users in the clean layer |

---

# Limitations

- A gap that meets the rules marks where to test, not the effect of a change (A-002).
- The sample is obfuscated: results describe the sample, not the store.
- `view_item` records whether a session viewed a product page; the data does not show why a session did not.
- Benjamini-Hochberg is proven for independent or positively related tests; levels of one dimension compared with the rest are partly negatively related. With one comparison far below the threshold and the others far above it or under 10% relative, the decision does not rest on this.
- Clustering by `user_pseudo_id` does not join one person's sessions across browsers or devices (A-007).

---

# Future Work

- Size the recommended A/B test with the sample-size formula, using the new-visitor sessions' rate of 19.97% as the baseline and a minimum effect set by the business.
- Check that `view_item` fires on every product page view before the test, so the outcome measures what it is meant to.

---

# Phase Deliverables

- [x] Feature engineering documented
- [x] Advanced analysis completed
- [x] Validation completed
- [x] Performance metrics recorded
- [x] Findings documented
- [x] Recommendations prepared
- [x] Limitations documented

---

# Methods Explained

### Segment tests (difference in proportions, clustered by user)

- **Decision:** as fixed in Phase 3 (`docs/phase_03_method_selection.md` → Methods Explained), run on 8 comparisons with BH at $q = 0.10$ and the 10% relative-gap rule.
- **Alternatives considered:** recorded in Phase 3.
- **How to read the result:** `gap_pp` and its interval are in points of sessions viewing an item; `meets_rules` is True only when both parts of the rule hold.

### Splitting the standard error ratio

- **Decision:** a robust (HC1) fit without clustering was added to every comparison, so the clustered-to-naive ratio splits into robust-to-naive (separate group variances instead of one pooled variance) and clustered-to-robust (clustering alone).
- **Alternatives considered:** reading the clustered-to-naive ratio alone, which cannot explain a ratio below 1 (cpc, 0.983).
- **How to read the result:** clustered-to-robust is the effect of repeated sessions from the same user; robust-to-naive reflects each group's rate and size, not clustering.

### Relative gap for new versus returning

- **Decision:** "new" is tested against the rest (returning), so the relative gap is measured against returning sessions' rate: −20.5%.
- **Alternatives considered:** returning against new gives +25.8%; the p-value is the same either way, and both exceed 10%.
- **How to read the result:** the direction is a convention; the decision does not depend on it.

### User key

- **Decision:** `FARM_FINGERPRINT(user_pseudo_id)` computed in BigQuery as the cluster identifier.
- **Alternatives considered:** downloading `user_pseudo_id` itself, which brings a pseudonymous identifier to the local machine with no gain.
- **How to read the result:** the key only says which sessions share a user; 270,154 distinct keys confirm no users merged.

---

# Exit Checklist

Proceed only when:

- [x] The selected analytical method has been completed.
- [x] Results have been validated.
- [x] Effect sizes reported with confidence intervals, not p-values alone.
- [x] Practical significance stated against the threshold set in advance.
- [x] Multiple comparisons handled: primary comparison fixed in advance, others marked exploratory or corrected.
- [x] No split or filter on a variable measured after assignment (experiments). Not applicable: observational data.
- [x] Predictive inputs were known before the outcome; performance measured on held-out data. Not applicable: no predictive model.
- [x] Random seeds set for every random step. No random step; `RANDOM_SEED = 42` kept in configuration.
- [x] Findings are supported by evidence.
- [x] Business implications have been clearly explained.
- [x] Assumptions and limitations have been documented.
- [x] Recommendations are ready for stakeholder communication.
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] `python3 tools/check_phase.py 4` passes (includes every notebook run from a fresh kernel)

---

# Notes

Charts follow v3.6.8 Chart Selection and the register in `docs/charts.md`. The interval chart in notebook 04 (deviation: each gap against zero) is not saved; whether it is kept, with a finding title and a register row, is decided in Phase 5.

Background: analyst-knowledge-base `02-statistics-and-maths/03-statistical-inference.md` → Difference in proportions when observations repeat.
