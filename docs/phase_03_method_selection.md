# Phase 3 — Analytical Method Selection

> This document records the analytical reasoning used to determine whether advanced analytical methods are required after completing **Phase 2 — Business Analysis**.
>
> The purpose of this phase is **not to build models**, but to ensure that any analytical method selected is appropriate for the business question, supported by the available evidence, and justified according to the principles of the Data Analysis Playbook.
>
> Always select the **simplest method capable of answering the business question**.

---

# Phase Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Phase | Phase 3 — Analytical Method Selection |
| Status | Complete |
| Started | 2026-11-29 |
| Completed | 2026-11-29 |
| Analyst | Taofeek Salami |
| Last Updated | 2026-11-29 |

---

# Phase Objective

Phase 2 ranked `view_item` as the step that loses the most sessions and described each segment's share of sessions viewing an item against the rest. It did not test whether any gap is larger than chance, and it treated sessions as independent although 360,129 sessions come from 270,154 users (A-003). This phase chooses the test for the segment comparisons, how its standard errors allow for repeated sessions, the comparisons it covers and the sensitivity checks, before any test is run.

---

# Business Question

At which step of the session-based checkout funnel does the sample lose the most sessions, and do device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules?

Phase 2 answered the first part (`view_item`). This phase plans the test for the second part.

---

# Remaining Analytical Questions

- Is the new versus returning gap at `view_item` (19.97% against 25.13% of sessions viewing an item) larger than chance under the Analysis Rules, once several sessions from the same user are accounted for (A-003)?
- Do the device and first-touch medium gaps, all below 10% relative in Phase 2, stay below the Analysis Rules when tested with the correction?
- Do the results hold without sessions dated 23 November to 6 December 2020 (seasonal sensitivity check), and without sessions whose first-touch medium is a placeholder?

---

# Decision to Proceed

Phase 4 is required because the Analysis Rules count a gap only when its Benjamini-Hochberg adjusted p-value is at most 0.10 and its relative gap is at least 10%. Phase 2 gives the gaps but no p-values, and a p-value that treats each session as independent would be too small, because sessions from the same user are related. Descriptive analysis cannot say which gaps meet the rules.

---

# Method Selection Framework

| Business Question | Selected |
|-------------------|:--------:|
| What happened? (Descriptive) | ☐ |
| Where is the problem? (Diagnostic) | ☐ |
| Is the difference meaningful? (Statistical Inference) | ☑ |
| What is likely to happen? (Predictive Modelling) | ☐ |
| When will it happen? (Forecasting / Survival Analysis) | ☐ |
| Did the intervention work? (Experimentation / Causal Analysis) | ☐ |
| What happens under uncertainty? (Scenario Analysis / Monte Carlo Simulation) | ☐ |

---

# Selected Analytical Method

| Item | Description |
|------|-------------|
| Method | Difference in proportions with standard errors clustered by user: for each comparison, a linear regression of `viewed` (1 if the session viewed an item, else 0) on `in_level` (1 if the session is in the segment level, else 0), fitted with `statsmodels` OLS and `cov_type="cluster"`, grouped by `user_pseudo_id`. The slope equals the gap in proportions. The naive (independent-session) standard error is reported alongside. |
| Reason for Selection | It is the simplest method that gives one p-value and one 95% interval per comparison, which Benjamini-Hochberg needs, while allowing for repeated sessions from the same user and for users who have both a new and a returning session. |
| Expected Output | For each of the 8 comparisons: sessions, view rates, gap in points, relative gap, naive and clustered standard errors and their ratio, 95% interval, p-value, BH-adjusted p-value, and whether the gap meets the Analysis Rules. |
| Business Decision Supported | Which segment or segments, if any, an A/B test at `view_item` should target, or whether the test should be aimed at all sessions (PROJECT_INFO.md → Primary Business Question). |

---

# Alternative Methods Considered

