# Assumption Register

This register tracks every significant assumption in the project, from when it is made until it is validated, revised or retired. The Phase 0 snapshot is in [PROJECT_INFO.md](../PROJECT_INFO.md) → Initial Assumptions; this register is the version kept up to date. A status changes only after the check has actually been carried out.

| ID | Assumption | Category | Reason | Phase | Potential Impact | Validation Status | Owner |
|----|------------|----------|--------|-------|------------------|-------------------|-------|
| A-001 | Country splits the sample into many small segments and placeholder values, so it is reported as exploratory and kept out of the corrected comparisons | Data | Judgement made in Phase 0, before any data was examined; the obfuscation note in the dataset documentation mentions `<Other>` placeholders | 0 | If country segments turn out large and clean, a real country gap would be reported only descriptively | Partially Validated (2026-11-28: `country` has 109 values and no NULL, empty or `<Other>` values, `outputs/profile_field_fill.csv`; segment sizes checked in Phase 2) | Taofeek Salami |
| A-002 | A funnel gap found in this observational data identifies where to test, not the effect a change would have | Analytical | No change was randomised in this data, so differences between segments can reflect who the visitors are, not the step itself | 0 | Treating a gap as an effect would overstate what a fix would deliver | Not testable | Taofeek Salami |
| A-003 | Sessions are treated as independent in the segment comparisons until Phase 3 decides how to account for several sessions from the same user | Analytical | Sessions from the same user are related, which makes intervals that treat them as separate too narrow | 0 | Too-narrow intervals would let more gaps pass the Analysis Rules than the data supports | Rejected (2026-11-29: clustering by user alone widened standard errors by 18.7% for new versus returning and 10.8% to 12.5% for device levels, `outputs/q4_segment_tests.csv`; tests use clustered standard errors, and the decision is the same with naive ones) | Taofeek Salami |
| A-004 | The Analysis Rules were set without knowledge of this dataset's results | Analytical | The author had not seen published analyses of the dataset or queried it before 27 November 2026; the AI assistant used did not look up published results, but its training data may include them | 0 | If the rules were shaped by prior knowledge of the results, gaps that pass them would be weaker evidence than they appear | Not testable | Taofeek Salami |
| A-005 | The sample covers 1 November 2020 to 31 January 2021 | Data | Stated in Google's dataset documentation | 0 | A shorter or longer window would change the cohort and retention windows and the Black Friday sensitivity check | Validated (2026-11-28: `event_date` runs from 2020-11-01 to 2021-01-31 and matches the UTC timestamp date on every event, `outputs/quality_dates.csv`) | Taofeek Salami |
| A-006 | `ga_session_id` identifies one visit, and funnel events are recorded in the order they happened | Data | The session-based ordered funnel depends on both | 0 | Missing session IDs or events out of order would misstate step counts | Partially Validated (2026-11-28: `ga_session_id` is filled on every event; event order holds within a 1-second tolerance except for 541 sessions with checkout logged a minute or more before the cart, `outputs/quality_out_of_order_gaps.csv`) | Taofeek Salami |
| A-007 | Different `user_pseudo_id` values behave independently in the segment tests | Analytical | Clustered standard errors allow for relation between sessions of one user but not between users; `user_pseudo_id` identifies a browser or app instance, not a person | 3 | A person on several devices counts as several users, so intervals could remain slightly too narrow | Not testable | Taofeek Salami |

---

# High-Risk Assumptions

| ID | Reason for High Risk | Mitigation Plan |
|----|----------------------|-----------------|
| A-002 | The recommendation rests on a gap in observational data; if the gap reflects who new visitors are rather than the step itself, a change at `view_item` may not move it | The recommendation is a test, not a change: an A/B test at `view_item` for new-visitor sessions measures the effect directly, and every deliverable states that the gap shows where to test, not what a change would gain |

---

# Validation Status Definitions

| Status | Meaning |
|---------|---------|
| Untested | The assumption has not yet been evaluated. |
| Partially Validated | Some supporting evidence exists, but uncertainty remains. |
| Validated | Evidence supports the assumption within the scope of the project. |
| Rejected | Evidence indicates the assumption was incorrect. |
| No Longer Applicable | The assumption is no longer relevant due to changes in scope or analysis. |
| Not testable | A pre-specified decision or framing that data cannot confirm or reject. Recorded for transparency. |

---

# Review Checklist

Before completing the project, confirm:

- [ ] Every major assumption has been documented.
- [ ] Assumptions are clearly distinguished from observations.
- [ ] Validation status has been updated where applicable.
- [ ] High-risk assumptions have been identified.
- [ ] Business recommendations acknowledge any unresolved assumptions.
