# Phase 1 — Data Loading, Cleaning & Exploration

<!-- This document records all activities completed during **Phase 1 — Data Loading, Cleaning & Exploration**. The objective of this phase is to understand the available evidence, evaluate data quality, prepare the dataset for analysis, and generate initial hypotheses. -->

---

# Phase Objective

Understand the dataset before attempting to answer business questions.

The purpose of exploratory work is **not** to produce business conclusions.

It is to understand the evidence available for later analysis.

---

# Phase Status

| Field | Value |
|--------|-------|
| Status | Complete |
| Started | 2026-11-28 |
| Completed | 2026-11-28 |
| Owner | Taofeek Salami |
| Last Updated | 2026-11-28 |

---

# Data Acquisition

| Dataset | Source | Owner | Extraction Date | Refresh Frequency | Notes |
|----------|--------|-------|-----------------|-------------------|------|
| GA4 obfuscated sample e-commerce | `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, queried in place in BigQuery | Google | First query 2026-11-27; snapshot 2026-11-28 | Historical sample; checked for changes by the Warehouse Snapshot Check | 92 daily tables, `events_20201101` to `events_20210131` |

## Provenance

| Source tables | Licence | Publisher | Snapshot file | Accessed | Tables and rows |
|---------------|---------|-----------|---------------|----------|-----------------|
| `events_20201101` to `events_20210131` | No dataset-specific licence stated in Google's documentation; the documentation page is under Creative Commons Attribution 4.0 | Google | `data/raw/WAREHOUSE_SNAPSHOT.csv` | 2026-11-27 | 92 tables, 4,295,584 rows, 3.34 GiB stored |

The loading notebook stops if a source table is added, removed or changes row count compared with the snapshot (Playbook Phase 1 → Data Provenance).

---

# Dataset Overview

The source is Google's obfuscated GA4 export for the Google Merchandise Store: one BigQuery table per day and one row per event, with event parameters, items, device, geography and traffic source held in nested fields. It records what visitors did on the store's website, which is the evidence for the funnel, segment and retention questions in PROJECT_INFO.md.

The fields this project uses are copied unchanged into two raw-layer tables in the `p10_ga4` dataset: `events_raw` (4,295,584 rows, 0.410 GiB) and `purchase_items_raw` (16,003 rows, 0.002 GiB), both expiring on 27 January 2027. Profiling and cleaning run on these tables, not on the public source.

---

# Initial Data Profiling

| Item | Value |
|------|-------|
| Row Count | 4,295,584 events in `events_raw`, equal to the source |
| Column Count | 16 in `events_raw`, taken from 108 field paths in the source schema |
| Observation Unit | One event. Sessions are built from `user_pseudo_id` and `ga_session_id`; users are `user_pseudo_id` |
| Time Coverage | 92 distinct `event_date` values; the first and last dates are checked with the timestamp checks |
| Target Variable | None: observational event data; the funnel events are the steps measured |
| Primary Identifier | No single key: events have no ID. Sessions: `user_pseudo_id` + `ga_session_id`. Transactions: `transaction_id` on `purchase` events |

---

# Variable Summary

| Variable Group | Description |
|---------------|-------------|
| Event | `event_date`, `event_timestamp`, `event_name` (17 event types) |
| Identity and session | `user_pseudo_id`; `user_id` (empty on every event); `ga_session_id` and `ga_session_number` (integer field on every event; session number 1 to 154) |
| Traffic | `medium_str` (session-level parameter, on 33.5% of events); `first_touch_medium` (6 values, including the placeholders `<Other>` and `(data deleted)`) |
| Device and geography | `device_category` (3 values); `country` (109 values) |
| Purchase | `transaction_id` and `purchase_revenue_in_usd` on events; `purchase_items_raw` holds item ID, name, category, price, quantity and item revenue for purchase events |

---

# Data Quality Assessment

## Missing Values

Summary: `user_id` is empty on every event. The session-level `medium` is NULL on 66.5% of events, and 68.54% of sessions carry one, below the 95% rule, so the first-touch medium is used for segments. `purchase_revenue_in_usd` is filled on exactly the 5,692 `purchase` events and on no other event. Placeholder values beyond Google's documentation were found: `(data deleted)` in both medium fields, and `(not set)` as the only `transaction_id` value on 740,640 non-purchase events, treated as missing in the clean layer. `<Other>` is 13.91% of `first_touch_medium` events. `country` and `device_category` have no NULL, empty or `<Other>` values. Evidence: `outputs/profile_field_fill.csv`, `outputs/profile_values_*.csv`, `outputs/profile_transaction_id_by_event.csv`, `outputs/profile_session_medium.csv`, `outputs/quality_transactions.csv`.

---

## Duplicate Records

Summary: no event is duplicated, either as an identical row or as a repeated user, session, timestamp and event name (`outputs/quality_duplicates.csv`). 326 real transaction IDs appear on more than one `purchase` event (661 events, at most 4 per ID). For 311 of them the events share one user, one session and one revenue value and are a median 0.036 seconds apart, so each is one order recorded more than once and is counted once. The other 15 span different users or sessions and are kept as separate orders (`outputs/quality_repeated_transaction_ids.csv`).

---

## Invalid Values

Summary: 906 `purchase` events have no real `transaction_id` (23 NULL, 883 `(not set)`). They carry $31,817 of the $362,165 purchase revenue recorded in the sample (8.79%), so each is kept as its own order rather than dropped (`outputs/quality_purchases_without_id.csv`).

---

## Outliers

Summary: events per session have a median of 5, a 90th percentile of 22, a 99th percentile of 125 and a maximum of 1,007; 3,580 sessions have more than 125 events. They are kept unchanged: the funnel counts each session once, so a long session carries no more weight than a short one. Order revenue over 5,372 orders has a median of $44, a mean of $63.41, a 99th percentile of $362 and a maximum of $1,530; 129 orders (2.4%) are above Q3 + 3 × IQR ($254). They are kept unchanged: revenue and average order value are supporting metrics, and the median order value is reported next to the mean. Evidence: `outputs/eda_events_per_session.csv`, `outputs/eda_order_revenue.csv`.

---

## Inconsistent Categories

Summary: the medium fields mix channel values with placeholders (`<Other>`, `(data deleted)`); placeholder levels are reported descriptively and kept out of the corrected comparisons (PROJECT_INFO.md → Analysis Rules).

---

## Timestamp Integrity

Summary: `event_date` runs from 2020-11-01 to 2021-01-31 and matches the UTC date of `event_timestamp` on every event, so dates are in UTC (`outputs/quality_dates.csv`). 5,272 sessions (1.46%) have no `session_start` event and 105 have more than one (`outputs/quality_session_start.csv`), which supports starting the funnel from all sessions. Funnel event order (`outputs/quality_funnel_order.csv`, `outputs/quality_out_of_order_gaps.csv`): in 4,023 sessions every `add_shipping_info` event is logged before the first `begin_checkout`, 4,013 of them within 1 second (median 0.001 seconds), so the events were recorded out of order within the same moment; a 1-second tolerance is applied. In 541 sessions every `begin_checkout` comes before the first `add_to_cart`, with gaps of a minute or more (median 62 seconds); these are not timing artefacts and are left as recorded. 5,145 sessions have `begin_checkout` with no `add_to_cart` in the session; for 4,766 of them the user has no `add_to_cart` event before it in any session (`outputs/quality_checkout_without_cart.csv`).

---

## Potential Data Leakage

Summary: not applicable; the project builds no predictive model, so no variable is used to predict an outcome it was derived from.

---

## Other Data Quality Issues

Summary: for 4,125 orders with a single `purchase` event, every order has items in `purchase_items_raw`. Order revenue matches the sum of item revenue within one cent for 3,356 and differs for 769 (18.6%), with the order higher in 413 and lower in 356; the median and the 90th-percentile difference are both $1.00, a median of 1.5% of the order (`outputs/quality_revenue_vs_items.csv`, `outputs/quality_revenue_differences.csv`). Order revenue is used for totals and item revenue only to split revenue across items and categories.

---

# Cleaning Decisions

| Activity | Reason | Related Documentation |
|----------|--------|-----------------------|
| Clean layer built as three views: `events_clean`, `orders`, `purchase_items_clean` | Views use no storage and a rule can change without a rebuild | `sql/01_data_preparation.sql` |
| Five empty or unused columns left out | Empty fields, and a session medium below the 95% rule | Cleaning Log → Variables Removed |
| Dates and timestamps converted to DATE and TIMESTAMP (UTC) | Date logic needs real types | Cleaning Log → Data Type Corrections |
| `(not set)` in `transaction_id` set to NULL | Placeholder, not an ID | Cleaning Log |
| Orders counted once; purchases without a real ID kept as separate orders | 320 duplicate purchase events; 8.79% of revenue on purchases without an ID | Cleaning Log → Duplicate Records |
| Placeholder medium levels flagged, not changed | Reported descriptively under the Analysis Rules | Cleaning Log → Category Standardization |

---

# Raw-to-Clean Reconciliation

| Check | Raw | Clean | Difference | Explained by |
|-------|-----|-------|------------|--------------|
| Row count | 4,295,584 | 4,295,584 | 0 | |
| Distinct keys | 270,154 users; 360,129 sessions; 4,451 real transaction IDs | Same | 0 | |
| Category counts | 17 event types | Same count for each type | 0 | |
| Numeric column totals | Purchase revenue $362,165 over 5,692 purchase events | $340,647 over 5,372 orders | $21,518; 320 events | Orders recorded more than once, counted once (Cleaning Log) |
| Values that failed type conversion | 0 dates | 0 | 0 | |
| Date range (earliest – latest) | 2020-11-01 – 2021-01-31 | Same | 0 | |

Date format or locale set at import: `event_date` is text in `YYYYMMDD` form, converted with `PARSE_DATE('%Y%m%d', …)`; timestamps are microseconds since 1970 in UTC.

Dates checked against an ordered key (invoice or ID numbers): not applicable, since the events have no ordered ID; `event_date` was checked against the UTC date of each event's timestamp instead and matches on every event.

Evidence: `outputs/reconciliation_raw_clean.csv`; the notebook stops if any difference is unexplained.

Date format or locale set at import: <!-- for example, "English (United States), m/d/yyyy" -->

Dates checked against an ordered key (invoice or ID numbers): <!-- yes / not applicable, with the result -->

---

# Supporting Documentation Updated

Confirm supporting documentation has been maintained throughout this phase.

- [x] Data Dictionary
- [x] Cleaning Log
- [x] Assumption Register
- [x] Project Glossary

---

# Exploratory Data Analysis (EDA)

## Univariate Analysis

- Sessions by device category: desktop 208,942 (58.02%), mobile 143,185 (39.76%), tablet 8,002 (2.22%); every session has one device category (`outputs/eda_device_sessions.csv`).
- Events per session are right-skewed: median 5, 75th percentile 9, 90th percentile 22, maximum 1,007 (`outputs/eda_events_per_session.csv`).
- Order revenue is right-skewed: median $44, 75th percentile $80, mean $63.41, maximum $1,530 (`outputs/eda_order_revenue.csv`).
- Purchased items cover 810 item IDs in 22 categories, with prices from $1 to $120 and 1 to 160 units per item line; 448 item lines have no ID, name, price or quantity, and 678 have no category (`outputs/eda_item_fields.csv`).

---

## Bivariate Analysis

- Sessions per day follow a weekly cycle: about 4,600 on an average Tuesday or Wednesday and about 3,000 on an average Saturday or Sunday. The busiest day is 8 December 2020 (7,588 sessions) (`outputs/eda_daily.csv`).
- Orders per day rise through November, are highest from 8 to 16 December (160 on 11 December), and run between 13 and 67 a day from 20 December to 15 January. Within the Black Friday and Cyber Monday weeks the highest is 139 (30 November).

---

## Multivariate Analysis (if applicable)

Not carried out in Phase 1: segment comparisons at the funnel steps are Phase 2 and Phase 4 work under the Analysis Rules.

---

# Initial Observations

- The highest order days (8 to 16 December) fall after the Black Friday and Cyber Monday weeks set for the seasonal sensitivity check, not inside them.
- Orders per day vary more across the window than sessions per day: from mid-December to mid-January, sessions stay around 2,300 to 6,000 a day while orders drop to between 13 and 67.
- Tablet sessions are 2.22% of all sessions.
- Daily session counts add up to 360,974, more than the 360,129 sessions, because a session that runs past midnight is counted on both days.

---

# Initial Hypotheses

These guide Phase 2 and are not findings.

- Session conversion rate differs between weeks, highest in mid-December and lowest from late December to mid-January (tested with the weekly trend in Phase 2).
- Tablet sessions fall below the 400-session minimum at the later funnel steps, so tablet is reported descriptively there (checked in Phase 2).
- The cart-optional funnel ranks a different step first from the primary funnel, because of the 4,766 checkout sessions without a cart event (tested in Phase 2).

---

# Data Risks

- The sample is obfuscated: figures describe the sample, not the store.
- 4,766 sessions reach checkout with no cart event recorded before it; the data does not show why.
- Placeholder medium values cover 21.2% of events (`<Other>` 13.91%, `(data deleted)` 7.31%), so medium comparisons cover the remaining sessions only.
- 906 purchases have no real transaction ID (8.79% of purchase revenue), and repeats among them cannot be detected.
- The seasonal sensitivity window does not contain the highest order days; the weekly trend in Phase 2 shows that period openly.
- Daily views count sessions that cross midnight on two days; Phase 2 assigns each session to the day of its first event.
- 448 purchased item lines have no ID, name, price or quantity, which limits revenue by item and category.

---

# Related Documentation

- Project Information
- Data Dictionary
- Cleaning Log
- Assumption Register
- Project Glossary

---

# Phase Deliverables

- [x] Clean dataset
- [x] Data Dictionary updated
- [x] Cleaning Log updated
- [x] Assumption Register updated
- [x] EDA completed
- [x] Initial observations documented
- [x] Initial hypotheses documented

---

# Methods Explained

### Raw-layer build within the cost cap

- **Decision:** each raw-layer table is written by one `CREATE OR REPLACE TABLE` job. The events build runs with a 2 GB cap (`BUILD_MAX_BYTES_BILLED`) because its dry run was 1.77 GB; the items build keeps the 1 GB default cap, as does every other query. Each build is dry-run first and stops if the scan would exceed its cap.
- **Alternatives considered:** three monthly tables under the 1 GB cap, which the sandbox's lack of `INSERT` would turn into three tables read with a wildcard, for no saving in storage; a local Parquet extract, which protects warehouse storage, not the constraint at 0.41 GiB, and puts 4.3 million rows on an 8 GB laptop.
- **How to read the result:** the builds scanned 1.77 GB and 0.48 GB of the sandbox's 1 TiB monthly query allowance and stored 0.41 GiB of its 10 GiB lifetime storage allowance. The Phase 0 estimate (1.77 GB) covered the event fields only and left out the items needed for revenue by item and category.

### Raw layer copied unchanged and built once

- **Decision:** `events_raw` and `purchase_items_raw` copy the fields the project uses without casting, recoding or filtering; each session parameter keeps both its integer and its string field. A table is built only if it does not exist or `REBUILD` is set, so re-running the notebook does not rebuild it.
- **Alternatives considered:** building a clean table before profiling would fix cleaning choices before the data is understood, and every later change would need a rebuild that uses lifetime storage; querying the public tables at every step would re-read 1.77 GB each time.
- **How to read the result:** `events_raw` has one row per source event (4,295,584), checked by the notebook. The clean layer is built on top of these tables after profiling. If a later phase runs after 27 January 2027, the tables are rebuilt with `REBUILD` and the storage used is recorded.

### Traffic-medium field for segments

- **Decision:** the first-touch medium (`traffic_source.medium`) is used, labelled "first-touch medium", because 68.54% of sessions carry a session-level medium, below the 95% threshold set beforehand.
- **Alternatives considered:** the session-level `medium` parameter, which would leave about three sessions in ten with an unknown medium; 46,743 sessions also carry two or more different session-level values, which would need a tie-break rule.
- **How to read the result:** a medium segment describes how a user first arrived at the store, not what brought them to that particular session.

### Placeholder values

- **Decision:** `(not set)` in `transaction_id` is treated as missing in the clean layer, and placeholder segment levels (`<Other>`, `(data deleted)`, `(not set)`) are reported descriptively, outside the corrected comparisons. The raw layer keeps every value as it is.
- **Alternatives considered:** keeping `(not set)` as a value would count 740,640 non-purchase events as one transaction; comparing placeholder levels would add comparisons that no team can act on.
- **How to read the result:** transaction counts include real IDs only; medium comparisons cover `organic`, `(none)`, `referral` and `cpc`, and the placeholder groups are shown with their sizes.

### Ordering tolerance for the funnel

- **Decision:** a funnel step counts if its event is no earlier than 1 second before the first event of the previous step in the same session.
- **Alternatives considered:** strict order, which would drop 4,013 sessions at `add_shipping_info` because of events recorded out of order within the same second; a 5-second tolerance, which adds 6 sessions for a looser test.
- **How to read the result:** step counts are not reduced by recording order. Steps out of order by more than a second (541 sessions with checkout a minute or more before the cart) are left as recorded.

### Cart-optional sensitivity funnel

- **Decision:** the funnel is also computed with `add_to_cart` optional, and the step ranking from both funnels is reported.
- **Alternatives considered:** making the cart optional in the primary funnel, which would change a metric fixed in Phase 0 after funnel-shaped counts were seen.
- **How to read the result:** if both funnels rank the same step first, the result does not depend on the 4,766 checkout sessions without a cart event; if they differ, the cart and checkout steps are reported as a tracking question.

### Orders and revenue

- **Decision:** an order is one real `transaction_id` within one user and session, or one `purchase` event without a real ID; revenue is summed over orders.
- **Alternatives considered:** summing over distinct `transaction_id` values, as first defined, would drop the 8.79% of revenue on purchases without a real ID; summing over purchase events would count 311 duplicated orders more than once.
- **How to read the result:** revenue and average order value count each order once. Repeats among purchases without a real ID cannot be detected.

### Order revenue and item revenue

- **Decision:** order revenue (`purchase_revenue_in_usd`) is used for totals; item revenue is used only to split revenue across items and categories.
- **Alternatives considered:** correcting one field to match the other, for which the data gives no basis.
- **How to read the result:** item and category shares can differ from order totals by about $1 on 18.6% of orders.

### Outliers kept unchanged

- **Decision:** long sessions and high-revenue orders are kept with no flag. Extreme orders were counted with the Q3 + 3 × IQR rule (above $254: 129 orders).
- **Alternatives considered:** removing or capping them, which would hide real recorded sessions and orders; a flag for a revenue sensitivity check, not needed because no decision rests on revenue.
- **How to read the result:** the funnel counts sessions, not events, so session length does not affect it; average order value is read together with the median order value.

---

# Exit Checklist

Proceed to **Phase 2 — Business Analysis** only when:

## Data Understanding

- [x] Dataset fully profiled
- [x] Variables understood
- [x] Major business entities identified

---

## Data Quality

- [x] Missing values assessed
- [x] Duplicate records assessed
- [x] Invalid values investigated
- [x] Outliers reviewed
- [x] Timestamp integrity verified
- [x] Date format or locale set explicitly at import, and the date range matches the documented period

---

## Cleaning

- [x] Cleaning decisions documented
- [x] Raw data preserved
- [x] Processed dataset created
- [x] Raw-to-clean reconciliation recorded, with every difference explained
- [x] Warehouse snapshot recorded and checked by the loading notebook

---

## Documentation

- [x] Data Dictionary updated
- [x] Cleaning Log complete
- [x] Assumption Register updated
- [x] Phase documentation complete
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] `python3 tools/check_phase.py 1` passes (includes every notebook run from a fresh kernel)

---

# Phase Outcome

Phase 1 recorded the source with a warehouse snapshot, built an unchanged raw layer in `p10_ga4` (0.41 GiB) and a clean layer of three views, and reconciled the two with every difference explained. Profiling and quality checks settled the session key, the traffic-medium field (first-touch, under the 95% rule), the order definition and a 1-second ordering tolerance, and added a cart-optional sensitivity funnel for the 4,766 checkout sessions without a cart event. The clean layer is ready for Phase 2, with the risks listed under Data Risks.

---
