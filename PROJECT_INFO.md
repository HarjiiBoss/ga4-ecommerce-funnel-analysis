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

At which step of the session-based checkout funnel does the sample lose the most sessions, and do device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules?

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

| Metric | Type | Null Hypothesis (H₀) | Alternative Hypothesis (H₁) |
|--------|------|----------------------|-----------------------------|
| Step conversion at the step with the most sessions lost | Primary: one test per segment level that meets the minimum segment size | The segment level's step conversion equals that of all other sessions at the step | The two differ (two-sided) |

The tests are read with the correction and thresholds in Analysis Rules. The test method is chosen in Phase 3.

---

# Analysis Rules

Set before any outcome data was examined.

| Rule | Value | Reason |
|------|-------|--------|
| Segment definitions | Device category: `device.category`. Traffic medium: the session's own `medium` event parameter if at least 95% of sessions have a value other than NULL, an empty string or `<Other>` on at least one of their events; otherwise the user's first-acquisition medium (`traffic_source.medium`), labelled "first-touch medium". New versus returning: `ga_session_number` = 1 is new, above 1 is returning; sessions without it are left out of this split and counted. Placeholder levels of any segment (`<Other>`, `(data deleted)`, `(not set)`) are reported descriptively and kept out of the corrected comparisons | Fixed definitions stop segments being regrouped after the results are seen. The 95% completeness threshold was set on 28 November 2026, before the medium fill rate was seen; below it, an "unknown" medium group would be large enough to skew segment comparisons. The placeholder rule was added on 28 November 2026, after the medium values were profiled and before any funnel or conversion figure was computed: a placeholder is not a channel or device a team can act on |
| Where segments are compared | At the funnel step with the most sessions lost. Segment gaps at other steps are reported as exploratory, without the correction | One pre-chosen comparison point keeps the number of corrected comparisons small, and it is the step the decision acts on |
| What each comparison is | Each segment level against all other sessions at that step (one level against the rest), two-sided; a two-level split (new versus returning) is one comparison | A two-sided test allows a segment to be better or worse than the rest; comparing against the rest gives every level the same baseline |
| Minimum segment size | 400 sessions reaching the previous step, in the segment and in the rest. Smaller segments are reported descriptively, flagged as small, and left out of the corrected comparisons | At 400 sessions the widest possible 95% interval for a proportion is about ±4.9 percentage points. This is a precision judgement with no cost data behind it |
| Correction for multiple comparisons | Benjamini-Hochberg at q = 0.10, applied to every comparison that meets the minimum segment size | Many segment comparisons produce some gaps by chance. Each lead goes to an A/B test before any change ships, so a share of false leads up to 10% is accepted; a stricter correction would miss real gaps |
| Gap worth acting on | A gap counts only if its Benjamini-Hochberg adjusted p-value is at most 0.10 and the segment's step conversion differs from the rest's by at least 10% of the rest's rate | A significant gap can still be too small to justify a test. A relative threshold is used because the step's base rate is not known yet. The 10% value is a judgement with no business data behind it |
| Seasonal sensitivity check | Repeat the segment comparisons at the chosen step without sessions dated 23 November to 6 December 2020 (`event_date`), the two weeks containing Black Friday (27 November) and Cyber Monday (30 November). Report whether each gap that met the rules still does; the primary result is not replaced | The window includes the peak shopping period. The dates are fixed before any outcome data, so the excluded weeks cannot be chosen after seeing which ones change the result |
| Cart-optional sensitivity funnel | Repeat the funnel and step ranking with `add_to_cart` optional: `begin_checkout` counts if it follows `view_item` in the session (with the 1-second tolerance), whether or not a cart event is present. If the step with the most sessions lost differs between the two funnels, both are reported, and the difference is treated as a tracking question for the cart and checkout steps | Added on 28 November 2026 after the Phase 1 quality checks showed 4,766 sessions reaching checkout with no cart event before it in any session; the data cannot show whether these visitors skipped the cart or the event was not recorded. Set after session counts per funnel event were seen in those checks, before the ordered funnel or the step ranking was computed |

