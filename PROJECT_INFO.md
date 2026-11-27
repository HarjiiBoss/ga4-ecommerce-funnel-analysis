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

Set before any outcome data was examined.

| Rule | Value | Reason |
|------|-------|--------|
| Segment definitions | Device category: `device.category`. Traffic medium: the session's `medium` event parameter if Phase 1 finds it filled on session events, otherwise the user's first-acquisition medium (`traffic_source.medium`), labelled "first-touch medium". New versus returning: `ga_session_number` = 1 is new, above 1 is returning; sessions without it are left out of this split and counted | Fixed definitions stop segments being regrouped after the results are seen. Which medium field is used is decided in Phase 1 from fill rates only, before any funnel outcome is computed |
| Where segments are compared | At the funnel step with the most sessions lost. Segment gaps at other steps are reported as exploratory, without the correction | One pre-chosen comparison point keeps the number of corrected comparisons small, and it is the step the decision acts on |
| What each comparison is | Each segment level against all other sessions at that step (one level against the rest), two-sided; a two-level split (new versus returning) is one comparison | A two-sided test allows a segment to be better or worse than the rest; comparing against the rest gives every level the same baseline |
| Minimum segment size | 400 sessions reaching the previous step, in the segment and in the rest. Smaller segments are reported descriptively, flagged as small, and left out of the corrected comparisons | At 400 sessions the widest possible 95% interval for a proportion is about ±4.9 percentage points. This is a precision judgement with no cost data behind it |
| Correction for multiple comparisons | Benjamini-Hochberg at q = 0.10, applied to every comparison that meets the minimum segment size | Many segment comparisons produce some gaps by chance. Each lead goes to an A/B test before any change ships, so a share of false leads up to 10% is accepted; a stricter correction would miss real gaps |
| Gap worth acting on | A gap counts only if its Benjamini-Hochberg adjusted p-value is at most 0.10 and the segment's step conversion differs from the rest's by at least 10% of the rest's rate | A significant gap can still be too small to justify a test. A relative threshold is used because the step's base rate is not known yet. The 10% value is a judgement with no business data behind it |

**Blinding:** When these rules were set (27 November 2026), the author had not read or watched any published analysis of this dataset's results and had not queried the dataset. The rules were drafted with an AI assistant, which did not look up or use published results for this dataset; its training data may include such material, so the analysis is blinded on the author's side only. Published analyses of this dataset will not be read until the Phase 4 results are written.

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
| Step conversion and sessions lost, by funnel step (primary) | Where in the checkout path sessions stop, and how many | Session-based, ordered; steps ranked by sessions lost; user-based funnel as a sensitivity check |
| Session conversion rate (secondary) | How often a visit includes a purchase | Denominator is all sessions |
| Week-N retention (secondary) | Whether new users come back in later weeks | Weekly cohorts of new users; cells that end after 31 January 2021 are not observable |
| Revenue recorded in the sample (supporting) | Scale of purchasing in the sample | Obfuscated; never carries the main conclusion |
| Average order value (supporting) | Typical size of a transaction | Reported with the median transaction value |

## Step conversion and sessions lost, by funnel step (primary)

| Question | Answer |
|----------|--------|
| What is measured? | For each step of the checkout funnel, the share of sessions reaching the previous step that go on to reach this one, and the number that do not |
| Why does it matter? | It locates the step where the most sessions stop, which is the step the Decision supported line acts on |
| How is it calculated? | Step conversion(k) = sessions reaching step k ÷ sessions reaching step k−1; drop-off(k) = 1 − step conversion(k); sessions lost(k) = sessions reaching step k−1 − sessions reaching step k. Steps: all sessions → `view_item` → `add_to_cart` → `begin_checkout` → `add_shipping_info` → `add_payment_info` → `purchase`. A session reaches step k if it reached step k−1 and has a step-k event at or after its first step-(k−1) event. Steps are ranked by sessions lost, with drop-off reported alongside |
| What is one unit? | One session: a distinct `user_pseudo_id` and `ga_session_id` pair |
| What is the denominator? | Sessions reaching the previous step; for the first step, all sessions in the window |
| Over what time window? | The full sample, 1 November 2020 to 31 January 2021 (dates from the dataset documentation, confirmed in Phase 1) |
| In what units or currency? | Percentage of sessions (step conversion, drop-off); number of sessions (sessions lost) |
| What assumptions exist? | Funnel events are recorded in the order they happened, and `ga_session_id` identifies one visit. Phase 1 checks both: events out of order within a session, and events without a `ga_session_id` |
| What are the limitations? | One person on two devices counts as two users, and their sessions are not linked. A session that skips a step (for example, a purchase with no `begin_checkout` event) counts as stopping at the skipped step. Obfuscation may have removed or altered events |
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
| What is measured? | Purchase revenue in US dollars recorded in the sample |
| Why does it matter? | It gives scale to purchasing in each segment; it does not carry the main conclusion |
| How is it calculated? | Sum of `ecommerce.purchase_revenue_in_usd` over distinct `transaction_id` values on `purchase` events |
| What is one unit? | One transaction |
| What is the denominator? | None; it is a total |
| Over what time window? | The full sample, and by week in Phase 2 |
| In what units or currency? | US dollars, as recorded in the sample |
| What assumptions exist? | One `transaction_id` is one order; duplicate and missing IDs are checked in Phase 1 |
| What are the limitations? | The sample is obfuscated, so totals do not reflect the store's actual revenue; always labelled "revenue recorded in the sample" |
| How will decisions change? | None directly; it adds context to the size of each step and segment |

## Average order value (supporting)

| Question | Answer |
|----------|--------|
| What is measured? | Average revenue recorded per transaction |
| Why does it matter? | It shows whether segments differ in order size as well as in conversion |
| How is it calculated? | Revenue recorded in the sample ÷ distinct transactions with a revenue value |
| What is one unit? | One transaction |
| What is the denominator? | Distinct transactions with a non-null `purchase_revenue_in_usd` |
| Over what time window? | The full sample |
| In what units or currency? | US dollars per transaction, as recorded in the sample |
| What assumptions exist? | As for revenue recorded in the sample |
| What are the limitations? | A few large orders pull the mean up, so the median transaction value is reported alongside; obfuscation applies as above |
| How will decisions change? | Context only |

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