| Method | Reason Not Selected |
|--------|----------------------|
| Two-proportion z-test on sessions | Assumes every session is independent, which A-003 says is false; its intervals would be too narrow. Its standard error is still reported, as the naive comparison. |
| Bootstrap resampling users | Respects the user as the unit, but needs thousands of refits on 360,129 sessions, a random seed, and an extra step to turn intervals into the p-values BH uses. Clustered standard errors give the same protection directly, with 270,154 clusters. |
| User-level comparison (share of users who ever viewed an item) | Avoids repeated sessions, but new versus returning is not defined per user, since one user can be both, and the funnel metric fixed in Phase 0 is per session. |
| Chi-square test across all levels of a dimension | Answers whether a dimension differs at all, not which level differs from the rest, which is the comparison the Analysis Rules fix. |

---

# Evidence Required

- At least 400 sessions in every compared level (met: the smallest, tablet, has 8,002).
- Many clusters for the clustered standard errors: 270,154 users.
- One row per session with `user_pseudo_id`, the segment fields and the `viewed` flag, read from the `p10_ga4.sessions` view.
- Rates from the Phase 4 query that match `outputs/q2_4_segments_view_item.csv` for every level.
- Session start dates, for the seasonal sensitivity check.

---

# Assumptions

| Assumption | Reason | Potential Impact |
|------------|--------|------------------|
| Different `user_pseudo_id` values behave independently (A-007) | Clustered standard errors allow for any relation within a user but none between users | A person using two browsers or devices counts as two users, so some relation is left out and intervals could still be slightly too narrow |
| The normal approximation holds for each slope | Every level has at least 8,002 sessions and over 1,700 viewing sessions | None expected at these sizes |
| BH controls the false discovery rate for these 8 tests | BH is proven for independent or positively related tests; levels of one dimension compared with the rest are partly negatively related | Small with $m = 8$; recorded as a limit of the correction |

---

# Validation Plan

**Primary comparison:** new versus returning at `view_item`, the only Phase 2 gap above 10% relative. It is tested within the family below, not alone.

**Comparison family ($m = 8$), each level against the rest, two-sided:** device (desktop, mobile, tablet), first-touch medium (organic, (none), referral, cpc), and new versus returning (one comparison). Placeholder medium levels (`<Other>`, `(data deleted)`) and country stay descriptive (Analysis Rules; A-001).

| Validation Activity | Purpose |
|---------------------|---------|
| Match each level's sessions and view rate to `outputs/q2_4_segments_view_item.csv` | KPI reconciliation: Phase 4 tests the same numbers Phase 2 described |
| Check that each regression slope equals the Phase 2 gap in points | Confirms the regression is the difference in proportions |
| Report naive and clustered standard errors and their ratio for each comparison | Measures A-003; a ratio below 1 is investigated before results are read |
| Apply BH at $q = 0.10$ to the 8 p-values together | The correction fixed in Phase 0 |
| Count a gap only if BH-adjusted $p \le 0.10$ and relative gap $\ge 10\%$ | The Analysis Rules decision, applied as written |
| Seasonal sensitivity: repeat the 8 comparisons without sessions starting 23 November to 6 December 2020, with BH over those 8 | Shows whether results depend on the Black Friday and Cyber Monday weeks |
| Placeholder sensitivity: repeat the device and new versus returning comparisons without placeholder-medium sessions, with BH over those 4 | Shows whether placeholder sessions drive those results |
| Cart-optional and user-based funnels | Recorded from Phase 2, not re-run: both rank `view_item` first, the `view_item` step is the same in the cart-optional funnel, and new versus returning is not defined per user |

The method has no random step. `RANDOM_SEED = 42` stays in the configuration in case a later step needs one.

---

# Expected Deliverables

- Phase 4 query in `sql/04_segment_tests.sql`: one row per session with `user_pseudo_id`, segment fields, session date and `viewed`, read into memory and not saved.
- `notebooks/04_segment_tests.ipynb` running the 8 regressions, the correction and both sensitivity checks.
- `outputs/q4_segment_tests.csv`: one row per comparison, aggregates only.
- `outputs/q4_sensitivity_seasonal.csv` and `outputs/q4_sensitivity_no_placeholder.csv`.
- A business reading of which gaps meet the Analysis Rules, and the recommendation it leads to.

---

# Risks & Limitations

