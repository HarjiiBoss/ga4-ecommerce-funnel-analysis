# Data Dictionary

Reference for every column in the project tables. Updated whenever a variable is added or changed.

---

# Dataset Information

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Dataset | Clean layer: `p10_ga4.events_clean`, `p10_ga4.orders`, `p10_ga4.purchase_items_clean` (views over the raw-layer tables) |
| Source | `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, published by Google |
| Owner | Google |
| Version | Warehouse snapshot `data/raw/WAREHOUSE_SNAPSHOT.csv` (92 tables, 4,295,584 rows) |
| Extraction Date | Raw layer built 2026-11-28 |
| Currency / Units | US dollars, as recorded in the obfuscated sample; dates and times in UTC |
| Last Updated | 2026-11-28 |

---

# Dataset Summary

`events_clean` has one row per event (4,295,584 rows, 360,129 sessions, 270,154 users). `orders` has one row per order (5,372 orders), with each order counted once; 450 orders carry $0 revenue. `purchase_items_clean` has one row per purchased item (16,003 rows). `sessions` (built in Phase 2 by `sql/02_business_analysis.sql`, query 2.0) has one row per session (360,129 rows): its start, its date (the day of its first event, UTC), its device, first-touch medium, country and new or returning status taken from its first event, and the first and last time of each funnel event. Phase 2 reads `sessions` for the funnel, segments and trend, `events_clean` for retention, `orders` for revenue and order value, and `purchase_items_clean` for revenue by item category.

---

# Variable Dictionary

| Variable | Data Type | Business Meaning | Valid Values / Units | Missingness | Cleaning Decisions | Notes |
|----------|-----------|------------------|----------------------|-------------|--------------------|------|
| `events_clean.event_date` | DATE | Day the event happened | 2020-11-01 to 2021-01-31, UTC | None | Converted from `YYYYMMDD` text | Matches the UTC date of `event_ts` on every event |
| `events_clean.event_ts` | TIMESTAMP | Moment the event was recorded | UTC, microsecond precision | None | Converted from microseconds since 1970 | Used for step order within a session |
| `events_clean.event_name` | STRING | What the visitor did | 17 event types (Categorical Variables) | None | None | |
| `events_clean.user_pseudo_id` | STRING | Browser or device identifier | 270,154 values | None | None | Not a person: one person on two devices is two IDs |
| `events_clean.ga_session_id` | INTEGER | Session identifier, unique within a user | 349,545 values | None | Taken from the integer field of the `ga_session_id` parameter | Unique only together with `user_pseudo_id` |
| `events_clean.session_key` | STRING | One visit | 360,129 values | None | Added | Engineered Variables |
| `events_clean.ga_session_number` | INTEGER | Count of the user's sessions so far | 1 to 154 | None | Taken from the integer field of the `ga_session_number` parameter | 1 = new, above 1 = returning (Analysis Rules) |
| `events_clean.device_category` | STRING | Type of device | `desktop`, `mobile`, `tablet` | None | None | One category per session; no NULL, empty or `<Other>` values |
| `events_clean.first_touch_medium` | STRING | How the user first arrived at the store | `organic`, `(none)`, `referral`, `cpc`, `<Other>`, `(data deleted)` | None | Placeholders kept and flagged | User's first acquisition, not the session's source |
| `events_clean.country` | STRING | Country of the visit | 109 values | None | None | No NULL, empty or `<Other>` values |
| `events_clean.transaction_id` | STRING | Order identifier on purchase events | 4,451 real IDs | NULL on every non-purchase event and on 906 purchase events | `(not set)` set to NULL | |
| `events_clean.purchase_revenue_in_usd` | FLOAT | Order revenue recorded on the purchase event | US dollars | NULL on every non-purchase event; filled on all 5,692 purchase events | None | |
| `events_clean.is_placeholder_medium` | BOOLEAN | Whether the first-touch medium is a placeholder | TRUE or FALSE | None | Added | Engineered Variables |
| `orders.order_key` | STRING | One order | 5,372 values | None | Added | Engineered Variables |
| `orders.transaction_id` | STRING | Order identifier | 4,451 values | NULL for orders without a real ID | `(not set)` set to NULL | |
| `orders.session_key` | STRING | Session the order was placed in | | None | | |
| `orders.user_pseudo_id` | STRING | Browser or device that placed the order | | None | | |
| `orders.order_ts` | TIMESTAMP | First time the order was recorded | UTC | None | Earliest of the order's purchase events | |
| `orders.order_revenue_usd` | FLOAT | Revenue of the order | US dollars; total $340,647 | None | One value per order | Used for revenue totals and average order value |
| `orders.purchase_events` | INTEGER | Purchase events recorded for the order | 1 or more | None | Added | Above 1: the order was recorded more than once |
| `orders.has_no_real_id` | BOOLEAN | Whether the order has no real transaction ID | TRUE or FALSE | None | Added | Engineered Variables |
| `purchase_items_clean.event_date` | DATE | Day of the purchase | UTC | | Converted from `YYYYMMDD` text | |
| `purchase_items_clean.event_ts` | TIMESTAMP | Moment of the purchase event | UTC | | Converted from microseconds | |
| `purchase_items_clean.user_pseudo_id` | STRING | Browser or device that purchased | | | None | |
| `purchase_items_clean.transaction_id` | STRING | Order identifier | | | `(not set)` set to NULL | |
| `purchase_items_clean.item_id`, `item_name`, `item_category` | STRING | The product bought | 810 item IDs; 22 categories | 448 lines without ID or name; 678 without category | None | |
| `purchase_items_clean.price_in_usd` | FLOAT | Unit price | US dollars, 1 to 120 | 448 lines | None | |
| `purchase_items_clean.quantity` | INTEGER | Units bought | 1 to 160 | 448 lines | None | |
| `purchase_items_clean.item_revenue_in_usd` | FLOAT | Revenue of the item line | US dollars | None for items of single-event orders | None | Used only to split revenue across items and categories; differs from order revenue by about $1 on 18.6% of orders |

---

# Engineered Variables

| Variable | Data Type | Business Objective | Creation Logic | Interpretation | Assumptions | Limitations |
|----------|-----------|--------------------|----------------|----------------|-------------|-------------|
| `session_key` | STRING | The funnel's unit: one visit | `user_pseudo_id` + `-` + `ga_session_id` | Each value is one session | `ga_session_id` identifies one visit (A-006) | Sessions of one person on two devices are not linked |
| `is_placeholder_medium` | BOOLEAN | Keep placeholder medium levels out of the corrected comparisons | `first_touch_medium` is `<Other>` or `(data deleted)` | TRUE: the medium is unknown | | |
| `order_key` | STRING | Count each order once | Real ID + session key; or, without a real ID, session key + purchase timestamp | Each value is one order | Purchase events sharing a real ID and session are one order | Repeats among purchases without a real ID cannot be detected |
| `purchase_events` | INTEGER | Show orders recorded more than once | Number of purchase events behind the order | Above 1: a duplicated order | | |
| `has_no_real_id` | BOOLEAN | Mark orders without a real transaction ID | `transaction_id` is NULL | TRUE for orders from the 906 purchase events without an ID | | |
| `sessions.visitor_type` | STRING | New versus returning segment | `new` if the session's `ga_session_number` is 1, otherwise `returning` | Whether the visit is the user's first | `ga_session_number` counts the user's sessions correctly | Counts sessions per browser or device, not per person |

---

# Categorical Variables

| Variable | Categories | Notes |
|----------|------------|------|
| `event_name` | `page_view`, `user_engagement`, `scroll`, `view_item`, `session_start`, `first_visit`, `view_promotion`, `add_to_cart`, `begin_checkout`, `select_item`, `view_search_results`, `add_shipping_info`, `add_payment_info`, `select_promotion`, `purchase`, `click`, `view_item_list` | Counts in `outputs/profile_event_names.csv` |
| `first_touch_medium` | `organic`, `(none)`, `referral`, `cpc`, `<Other>`, `(data deleted)` | The last two are placeholders, reported descriptively |
| `device_category` | `desktop`, `mobile`, `tablet` | Sessions in `outputs/eda_device_sessions.csv` |
| `country` | 109 values | Segment sizes checked in Phase 2 (A-001) |

---

# Date & Time Variables

| Variable | Format | Time Zone | Description |
|----------|--------|-----------|-------------|
| `event_date` | DATE | UTC | Day of the event; 2020-11-01 to 2021-01-31 |
| `event_ts` | TIMESTAMP, microseconds | UTC | Moment the event was recorded |
| `order_ts` | TIMESTAMP, microseconds | UTC | First time an order was recorded |

---

# Target Variable

None. The project builds no predictive model; the funnel events are the steps measured.

---

# Primary Business Metrics

Defined in [PROJECT_INFO.md](../PROJECT_INFO.md) → Planned Success Metrics.

---

# Data Quality Notes

Recorded in [cleaning_log.md](cleaning_log.md). The raw data has no duplicate events; the main issues are duplicated purchase events, purchases without a real transaction ID, funnel steps logged out of order, and placeholder values in the medium fields.

---

# Variable Relationships

- `purchase_revenue_in_usd` is filled on `purchase` events only.
- `ga_session_id` identifies a session only together with `user_pseudo_id`.
- Order revenue and the sum of its item revenue differ by about $1 on 18.6% of single-event orders.

---

# External Reference Tables

None. No lookup or reference table is joined to the data.

---

# Change Log

| Date | Change | Reason |
|------|--------|--------|
| 2026-11-28 | Dictionary written for the clean layer | Phase 1 cleaning complete |