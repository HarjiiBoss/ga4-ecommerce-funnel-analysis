# Phase 2 — Business Analysis

---

# Phase Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Phase | Phase 2 — Business Analysis |
| Status | Complete |
| Started | 2026-11-28 |
| Completed | 2026-11-29 |
| Analyst | Taofeek Salami |
| Last Updated | 2026-11-29 |

---

# Phase Objective

Describe the checkout funnel, the segments at its weakest step, the weekly trend, retention of new users and revenue recorded in the sample, using the metric definitions and Analysis Rules fixed in Phase 0, so that the questions needing statistical tests are clearly separated for Phase 3.

---

# Business Questions

### Primary Question

At which step of the session-based checkout funnel does the sample lose the most sessions, and do device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules?

### Supporting Questions

- How many sessions, users and purchasing users does the sample record, and what is the session conversion rate?
- What share of sessions moves from each funnel step to the next, overall and by segment?
- Does the funnel look different when counted per user, or with `add_to_cart` optional?
- What share of each weekly cohort of new users returns in later weeks?
- How is the revenue recorded in the sample spread across users, items and item categories?

---

# Analytical Questions

| Business Question | Analytical Question |
|-------------------|---------------------|
| Where does the funnel lose the most sessions? | Sessions reaching each ordered step (1-second tolerance), step conversion, drop-off and sessions lost, ranked by sessions lost (2.2) |
| Does the answer depend on the cart step or on counting sessions? | Step ranking in the cart-optional funnel and the user-based funnel (2.3a, 2.3b) |
| Why do the purchase counts differ between definitions? | First ordered step not reached by each session with a purchase (2.3c) |
| Do segments differ at the chosen step? | Share of sessions viewing an item, by segment level against all other sessions, in percentage points and relative (2.4) |
| How did conversion move over the window? | Session conversion, orders and revenue by Monday-to-Sunday week (2.5, 2.5b) |
| Do new users return? | Week-N retention by weekly cohort, observable cells only (2.6) |
| Where is revenue concentrated? | Item revenue by category; share of revenue from the top 10% of purchasing users; repeat purchasers (2.7a, 2.7b) |

---

# Business Metrics

| Metric | Definition | Unit of Analysis | Denominator | Time Window | Business Purpose |
|--------|------------|------------------|-------------|-------------|------------------|
| Step conversion (rate) | Sessions reaching a step ÷ sessions reaching the previous step | Session | Sessions reaching the previous step | 1 Nov 2020 – 31 Jan 2021 | Where sessions stop |
| Sessions lost | Sessions reaching the previous step − sessions reaching this step | Session | None (a count) | Same | Ranks the funnel steps |
| Session conversion rate | Sessions with at least one purchase ÷ all sessions | Session | All sessions | Same, and by week | Baseline for every gap |
| View rate by segment (rate) | Sessions in a segment level viewing an item ÷ sessions in that level | Session | Sessions in the level | Same | Segment gaps at the chosen step |
| Week-N retention (rate) | Cohort users with any event in days 7N to 7N+6 after first visit ÷ cohort users | User | Users in the cohort | Observable cells only | Whether new users return |
| Revenue recorded in the sample | Sum of order revenue over orders | Order | None (a total) | Same | Scale of purchasing |
| Average order value | Revenue recorded ÷ orders | Order | Orders | Same | Order size |
| Share of revenue from the top 10% of purchasing users (share) | Revenue of the 10% of purchasing users with the most revenue ÷ all revenue recorded | User | All revenue recorded | Same | Revenue concentration |

---

# Analysis Plan

- A session view (`p10_ga4.sessions`, one row per session) so every query counts sessions the same way.
- KPI baseline, then the ordered funnel ranked by sessions lost, as fixed in Phase 0.
- The two sensitivity funnels set in PROJECT_INFO.md, and a breakdown of purchases outside the ordered funnel.
- Segment view rates at the chosen step, described against the rest of the sessions; tests are left to Phase 4.
- Weekly trend, weekly cohort retention and revenue by category and by user.

---

# Data Used

| Dataset | Purpose | Notes |
|----------|---------|-------|
| `p10_ga4.sessions` (view) | One row per session: start, segments, first and last time of each funnel event | Built in this phase by query 2.0; 360,129 rows |
| `p10_ga4.events_clean` (view) | Session model and retention | Phase 1 clean layer |
| `p10_ga4.orders` (view) | KPIs, weekly orders, revenue by user | Each order counted once |
| `p10_ga4.purchase_items_clean` (view) | Revenue by item category | Items of duplicated orders counted once |

---

# SQL Queries

| File | Purpose |
|------|---------|
| `sql/02_business_analysis.sql` | Queries 2.0 to 2.7b, each headed by the question it answers |
| `notebooks/03_business_analysis.ipynb` | Reads each query from the SQL file by its number, runs it, and saves the result to `outputs/q2_*.csv` |

---

# Visualizations Produced