- A gap that meets the rules marks where to test, not the effect a change would have (A-002).
- One person on several devices or browsers counts as several users, so the clustering can miss some relation between sessions (A-007).
- The sample is obfuscated: results describe the sample, not the store.
- `view_item` measures whether a session views a product page, not why it does not.
- The session-level extract holds `user_pseudo_id` for 360,129 sessions. It is kept in memory only, and `outputs/` holds aggregates only (security_notes.md).

---

# Decision Summary

The remaining question is whether segment gaps at `view_item` are larger than chance under rules fixed in Phase 0. A difference in proportions answers it directly, and fitting it as a regression with standard errors clustered by user removes the one assumption the plain two-proportion test gets wrong here: that sessions from the same user are independent. Bootstrap and user-level comparisons were set aside as slower or unable to define new versus returning. The 8 comparisons and both sensitivity checks are fixed before any test is run.

---

# Phase Deliverables

- [x] Remaining analytical questions identified
- [x] Business question classified
- [x] Analytical method selected
- [x] Method justification documented
- [x] Assumptions recorded
- [x] Validation plan prepared
- [x] Risks and limitations documented

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in financial-model-foundation. Delete the example block if the phase used none. -->

# Methods Explained

### Difference in proportions with user-clustered standard errors

- **Decision:** each comparison is the regression $\text{viewed}_i = \beta_0 + \beta_1 \cdot \text{in\_level}_i + \varepsilon_i$, fitted by OLS. With one 0/1 predictor, $\hat{\beta}_1 = \hat{p}_{\text{level}} - \hat{p}_{\text{rest}}$, the gap in proportions. Standard errors are cluster-robust, grouped by `user_pseudo_id` (`statsmodels`, `cov_type="cluster"`), and the naive standard error is reported next to them.
- **Alternatives considered:** the two-proportion z-test treats sessions as independent; a user bootstrap gives similar protection more slowly; a user-level comparison cannot define new versus returning.
- **How to read the result:** the gap and its 95% interval are in percentage points of sessions viewing an item. The ratio of clustered to naive standard error shows how much repeated sessions widen the interval. A significant gap marks where to test, not what a change would achieve.

### Comparison family and decision rule

- **Decision:** 8 comparisons, each level against the rest, two-sided: device (3), first-touch medium without placeholders (4), new versus returning (1). BH at $q = 0.10$ across all 8. A gap counts only with adjusted $p \le 0.10$ and relative gap $\ge 10\%$. New versus returning is the primary comparison.
- **Alternatives considered:** testing only new versus returning, the one gap above 10% relative in Phase 2. That was rejected: the family comes from the Analysis Rules, and dropping comparisons after seeing their gaps would choose tests by their results.
- **How to read the result:** device and medium levels can be significant yet still not count, because their Phase 2 relative gaps are below 10%.

### Sensitivity checks

- **Decision:** two new checks in Phase 4. Seasonal: without sessions starting 23 November to 6 December 2020, all 8 comparisons. Placeholder: without placeholder-medium sessions, the 4 device and new versus returning comparisons. BH is applied within each set. The cart-optional and user-based funnels are carried over from Phase 2.
- **Alternatives considered:** re-running the funnel checks. Not needed: both rank `view_item` first, and the step is identical in the cart-optional funnel.
- **How to read the result:** a sensitivity result is reported beside the primary one and does not replace it. A gap that meets the rules only with the peak weeks included is reported as dependent on them.

---

# Exit Checklist

Proceed only when:

- [x] The business question clearly requires advanced analysis.
- [x] The selected method is the simplest appropriate approach.
- [x] Method selection has been justified.
- [x] Assumptions have been documented.
- [x] A validation strategy has been defined.
- [x] Expected outputs align with the business decision.
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] `python3 tools/check_phase.py 3` passes (includes every notebook run from a fresh kernel)

---

# Notes

Charts follow v3.6.8 Chart Selection and the register in `docs/charts.md`. No charts were made in this phase.

Background: analyst-knowledge-base `02-statistics-and-maths/03-statistical-inference.md` (difference in proportions, Benjamini-Hochberg) and `05-product-analytics/07-advanced-experimentation.md` §6 (unit of analysis: a per-session standard error is too small when sessions sit within users).