**Blinding:** When these rules were set (27 November 2026), the author had not read or watched any published analysis of this dataset's results and had not queried the dataset. The rules were drafted with an AI assistant, which did not look up or use published results for this dataset; its training data may include such material, so the analysis is blinded on the author's side only. Published analyses of this dataset will not be read until the Phase 4 results are written.

---

# Stakeholders

| Stakeholder | Role | Decision Supported | Needs from the Result |
|-------------|------|--------------------|-----------------------|
| E-commerce product manager | Primary. Owns the purchase journey and the test roadmap | Which funnel step, and which segment if any, to prioritise for an A/B test | Step-to-step drop-off with numerators and denominators; segment gaps with 95% intervals; which gaps meet the Analysis Rules |
| Growth and marketing lead | Secondary. Owns acquisition channels | Whether any traffic medium shows a funnel gap worth raising with the product team | Funnel and session conversion by traffic medium; weekly cohort retention |

---

# Business Objectives

- Identify the funnel step that loses the most sessions, with its drop-off rate and the number of sessions lost.
- Establish whether device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules.
- Describe weekly retention of new users and the revenue recorded in the sample, as context for the funnel.
- Recommend which step, and which segment if any, to test first.

---

# Success Criteria

- Every rate is published with its numerator, denominator, unit and time window.
- The step ranking and every segment comparison follow the Analysis Rules as set on 27 November 2026; any later change is recorded in Revision History and reported with the findings.
- Raw and clean layers reconcile (rows, users, sessions, transactions, revenue and date range) before Phase 2 starts.
- Every notebook runs from a fresh kernel, and every figure in the write-up is found in the outputs.
- The recommendation is stated at the evidence level the data supports, without causal language.

---

# Scope

## Included

- The GA4 obfuscated sample for the Google Merchandise Store, all daily tables from 1 November 2020 to 31 January 2021.
- The session-based ordered checkout funnel, ranked by sessions lost, with the user-based funnel as a sensitivity check.
- Segment comparisons at the chosen step by device category, traffic medium and new versus returning status.
- Country, reported descriptively and kept out of the corrected comparisons (A-001).
- Weekly cohort retention of new users, revenue recorded in the sample and average order value, as context.

## Excluded

- Engagement measures (engaged sessions, events per session, session length): no decision in this project depends on them.
- Causal claims: no change was randomised in this data, so findings are stated as recorded or associated with.
- Predictive modelling.
- Statements about the store's actual performance: the data is an obfuscated sample.
- Linking users across devices: the sample has no reliable cross-device identifier.

---

# Expected Deliverables

- [ ] README
- [ ] Executive Summary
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

| Dataset | Source | Publisher/uploader | Refresh Frequency | Status |
|----------|--------|--------------------|-------------------|--------|
| GA4 obfuscated sample e-commerce, daily tables `events_YYYYMMDD` | BigQuery public datasets: `bigquery-public-data.ga4_obfuscated_sample_ecommerce` | Google | Historical sample, 1 November 2020 to 31 January 2021 (dataset documentation); checked for changes by the Warehouse Snapshot Check from Phase 1 | Access confirmed 27 November 2026 (`notebooks/00_connection_check.ipynb`). Google's documentation page states no dataset-specific licence; the page's own content is under Creative Commons Attribution 4.0. Provenance is recorded in Phase 1 in `data/raw/SOURCE.txt` and `data/raw/WAREHOUSE_SNAPSHOT.csv` |

---

# Planned Analytical Approach

- **Phase 1:** Record warehouse provenance, decide how the clean-layer build stays within the cost cap, build the clean layer in `p10_ga4`, profile fields and placeholder values, check funnel event order and transaction IDs, choose the traffic-medium field from fill rates, and reconcile raw and clean.
- **Phase 2:** Build the KPI baseline, the session funnel ranked by sessions lost, descriptive segment funnels at the chosen step, weekly cohort retention, and revenue recorded in the sample.
- **Phase 3:** Choose the test for segment gaps, how sessions from the same user are handled (A-003), and the sensitivity checks.
- **Phase 4:** Run the segment comparisons under the Analysis Rules, with the user-based funnel, flagged records and the Black Friday weeks as sensitivity checks.
- **Phase 5:** Write the executive summary first, then the README, project page, dashboard and presentation notes, and run the publication checks before the repository goes public.