| Visualization | Purpose | Status |
|--------------|---------|--------|
| Sessions reaching each funnel step (flow → funnel) | Where sessions stop | Exploratory, notebook 03 |
| View rate by segment, gap from all other sessions (deviation → diverging bar) | Segment gaps at `view_item` | Exploratory, notebook 03 |
| Session conversion by week (change over time → line) | Weekly trend | Exploratory, notebook 03 |
| Week-N retention of new users (change over time → line) | Retention | Exploratory, notebook 03 |
| Item revenue by category (ranking → sorted bar) | Revenue concentration | Exploratory, notebook 03 |

None is kept yet, so `docs/charts.md` has no rows; kept charts get a finding title and a register row.

---

# Business Findings

| Finding | Supporting Evidence | Business Impact |
|----------|---------------------|-----------------|
| 1.35% of sessions include a purchase; 1.64% of users purchased at least once | 4,848 of 360,129 sessions; 4,419 of 270,154 users (`outputs/q2_1_kpis.csv`) | The baseline every funnel and segment figure is read against |
| The step that loses the most sessions is `view_item`: 283,109 sessions (78.61%) end without viewing an item | Ordered funnel ranked by sessions lost (`outputs/q2_2_funnel.csv`) | Under the Analysis Rules, `view_item` is the step where segment gaps are compared in Phase 4 |
| The cart-optional and user-based funnels rank the same step first | `view_item` first in both (`outputs/q2_3a_funnel_cart_optional.csv`, `outputs/q2_3b_funnel_user_based.csv`) | The choice of step does not depend on the cart rule or on counting sessions instead of users |
| 41.5% of sessions with a purchase do not pass every step in order; 1,852 of them have no cart event after viewing an item | 2,837 of 4,848 reach purchase in order (`outputs/q2_3c_purchases_by_first_missing_step.csv`) | The ordered funnel's 61,853 sessions lost at `add_to_cart` include 1,852 that went on to purchase |
| Returning sessions view an item more often than new sessions: 25.13% against 19.97% | Gap 5.16 points; the only non-placeholder gap above 10% relative (`outputs/q2_4_segments_view_item.csv`) | Candidate for the Phase 4 test; descriptive only here |
| Revenue is concentrated: the top 10% of purchasing users account for 38.66% of revenue recorded; Apparel for 46.83% of item revenue | `outputs/q2_7b_concentration.csv`, `outputs/q2_7a_revenue_by_category.csv` | Context for the size of each segment |

---

# Segment Analysis

| Segment | Observation | Business Interpretation |
|---------|-------------|-------------------------|
| Device | View rates within 0.15 points of the rest (desktop 21.45%, mobile 21.30%, tablet 21.24%) | Device shows no meaningful gap at `view_item` in the sample |
| First-touch medium | Referral 0.96 points above the rest (+4.5% relative), cpc 1.16 below (−5.4%), organic −0.66, (none) −0.27 | All below the 10% relative gap in the Analysis Rules, descriptively |
| New versus returning | New 19.97%, returning 25.13% viewing an item; session conversion 0.68% against 3.10% | The largest gap; tested in Phase 4, with sessions from the same user handled as A-003 requires |
| Placeholder medium | `(data deleted)` 4.31 points above the rest (+20.4%); `<Other>` 1.22 below | Reported descriptively under the Analysis Rules; not a channel a team can act on |
| Country (exploratory) | 51 of 109 countries under 400 sessions; the ten largest within about 1 point of the rest except Germany (−1.91) | Not part of the corrected comparisons (A-001) |

---

# Trend Analysis

| Trend | Evidence | Business Interpretation |
|-------|----------|-------------------------|
| Session conversion rose through November, was highest in the week from 7 December (1.99%) and lowest in the week from 4 January (0.56%) | `outputs/q2_5_weekly.csv` | The highest week falls just after the pre-set Black Friday and Cyber Monday window |
| Week-1 retention of new users is 2.13% across observable cohorts, falling to 0.81% by Week 4 | `outputs/q2_6_retention_pooled.csv` | Few new users return within the window; cohorts from 7 December onwards return less in Week 1 (1.28%–1.96%) than those of 9 and 16 November (3.56%, 3.40%) |

---

# Unexpected Observations

| Observation | Possible Explanation | Follow-up Required |
|-------------|----------------------|--------------------|
| 450 orders (8.4%) have $0 revenue; 240 of them in the final week, 70% of its orders, with a weekly median order value of $0.00 | Not identifiable from this data | Report average and median order value with and without them (done in 2.1); treat late-January revenue as unreliable; added to the cleaning log |
| 1,852 sessions with a purchase have no cart event after viewing an item | Not identifiable from this data | A tracking question for the cart and checkout steps; carried into the recommendations |
| The highest conversion week (from 7 December) is outside the pre-set seasonal window | The window was fixed in Phase 0, before the data was seen | The window stays as set; the weekly trend is reported alongside the seasonal sensitivity check |

---

# Initial Recommendations

