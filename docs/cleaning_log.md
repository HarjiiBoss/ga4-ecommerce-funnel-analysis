# Cleaning Log

---

# Dataset Information

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Dataset | Raw layer `p10_ga4.events_raw` and `p10_ga4.purchase_items_raw`; clean layer `p10_ga4.events_clean`, `p10_ga4.orders` and `p10_ga4.purchase_items_clean` (views, defined in `sql/01_data_preparation.sql`) |
| Source | `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, published by Google |
| Last Updated | 2026-11-28 |

---

# Cleaning Principles

Before recording a cleaning action, answer four questions:

1. What problem was observed?
2. How common was the problem?
3. What action was taken?
4. Why was that action appropriate?

Cleaning decisions should preserve analytical evidence whenever possible.

---

# Cleaning Log

| Date | Variable(s) | Issue Observed | Extent / Frequency | Action Taken | Justification | Potential Impact |
|------|-------------|----------------|--------------------|--------------|---------------|------------------|
| 2026-11-28 | `user_id` | Empty | Every event (4,295,584) | Left out of `events_clean` | Holds no values | None |
| 2026-11-28 | `ga_session_id_str`, `ga_session_number_str`, `medium_int` | Empty; the values are in the other typed field | Every event | Left out; `ga_session_id_int` and `ga_session_number_int` renamed `ga_session_id` and `ga_session_number` | Profiling showed which typed field each parameter uses | None |
| 2026-11-28 | `medium_str` | Session-level medium present on 68.54% of sessions | 31.46% of sessions have none | Left out; the first-touch medium is used for segments | Below the 95% completeness rule set before profiling | Medium segments describe how a user first arrived, not each session |
| 2026-11-28 | `event_date`, `event_timestamp` | Stored as text (`YYYYMMDD`) and as microseconds since 1970 | Every event; no failed conversions | Converted to DATE and TIMESTAMP (UTC) | Date logic needs real types; `event_date` matches the UTC timestamp date on every event | None |
| 2026-11-28 | `session_key` | GA4 has no session table | 360,129 sessions | Added as `user_pseudo_id` + `ga_session_id` | The session is the funnel's unit | None |
| 2026-11-28 | `transaction_id` | `(not set)` placeholder | 740,640 non-purchase events and 883 purchase events | Set to NULL | A placeholder is not an ID | Transaction counts include real IDs only |
| 2026-11-28 | `first_touch_medium` | Placeholder values `<Other>` and `(data deleted)` | 13.91% and 7.31% of events | Values kept; flag `is_placeholder_medium` added | Analysis Rules: placeholder levels are reported descriptively | Those sessions sit outside the corrected medium comparisons |
| 2026-11-28 | Purchase events → `orders` | The same order recorded more than once: same real ID, user, session and revenue, a median 0.036 seconds apart | 320 extra purchase events; $21,518 repeated revenue | Each order counted once in the `orders` view | One order should be counted once | Revenue recorded in the sample is $340,647, not $362,165 |
| 2026-11-28 | Purchase events without a real ID | NULL or `(not set)` `transaction_id` | 906 events, 8.79% of purchase revenue | Each kept as its own order, flagged `has_no_real_id` | Dropping them would lose revenue | Repeats among them cannot be detected |
| 2026-11-28 | Funnel event order | Steps logged up to a second out of order | 4,013 sessions (`add_shipping_info` before `begin_checkout`) | No change to the data; the funnel applies a 1-second tolerance | Recording-order artefact, gaps a median 0.001 seconds | Step counts are not reduced by recording order |

---

# Missing Value Treatment

| Variable | Missing (%) | Method Used | Justification |
|----------|-------------|-------------|---------------|
| `user_id` | 100 | Variable left out | Holds no values |
| `medium_str` | 66.5 of events | Variable left out; first-touch medium used | Below the 95% session completeness rule |
| `transaction_id` on purchase events | 15.9 (906 of 5,692) | Kept as separate orders, flagged | Carry 8.79% of purchase revenue |

---

# Duplicate Records

| Dataset / Table | Duplicate Count | Action Taken | Justification |
|-----------------|-----------------|--------------|---------------|
| `events_raw` | 0 identical rows; 0 repeated user, session, timestamp and event name | None | No duplicates |
| Purchase events | 320 extra events of orders recorded more than once | Counted once in `orders` | Same ID, user, session and revenue within milliseconds |

---

# Data Type Corrections

| Variable | Original Type | New Type | Reason |
|----------|---------------|----------|--------|
| `event_date` | STRING (`YYYYMMDD`) | DATE | Date filtering and weekly cohorts |
| `event_timestamp` | INTEGER (microseconds since 1970, UTC) | TIMESTAMP (`event_ts`) | Ordering and time gaps within sessions |

---

# Category Standardization

| Variable | Original Value(s) | Standardized Value | Reason |
|----------|-------------------|--------------------|--------|
| `transaction_id` | `(not set)` | NULL | Placeholder, not an ID |
| `first_touch_medium` | `<Other>`, `(data deleted)` | Unchanged; flagged | Kept visible and reported descriptively |

---

# Outlier Treatment

| Variable | Detection Method | Action Taken | Justification | Notes |
|----------|------------------|--------------|---------------|------|
| Events per session | Percentiles; 99th percentile 125, maximum 1,007 | None; kept unchanged | The funnel counts each session once, so session length carries no weight | 3,580 sessions above 125 events |
| Order revenue | Q3 + 3 × IQR ($254) | None; kept unchanged | Supporting metric; the median order value is reported next to the mean | 129 orders above $254; maximum $1,530 |

---

# Feature Corrections

| Variable | Issue | Action Taken | Justification |
|----------|-------|--------------|---------------|
| `purchase_revenue_in_usd` and `item_revenue_in_usd` | Differ by about $1 on 769 of 4,125 single-event orders | None; order revenue used for totals, item revenue for item and category shares | The data gives no basis for correcting either field |

---

# Records Removed

No event rows were removed: `events_clean` has the same 4,295,584 rows as the raw layer. The `orders` view counts each order once, which combines 320 duplicate purchase events into their orders.

---

# Variables Removed

| Variable | Reason for Removal | Impact on Analysis |
|----------|--------------------|--------------------|
| `user_id` | Empty on every event | None |
| `ga_session_id_str`, `ga_session_number_str`, `medium_int` | Empty; the other typed field holds the values | None |
| `medium_str` | Session-level medium below the 95% completeness rule | Segments use the first-touch medium |

---

# Data Quality Findings

- 4,766 sessions reach `begin_checkout` with no `add_to_cart` event before it in any session; the data does not show whether the cart was skipped or the event not recorded. Covered by the cart-optional sensitivity funnel.
- In 541 sessions `begin_checkout` is logged a minute or more (median 62 seconds) before the first `add_to_cart`.
- 5,272 sessions (1.46%) have no `session_start` event.
- Order revenue and item revenue differ by about $1 on 18.6% of single-event orders.
- 450 orders (8.4%) have $0 revenue recorded, 240 of them in the week from 25 January 2021 (70% of that week's orders). Phase 1 checked that every purchase event has a revenue value but not whether the value is zero; found in Phase 2 (`outputs/q2_5b_order_size_by_week.csv`). Kept as recorded; order value is reported with and without them.

---

# Validation

- [x] Row counts reconciled (`outputs/reconciliation_raw_clean.csv`)
- [x] Record counts verified: users, sessions, event types, transaction IDs and orders
- [x] Data types validated: no failed date conversions
- [x] Business rules rechecked: revenue sits on purchase events only; every order difference is explained by duplicates
- [x] Summary statistics compared before and after cleaning: revenue totals and date range
- [x] Cleaning decisions reflected in the Data Dictionary

---

# Related Documentation

- Data Dictionary
- Assumption Register
- Phase 1 Documentation
- Project Glossary

---

# Notes

The clean layer is views, so changing a rule means editing `sql/01_data_preparation.sql` and re-running `notebooks/02_cleaning_eda.ipynb`; no table is rebuilt.