---

# Planned Success Metrics

| Metric | Business Meaning | Notes |
|---------|------------------|-------|
| Step conversion and sessions lost, by funnel step (primary) | Where in the checkout path sessions stop, and how many | Session-based, ordered with a 1-second tolerance; steps ranked by sessions lost; the user-based funnel and a cart-optional funnel as sensitivity checks |
| Session conversion rate (secondary) | How often a visit includes a purchase | Denominator is all sessions |
| Week-N retention (secondary) | Whether new users come back in later weeks | Weekly cohorts of new users; cells that end after 31 January 2021 are not observable |
| Revenue recorded in the sample (supporting) | Scale of purchasing in the sample | Summed over orders; obfuscated; never carries the main conclusion |
| Average order value (supporting) | Typical size of an order | Reported with the median order value |

## Step conversion and sessions lost, by funnel step (primary)

| Question | Answer |
|----------|--------|
| What is measured? | For each step of the checkout funnel, the share of sessions reaching the previous step that go on to reach this one, and the number that do not |
| Why does it matter? | It locates the step where the most sessions stop, which is the step the Decision supported line acts on |
| How is it calculated? | Step conversion(k) = sessions reaching step k ÷ sessions reaching step k−1; drop-off(k) = 1 − step conversion(k); sessions lost(k) = sessions reaching step k−1 − sessions reaching step k. Steps: all sessions → `view_item` → `add_to_cart` → `begin_checkout` → `add_shipping_info` → `add_payment_info` → `purchase`. A session reaches step k if it reached step k−1 and has a step-k event no earlier than 1 second before its first step-(k−1) event. Steps are ranked by sessions lost, with drop-off reported alongside |
| What is one unit? | One session: a distinct `user_pseudo_id` and `ga_session_id` pair |
| What is the denominator? | Sessions reaching the previous step; for the first step, all sessions in the window |
| Over what time window? | The full sample, 1 November 2020 to 31 January 2021 (confirmed in Phase 1; dates are in UTC) |
| In what units or currency? | Percentage of sessions (step conversion, drop-off); number of sessions (sessions lost) |
| What assumptions exist? | Every event has a `ga_session_id` (confirmed in Phase 1). Funnel events are recorded in the order they happened, within the 1-second tolerance; the Phase 1 quality checks found steps logged up to a second out of order and set the tolerance from that evidence |
| What are the limitations? | One person on two devices counts as two users, and their sessions are not linked. 4,766 sessions reach `begin_checkout` with no `add_to_cart` event before it in any session; the ordered funnel counts them as stopping at `add_to_cart`, and a cart-optional funnel is reported as a sensitivity check. Obfuscation may have removed or altered events |
| How will decisions change? | The step with the most sessions lost is the one prioritised for testing; segment gaps at that step are judged against the Analysis Rules |

## Session conversion rate (secondary)

| Question | Answer |
|----------|--------|
| What is measured? | The share of sessions that include at least one purchase |
| Why does it matter? | It is the baseline against which funnel and segment gaps are read |
| How is it calculated? | Sessions with at least one `purchase` event ÷ all sessions. Step order is not required, so it can be higher than the funnel's ordered last step; the difference is the number of purchasing sessions that skipped a step, reported in Phase 2 |
| What is one unit? | One session |
| What is the denominator? | All sessions in the window |
| Over what time window? | The full sample, and by week in Phase 2 |
| In what units or currency? | Percentage of sessions |
| What assumptions exist? | A `purchase` event marks a completed order; purchase events without a `transaction_id` are checked in Phase 1 |
| What are the limitations? | It describes the obfuscated sample, not the store's real conversion |
| How will decisions change? | It sets the overall level that each funnel step and segment is compared with |

## Week-N retention (secondary)

