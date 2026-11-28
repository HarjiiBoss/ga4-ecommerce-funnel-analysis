/*
===============================================================================
Project      : GA4 E-Commerce Funnel & Retention Analysis
Repository   : ga4-ecommerce-funnel-analysis
Author       : Taofeek Salami
Date Created : 2026-10-30
Last Updated : 2026-11-28

Phase        : Phase 1 - Data Loading, Cleaning & Exploration
Purpose      : Build the clean layer as views over the raw-layer tables.
Status       : Final for Phase 1

Business Question
-----------------
At which step of the session-based checkout funnel does the sample lose the
most sessions, and do device category, traffic medium or new versus returning
status show gaps at that step that meet the Analysis Rules?
(PROJECT_INFO.md → Primary Business Question)

Notes
-----
- Run by notebooks/02_cleaning_eda.ipynb, which adds the GCP project ID to
  every table name, so no project ID is written here.
- Reads p10_ga4.events_raw and p10_ga4.purchase_items_raw, built unchanged
  from the public source by notebooks/01_data_loading.ipynb.
- Views store no data, so they use none of the sandbox's lifetime storage
  allowance, and re-running this script only replaces their definitions.
- Every rule below is recorded in docs/cleaning_log.md and
  docs/phase_01_data_preparation.md.

===============================================================================
*/

-- =============================================================================
-- Environment / Database
-- =============================================================================

-- Tables are named dataset.table (p10_ga4.events_raw); the notebook adds the
-- project from GCP_PROJECT_ID in .env. Location: US, the same as the source.

-- =============================================================================
-- Section 1 — Data Preparation
-- =============================================================================

-- Purpose:
-- Three views: one row per event, one row per order, one row per purchased item.

-- 1.1 events_clean: one row per event, with types applied and the session key.
--     Dropped from events_raw, all recorded in the cleaning log:
--     user_id (empty on every event), ga_session_id_str and
--     ga_session_number_str (empty; the integer fields are used), medium_int
--     (empty), medium_str (the session-level medium is not used: 68.54% of
--     sessions carry it, below the 95% rule).
CREATE OR REPLACE VIEW p10_ga4.events_clean AS
SELECT
    PARSE_DATE('%Y%m%d', event_date) AS event_date,           -- text YYYYMMDD to DATE; dates are UTC
    TIMESTAMP_MICROS(event_timestamp) AS event_ts,             -- microseconds since 1970 to TIMESTAMP (UTC)
    event_name,
    user_pseudo_id,
    ga_session_id_int AS ga_session_id,
    CONCAT(user_pseudo_id, '-', CAST(ga_session_id_int AS STRING)) AS session_key,
    ga_session_number_int AS ga_session_number,
    device_category,
    first_touch_medium,
    country,
    NULLIF(transaction_id, '(not set)') AS transaction_id,     -- '(not set)' is a placeholder, not an ID
    purchase_revenue_in_usd,
    first_touch_medium IN ('<Other>', '(data deleted)') AS is_placeholder_medium   -- reported descriptively only
FROM p10_ga4.events_raw;

-- 1.2 orders: one row per order. An order is one real transaction_id within one
--     session (a session key includes the user), or one purchase event without
--     a real ID. Purchase events sharing a real ID and session are one order
--     recorded more than once: the order keeps one revenue value and counts its
--     events. (Phase 1 quality checks: every such group has one revenue value.)
CREATE OR REPLACE VIEW p10_ga4.orders AS
WITH purchases AS (
    SELECT
        session_key,
        user_pseudo_id,
        event_ts,
        transaction_id,
        purchase_revenue_in_usd,
        -- A purchase without a real ID becomes its own order, keyed by its session and timestamp.
        IF(transaction_id IS NOT NULL,
           CONCAT(transaction_id, '|', session_key),
           CONCAT('no-id|', session_key, '|', CAST(UNIX_MICROS(event_ts) AS STRING))) AS order_key
    FROM p10_ga4.events_clean
    WHERE event_name = 'purchase'
)
SELECT
    order_key,
    ANY_VALUE(transaction_id) AS transaction_id,
    ANY_VALUE(session_key) AS session_key,
    ANY_VALUE(user_pseudo_id) AS user_pseudo_id,
    MIN(event_ts) AS order_ts,
    MAX(purchase_revenue_in_usd) AS order_revenue_usd,
    COUNT(*) AS purchase_events,                         -- above 1: the order was recorded more than once
    LOGICAL_OR(transaction_id IS NULL) AS has_no_real_id
FROM purchases
GROUP BY order_key;

-- 1.3 purchase_items_clean: one row per purchased item, with types applied.
--     Item revenue is used only to split revenue across items and categories.
CREATE OR REPLACE VIEW p10_ga4.purchase_items_clean AS
SELECT
    PARSE_DATE('%Y%m%d', event_date) AS event_date,
    TIMESTAMP_MICROS(event_timestamp) AS event_ts,
    user_pseudo_id,
    NULLIF(transaction_id, '(not set)') AS transaction_id,
    item_id,
    item_name,
    item_category,
    price_in_usd,
    quantity,
    item_revenue_in_usd
FROM p10_ga4.purchase_items_raw;

-- =============================================================================
-- Section 2 — Analysis
-- =============================================================================

-- Not in this script: Phase 2 queries go in sql/02_business_analysis.sql.

-- =============================================================================
-- Section 3 — Validation
-- =============================================================================

-- Run in notebooks/02_cleaning_eda.ipynb → Raw-to-clean reconciliation:
-- rows, users, sessions, event-name counts, date range, failed conversions,
-- orders and revenue, each difference explained by a rule in this script.

-- =============================================================================
-- Section 4 — Output
-- =============================================================================

-- The three views above are the output: p10_ga4.events_clean,
-- p10_ga4.orders and p10_ga4.purchase_items_clean.

-- =============================================================================
-- Assumptions
-- =============================================================================

-- • Purchase events sharing a real transaction_id and session are one order.
-- • A purchase event without a real ID is a separate order; repeats among
--   these cannot be detected.
-- • event_date is in UTC (it matches the timestamp's UTC date on every event).

-- =============================================================================
-- Limitations
-- =============================================================================

-- • The source is an obfuscated sample; figures describe the sample only.
-- • Order revenue and item revenue differ by about $1 on 18.6% of
--   single-event orders; order revenue is used for totals.
-- • user_pseudo_id identifies a browser or device, not a person.

-- =============================================================================
-- Related Documentation
-- =============================================================================

-- README.md
-- PROJECT_INFO.md
-- docs/phase_01_data_preparation.md
-- docs/data_dictionary.md
-- docs/assumption_register.md
-- docs/cleaning_log.md

/*
===============================================================================
End of Script
===============================================================================
*/