- Under the rule fixed in Phase 0, prioritise the `view_item` step: 78.61% of sessions end without viewing an item. Whether any segment gap there meets the Analysis Rules is decided in Phase 4; new versus returning is the only candidate above the 10% relative gap.
- Check how cart events are recorded before using the cart and checkout steps for decisions: 1,852 sessions with a purchase and 4,766 sessions reaching checkout have no cart event before it.
- Check how purchase revenue is recorded in late January before using revenue from that period: 240 of the final week's 343 orders carry $0.

---

# Questions Remaining

- Is the new versus returning gap at `view_item` larger than chance under the Analysis Rules, once several sessions from the same user are accounted for (A-003)?
- Do the medium gaps, all below 10% relative here, stay below the rule when tested with the correction?
- Do the gaps hold without the Black Friday and Cyber Monday weeks (seasonal sensitivity check)?

---

# Limitations

- The sample is obfuscated, so every figure describes the sample, not the store.
- The ordered funnel misses 41.5% of purchasing sessions, mostly at the cart step, so step counts from `add_to_cart` onwards understate progress; the cart-optional funnel is reported alongside.
- 450 orders carry $0 revenue, 240 in the final week, which lowers revenue and order value for that week.
- The share viewing an item compares sessions, and one user can have several sessions; Phase 2 does not adjust for this.
- Retention covers new users with a `first_visit` event in the window, and later weeks rest on fewer cohorts.

---

# Phase Deliverables

- [x] Business questions answered
- [x] KPIs calculated
- [x] SQL analysis completed
- [x] Visualizations produced
- [x] Business findings documented
- [x] Initial recommendations prepared

---

# Methods Explained

### Session model

- **Decision:** a view with one row per session; a session belongs to the day of its first event and takes its segments from its first event.
- **Alternatives considered:** counting sessions separately in each query, which lets definitions drift; taking segments from any event, unnecessary because query 2.0b found no session whose device, medium, country or session number changes.
- **How to read the result:** every Phase 2 figure counts the same 360,129 sessions.

### Step ranking applied as fixed

- **Decision:** steps ranked by sessions lost from all sessions onwards, as fixed in Phase 0, giving `view_item`.
- **Alternatives considered:** ranking only from `view_item` onwards, which would change a rule after the results were seen.
- **How to read the result:** `view_item` is the step where Phase 4 tests segment gaps; it measures product discovery, and the recommendations say so.

### Sensitivity funnels and the purchase gap

- **Decision:** the cart-optional and user-based funnels as set in PROJECT_INFO.md, plus a breakdown of each purchasing session by the first ordered step it misses.
- **Alternatives considered:** reporting the ordered funnel alone, which would leave 2,011 purchasing sessions unexplained.
- **How to read the result:** all three funnels rank `view_item` first, so the primary result does not depend on the cart rule; the gap sits at the cart step.

### Segment gaps described, not tested

- **Decision:** each segment level's view rate against all other sessions, in points and relative, with placeholder levels and levels under 400 sessions flagged.
- **Alternatives considered:** testing the gaps now, which belongs to Phase 4 under the Analysis Rules.
- **How to read the result:** a large gap is a candidate for Phase 4, not a finding.

### Weekly cohort retention

- **Decision:** cohorts by Monday-to-Sunday week of `first_visit`; a cell is shown only if week N ends by 31 January 2021 for every user in the cohort; cells where nobody returned show 0.
- **Alternatives considered:** showing every cell, which makes late cohorts look as if users stopped returning when the window simply ended.
- **How to read the result:** pooled retention for a week uses only cohorts that can be observed for that week.

### Orders with $0 revenue

- **Decision:** kept as recorded; average and median order value are reported with and without them.
- **Alternatives considered:** removing them, a rule change made after the revenue figures were seen.
- **How to read the result:** order value excluding $0 orders is $69.21 on average and $48.00 at the median, against $63.41 and $44.00 including them.

### Revenue by category

- **Decision:** item revenue by category, with the items of a duplicated order counted once (first purchase event per transaction ID and user).
- **Alternatives considered:** counting every item line, which would count duplicated orders twice.
- **How to read the result:** category shares come from item revenue, which totals $340,601 against $340,647 of order revenue.

---

# Exit Checklist

Proceed only when:

- [x] Primary business questions have been answered descriptively.
- [x] Findings are supported by analytical evidence.
- [x] Business metrics have been documented, each with its unit of analysis, denominator and time window.
- [x] Plausibility checks passed: row counts after every filter, joins checked against what drives them, additive totals reconcile, distinct counts not summed across groups, extreme values investigated.
- [x] Each metric's name matches its definition (rate or share, lost or at risk).
- [x] No segment defined using the outcome is described as predicting it.
- [x] Remaining unanswered questions have been identified.
- [x] Any need for advanced analytical methods has been clearly justified.
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] `python3 tools/check_phase.py 2` passes (includes every notebook run from a fresh kernel)

---

# Notes

Charts from Phase 2 onwards follow Chart Selection and are registered in `docs/charts.md`, as set out in Data Analysis Playbook v3.6.8 (Part IV → Chart Selection; `tools/check_charts.py`). The project was created with v3.6.4 and keeps that as its recorded version.