| Question | Answer |
|----------|--------|
| What is measured? | The share of a weekly cohort of new users who have any event in week N after their first visit |
| Why does it matter? | It shows whether visitors return, which affects how much a user-based funnel adds to the session-based one |
| How is it calculated? | Cohort: new users grouped by the calendar week (Monday to Sunday) of their `first_visit` event. Week N: days 7N to 7N+6 after the user's first-visit date, for N = 1, 2, … Week-N retention = cohort users with any event in week N ÷ cohort size |
| What is one unit? | One user (`user_pseudo_id`) |
| What is the denominator? | Users in the cohort |
| Over what time window? | Cohorts from the first to the last week of the sample; partial weeks at either end are flagged, and a cell is shown only if week N ends on or before 31 January 2021, otherwise marked not observable |
| In what units or currency? | Percentage of cohort users |
| What assumptions exist? | `first_visit` marks a user's first visit to the store; users whose first visit was before the window have no `first_visit` event in it and are left out of the cohorts |
| What are the limitations? | A user who clears cookies or changes device returns as a new `user_pseudo_id`, which lowers measured retention. Later cohorts have fewer observable weeks |
| How will decisions change? | Supporting only: it describes return behaviour and is not part of the corrected comparisons |

## Revenue recorded in the sample (supporting)

| Question | Answer |
|----------|--------|
| What is measured? | Purchase revenue in US dollars recorded in the sample, summed over orders |
| Why does it matter? | It gives scale to purchasing in each segment; it does not carry the main conclusion |
| How is it calculated? | An order is one real `transaction_id` within one user and session, or one `purchase` event without a real ID (NULL or `(not set)`). Revenue recorded in the sample = sum of `ecommerce.purchase_revenue_in_usd` over orders, each order counted once |
| What is one unit? | One order |
| What is the denominator? | None; it is a total |
| Over what time window? | The full sample, and by week in Phase 2 |
| In what units or currency? | US dollars, as recorded in the sample |
| What assumptions exist? | Purchase events sharing a real ID, user and session are one order recorded more than once; a purchase event without a real ID is a separate order |
| What are the limitations? | The sample is obfuscated, so totals do not reflect the store's actual revenue; always labelled "revenue recorded in the sample". Purchase events without a real ID carry 8.79% of purchase revenue, and any repeats among them cannot be detected. Order revenue and item revenue differ by about $1 on 18.6% of single-event orders; order revenue is used for totals |
| How will decisions change? | None directly; it adds context to the size of each step and segment |

## Average order value (supporting)

| Question | Answer |
|----------|--------|
| What is measured? | Average revenue recorded per order |
| Why does it matter? | It shows whether segments differ in order size as well as in conversion |
| How is it calculated? | Revenue recorded in the sample ÷ number of orders, with orders defined as for revenue |
| What is one unit? | One order |
| What is the denominator? | Orders (every purchase event carries revenue, confirmed in Phase 1) |
| Over what time window? | The full sample |
| In what units or currency? | US dollars per order, as recorded in the sample |
| What assumptions exist? | As for revenue recorded in the sample |
| What are the limitations? | A few large orders pull the mean up, so the median order value is reported alongside; obfuscation applies as above |
| How will decisions change? | Context only |

---

# Known Risks

| Risk | Potential Impact | Mitigation |
|------|------------------|------------|
| Obfuscation has removed or altered funnel events | Step counts and drop-off are misstated | Phase 1 checks step presence and event order; the Decision supported line includes fixing the tracking first when a step cannot be measured |
| Many segment comparisons produce gaps by chance | False leads are reported | Analysis Rules: minimum segment size, Benjamini-Hochberg correction and a gap worth acting on |
| Sessions from the same user are not independent | Intervals are too narrow and too many gaps pass | Handled by the method chosen in Phase 3 (A-003) |
| The window includes Black Friday and December | Funnel rates reflect a seasonal period | Weekly trend shown in Phase 2; Black Friday weeks in and out as a Phase 4 sensitivity check |
| The clean-layer build exceeds the cost cap | The build fails, or the cap is raised without a record | Decided and recorded at the start of Phase 1 |
| Sandbox tables expire after 60 days | The clean layer disappears during the project | The clean layer is rebuilt by a script, and every quoted result is saved to `outputs/` |
| Prior knowledge of published results | Gaps that pass the rules are weaker evidence | Blinding statement in Analysis Rules; no published analyses of this dataset read until the Phase 4 results are written |

---

# Constraints

- Data: an obfuscated three-month sample, so every figure describes the sample and later cohorts have only a few observable weeks of retention.
- Identity: `user_pseudo_id` identifies a browser or device, not a person.
- Tools: BigQuery sandbox, where tables expire after 60 days; every query job is capped at 1 GB scanned unless a recorded decision raises the cap for one job.
- Licence: no dataset-specific licence is stated in Google's documentation.

---

# Initial Assumptions

| Assumption | Reason | Validation Planned |
|------------|--------|--------------------|
| The sample covers 1 November 2020 to 31 January 2021 | Stated in Google's dataset documentation | Phase 1 date-range check (A-005) |
| `ga_session_id` identifies one visit, and funnel events are recorded in the order they happened | Required by the session-based ordered funnel | Phase 1: events without a `ga_session_id`, and events out of order within a session (A-006) |
| Country splits the sample into many small segments and placeholder values | Judgement made before any data was examined | Phase 1 profiling (A-001) |
| Sessions can be treated as independent until Phase 3 decides otherwise | Simplifies the Phase 2 description | Method chosen in Phase 3 (A-003) |

This table is the Phase 0 snapshot. Validation results are tracked in [docs/assumption_register.md](docs/assumption_register.md).

---

# Dependencies

- [x] GCP project with the BigQuery API enabled (sandbox), shared with Project 9
- [x] Application Default Credentials set up on this computer
- [x] Read access to `bigquery-public-data.ga4_obfuscated_sample_ecommerce` (checked 27 November 2026)
- [x] Decision on how the Phase 1 clean-layer build stays within the cost cap (docs/phase_01_data_preparation.md → Methods Explained)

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

Confirmed in `notebooks/00_connection_check.ipynb` (27 November 2026):

- The source dataset is stored in location US.
- The schema of `events_20210131` has no session-level traffic-source columns; `traffic_source` holds `medium`, `name` and `source`.
- Every `user_properties` field is typed INT64, including `string_value`.

Confirmed in `notebooks/01_data_loading.ipynb` and `notebooks/02_cleaning_eda.ipynb` (28 November 2026):

- The source has 92 daily tables, `events_20201101` to `events_20210131`, holding 4,295,584 events.
- `ga_session_id` and `ga_session_number` are stored in the integer field on every event; `medium` is stored as a string, on 33.5% of events.
- `user_id` is empty on every event, so the sample has no logged-in identifier.
- 68.54% of sessions carry a session-level medium, below the 95% threshold, so the traffic-medium segment uses the first-touch medium.
- The data holds placeholder values beyond those in Google's documentation: `(data deleted)` in both medium fields, and `(not set)` as the only `transaction_id` value on non-purchase events.

From Google's dataset documentation only, checked in Phase 1:

- The sample covers 2020-11-01 to 2021-01-31: the table names match; the first and last event dates are checked with the timestamp checks.
- Internal consistency may be limited: checked by the Phase 1 quality checks.

# Revision History

| Date | Version | Summary |
|------|---------|---------|
| 2026-10-30 | 1.0 | Initial project charter created. |
| 2026-11-27 | 1.1 | Phase 0 scoping completed: business question, metric definitions, Analysis Rules with the blinding statement, scope, risks and constraints. |
| 2026-11-28 | 1.2 | Analysis Rules: a 95% session completeness threshold added to the traffic-medium segment definition, set before the medium fill rate was seen. |
| 2026-11-28 | 1.3 | Analysis Rules: placeholder segment levels reported descriptively and kept out of the corrected comparisons; added after the medium values were profiled, before any outcome was computed. |
| 2026-11-28 | 1.4 | Primary metric: 1-second ordering tolerance, set from the Phase 1 timing evidence; cart-optional sensitivity funnel added to Analysis Rules; orders and revenue redefined so that duplicate purchase events count once and purchases without a real ID are kept. Changes made after the Phase 1 quality checks, before any funnel or revenue figure was computed. |
