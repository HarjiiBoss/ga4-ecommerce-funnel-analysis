/*
===============================================================================
Project      : GA4 E-Commerce Funnel & Retention Analysis
Repository   : ga4-ecommerce-funnel-analysis
Author       : Taofeek Salami
Date Created : 2026-10-30
Last Updated : 2026-11-28

Phase        : Phase 2 - Business Analysis
Purpose      : Describe the KPIs, the checkout funnel, segments, trend,
               retention and revenue from the clean layer.
Status       : In progress

Business Question
-----------------
At which step of the session-based checkout funnel does the sample lose the
most sessions, and do device category, traffic medium or new versus returning
status show gaps at that step that meet the Analysis Rules?
(PROJECT_INFO.md → Primary Business Question)

Notes
-----
- Reads the clean-layer views built by sql/01_data_preparation.sql.
- notebooks/03_business_analysis.ipynb reads each query from this file by
  its number, runs it, prints the result and saves it to outputs/.
- Descriptive only: no p-values or confidence intervals. The segment tests
  under the Analysis Rules belong to Phase 4.
- The notebook finds each query by its numbered comment and ends it at the
  first line that ends in a semicolon, so only a query's last line may end
  with one (comments inside a query must not).

===============================================================================
*/

-- =============================================================================
-- Environment / Database
-- =============================================================================

-- Tables are named dataset.table (p10_ga4.events_clean); the notebook adds the
-- project from GCP_PROJECT_ID in .env. Location: US.

-- =============================================================================
-- Section 1 — Data Preparation
-- =============================================================================

-- Purpose:
-- One row per session, so every Phase 2 query counts sessions the same way.

-- 2.0 What does each session look like: when it started, its segments, and
--     when each funnel event first and last happened in it?
--     A session belongs to the day of its first event (UTC). Segment values
--     are taken from the session's first event; query 2.0b checks that they
--     do not change within a session.
CREATE OR REPLACE VIEW p10_ga4.sessions AS
SELECT
    session_key,
    ANY_VALUE(user_pseudo_id) AS user_pseudo_id,
    MIN(event_ts) AS session_start_ts,
    DATE(MIN(event_ts)) AS session_date,
    -- ARRAY_AGG(x ORDER BY event_ts LIMIT 1)[OFFSET(0)] takes x from the session's first event.
    ARRAY_AGG(device_category ORDER BY event_ts LIMIT 1)[OFFSET(0)] AS device_category,
    ARRAY_AGG(first_touch_medium ORDER BY event_ts LIMIT 1)[OFFSET(0)] AS first_touch_medium,
    ARRAY_AGG(is_placeholder_medium ORDER BY event_ts LIMIT 1)[OFFSET(0)] AS is_placeholder_medium,
    ARRAY_AGG(country ORDER BY event_ts LIMIT 1)[OFFSET(0)] AS country,
    MIN(ga_session_number) AS ga_session_number,
    IF(MIN(ga_session_number) = 1, 'new', 'returning') AS visitor_type,
    COUNT(*) AS events,
    -- First and last time of each funnel event in the session (NULL if absent).
    MIN(IF(event_name = 'view_item', event_ts, NULL)) AS first_view_item,
    MAX(IF(event_name = 'view_item', event_ts, NULL)) AS last_view_item,
    MIN(IF(event_name = 'add_to_cart', event_ts, NULL)) AS first_add_to_cart,
    MAX(IF(event_name = 'add_to_cart', event_ts, NULL)) AS last_add_to_cart,
    MIN(IF(event_name = 'begin_checkout', event_ts, NULL)) AS first_begin_checkout,
    MAX(IF(event_name = 'begin_checkout', event_ts, NULL)) AS last_begin_checkout,
    MIN(IF(event_name = 'add_shipping_info', event_ts, NULL)) AS first_add_shipping_info,
    MAX(IF(event_name = 'add_shipping_info', event_ts, NULL)) AS last_add_shipping_info,
    MIN(IF(event_name = 'add_payment_info', event_ts, NULL)) AS first_add_payment_info,
    MAX(IF(event_name = 'add_payment_info', event_ts, NULL)) AS last_add_payment_info,
    MIN(IF(event_name = 'purchase', event_ts, NULL)) AS first_purchase,
    MAX(IF(event_name = 'purchase', event_ts, NULL)) AS last_purchase,
    COUNTIF(event_name = 'purchase') > 0 AS has_purchase
FROM p10_ga4.events_clean
GROUP BY session_key;

-- =============================================================================
-- Section 2 — Analysis
-- =============================================================================

-- Purpose:
-- The KPI baseline and the primary funnel (PROJECT_INFO.md → Planned Success Metrics).

-- 2.1 What are the baseline KPIs: sessions, users, purchasing sessions,
--     session conversion rate, orders, purchasing users and revenue recorded
--     in the sample? Each rate is given with its numerator and denominator.
SELECT
    (SELECT COUNT(*) FROM p10_ga4.sessions) AS sessions,
    (SELECT COUNT(DISTINCT user_pseudo_id) FROM p10_ga4.sessions) AS users,
    (SELECT COUNTIF(has_purchase) FROM p10_ga4.sessions) AS sessions_with_purchase,
    (SELECT COUNT(*) FROM p10_ga4.orders) AS orders,
    (SELECT COUNT(DISTINCT user_pseudo_id) FROM p10_ga4.orders) AS purchasing_users,
    (SELECT SUM(order_revenue_usd) FROM p10_ga4.orders) AS revenue_usd;

-- 2.2 How many sessions reach each step of the ordered funnel?
--     A session reaches step k if it reached step k-1 and has a step-k event
--     no earlier than 1 second before its first step-(k-1) event
--     (PROJECT_INFO.md → primary metric). "last step-k event >= first
--     step-(k-1) event minus 1 second" means at least one step-k event
--     qualifies. IFNULL(..., FALSE) treats a missing event as not reached.
WITH pairs AS (
    SELECT
        first_view_item IS NOT NULL AS has_view,
        IFNULL(last_add_to_cart >= TIMESTAMP_SUB(first_view_item, INTERVAL 1 SECOND), FALSE) AS cart_after_view,
        IFNULL(last_begin_checkout >= TIMESTAMP_SUB(first_add_to_cart, INTERVAL 1 SECOND), FALSE) AS checkout_after_cart,
        IFNULL(last_add_shipping_info >= TIMESTAMP_SUB(first_begin_checkout, INTERVAL 1 SECOND), FALSE) AS shipping_after_checkout,
        IFNULL(last_add_payment_info >= TIMESTAMP_SUB(first_add_shipping_info, INTERVAL 1 SECOND), FALSE) AS payment_after_shipping,
        IFNULL(last_purchase >= TIMESTAMP_SUB(first_add_payment_info, INTERVAL 1 SECOND), FALSE) AS purchase_after_payment
    FROM p10_ga4.sessions
)
SELECT
    COUNT(*) AS all_sessions,
    COUNTIF(has_view) AS view_item,
    COUNTIF(has_view AND cart_after_view) AS add_to_cart,
    COUNTIF(has_view AND cart_after_view AND checkout_after_cart) AS begin_checkout,
    COUNTIF(has_view AND cart_after_view AND checkout_after_cart AND shipping_after_checkout) AS add_shipping_info,
    COUNTIF(has_view AND cart_after_view AND checkout_after_cart AND shipping_after_checkout
            AND payment_after_shipping) AS add_payment_info,
    COUNTIF(has_view AND cart_after_view AND checkout_after_cart AND shipping_after_checkout
            AND payment_after_shipping AND purchase_after_payment) AS purchase
FROM pairs;

-- 2.3a Sensitivity: how many sessions reach each step when add_to_cart is
--      optional? begin_checkout counts if it follows view_item (1-second
--      tolerance), with or without a cart event (PROJECT_INFO.md → Analysis
--      Rules, cart-optional sensitivity funnel). Later steps as in 2.2.
WITH pairs AS (
    SELECT
        first_view_item IS NOT NULL AS has_view,
        IFNULL(last_begin_checkout >= TIMESTAMP_SUB(first_view_item, INTERVAL 1 SECOND), FALSE) AS checkout_after_view,
        IFNULL(last_add_shipping_info >= TIMESTAMP_SUB(first_begin_checkout, INTERVAL 1 SECOND), FALSE) AS shipping_after_checkout,
        IFNULL(last_add_payment_info >= TIMESTAMP_SUB(first_add_shipping_info, INTERVAL 1 SECOND), FALSE) AS payment_after_shipping,
        IFNULL(last_purchase >= TIMESTAMP_SUB(first_add_payment_info, INTERVAL 1 SECOND), FALSE) AS purchase_after_payment
    FROM p10_ga4.sessions
)
SELECT
    COUNT(*) AS all_sessions,
    COUNTIF(has_view) AS view_item,
    COUNTIF(has_view AND checkout_after_view) AS begin_checkout,
    COUNTIF(has_view AND checkout_after_view AND shipping_after_checkout) AS add_shipping_info,
    COUNTIF(has_view AND checkout_after_view AND shipping_after_checkout AND payment_after_shipping) AS add_payment_info,
    COUNTIF(has_view AND checkout_after_view AND shipping_after_checkout AND payment_after_shipping
            AND purchase_after_payment) AS purchase
FROM pairs;

-- 2.3b Sensitivity: how many users reach each step when a step counts if the
--      user did it in any session in the window (user-based funnel)? Each step
--      also requires the steps before it, in any order and any session.
WITH users AS (
    SELECT
        user_pseudo_id,
        LOGICAL_OR(first_view_item IS NOT NULL) AS did_view,
        LOGICAL_OR(first_add_to_cart IS NOT NULL) AS did_cart,
        LOGICAL_OR(first_begin_checkout IS NOT NULL) AS did_checkout,
        LOGICAL_OR(first_add_shipping_info IS NOT NULL) AS did_shipping,
        LOGICAL_OR(first_add_payment_info IS NOT NULL) AS did_payment,
        LOGICAL_OR(has_purchase) AS did_purchase
    FROM p10_ga4.sessions
    GROUP BY user_pseudo_id
)
SELECT
    COUNT(*) AS all_users,
    COUNTIF(did_view) AS view_item,
    COUNTIF(did_view AND did_cart) AS add_to_cart,
    COUNTIF(did_view AND did_cart AND did_checkout) AS begin_checkout,
    COUNTIF(did_view AND did_cart AND did_checkout AND did_shipping) AS add_shipping_info,
    COUNTIF(did_view AND did_cart AND did_checkout AND did_shipping AND did_payment) AS add_payment_info,
    COUNTIF(did_view AND did_cart AND did_checkout AND did_shipping AND did_payment AND did_purchase) AS purchase
FROM users;

-- 2.3c Of the sessions with a purchase, which step of the ordered funnel does
--      each one first fail to reach? Explains the gap between sessions with a
--      purchase (2.1) and sessions reaching purchase in the ordered funnel (2.2).
WITH pairs AS (
    SELECT
        has_purchase,
        first_view_item IS NOT NULL AS has_view,
        IFNULL(last_add_to_cart >= TIMESTAMP_SUB(first_view_item, INTERVAL 1 SECOND), FALSE) AS cart_after_view,
        IFNULL(last_begin_checkout >= TIMESTAMP_SUB(first_add_to_cart, INTERVAL 1 SECOND), FALSE) AS checkout_after_cart,
        IFNULL(last_add_shipping_info >= TIMESTAMP_SUB(first_begin_checkout, INTERVAL 1 SECOND), FALSE) AS shipping_after_checkout,
        IFNULL(last_add_payment_info >= TIMESTAMP_SUB(first_add_shipping_info, INTERVAL 1 SECOND), FALSE) AS payment_after_shipping,
        IFNULL(last_purchase >= TIMESTAMP_SUB(first_add_payment_info, INTERVAL 1 SECOND), FALSE) AS purchase_after_payment
    FROM p10_ga4.sessions
)
SELECT
    -- CASE returns the first condition that is true, so each session gets its first missing step.
    CASE
        WHEN NOT has_view THEN '1 view_item'
        WHEN NOT cart_after_view THEN '2 add_to_cart'
        WHEN NOT checkout_after_cart THEN '3 begin_checkout'
        WHEN NOT shipping_after_checkout THEN '4 add_shipping_info'
        WHEN NOT payment_after_shipping THEN '5 add_payment_info'
        WHEN NOT purchase_after_payment THEN '6 purchase'
        ELSE 'reached purchase in order'
    END AS first_step_not_reached,
    COUNT(*) AS sessions_with_purchase
FROM pairs
WHERE has_purchase
GROUP BY first_step_not_reached
ORDER BY first_step_not_reached;

-- 2.4 For each segment, how many sessions are there, how many view an item
--     (the step with the most sessions lost, 2.2), and how many include a
--     purchase? One row per segment level, for device, first-touch medium,
--     new versus returning, and country. The rates and the gap from the rest of
--     the sessions are computed in the notebook. Descriptive only: the segment
--     tests under the Analysis Rules are Phase 4.
WITH s AS (
    SELECT
        device_category,
        first_touch_medium,
        is_placeholder_medium,
        visitor_type,
        country,
        first_view_item IS NOT NULL AS viewed_item,
        has_purchase
    FROM p10_ga4.sessions
),
-- One row per session and dimension, so every dimension is counted by the same GROUP BY.
by_dimension AS (
    SELECT 'device_category' AS dimension, device_category AS level, FALSE AS is_placeholder, viewed_item, has_purchase FROM s
    UNION ALL
    SELECT 'first_touch_medium', first_touch_medium, is_placeholder_medium, viewed_item, has_purchase FROM s
    UNION ALL
    SELECT 'visitor_type', visitor_type, FALSE, viewed_item, has_purchase FROM s
    UNION ALL
    SELECT 'country', country, FALSE, viewed_item, has_purchase FROM s
)
SELECT
    dimension,
    level,
    LOGICAL_OR(is_placeholder) AS is_placeholder,
    COUNT(*) AS sessions,
    COUNTIF(viewed_item) AS sessions_viewing_item,
    COUNTIF(has_purchase) AS sessions_with_purchase
FROM by_dimension
GROUP BY dimension, level
-- level breaks ties between equal session counts, so the rows come back in the same order on every run.
ORDER BY dimension, sessions DESC, level;

-- 2.5 How do sessions, session conversion, orders and revenue move week by
--     week? Weeks run Monday to Sunday; a session counts in the week of its
--     first event. The first week (starting 26 October 2020) holds only
--     1 November, so it is partial; days_in_window shows this.
WITH weekly_sessions AS (
    SELECT
        DATE_TRUNC(session_date, WEEK(MONDAY)) AS week_start,
        COUNT(DISTINCT session_date) AS days_in_window,
        COUNT(*) AS sessions,
        COUNTIF(has_purchase) AS sessions_with_purchase
    FROM p10_ga4.sessions
    GROUP BY week_start
),
weekly_orders AS (
    SELECT
        DATE_TRUNC(DATE(order_ts), WEEK(MONDAY)) AS week_start,
        COUNT(*) AS orders,
        SUM(order_revenue_usd) AS revenue_usd
    FROM p10_ga4.orders
    GROUP BY week_start
)
SELECT
    s.week_start,
    s.days_in_window,
    s.sessions,
    s.sessions_with_purchase,
    IFNULL(o.orders, 0) AS orders,
    IFNULL(o.revenue_usd, 0) AS revenue_usd
FROM weekly_sessions AS s
LEFT JOIN weekly_orders AS o USING (week_start)   -- LEFT JOIN keeps a week with no orders
ORDER BY s.week_start;

-- 2.5b How large are orders week by week? Orders, average and median order
--      value per week, to check whether the change in weekly revenue follows
--      the number of orders or the size of each order.
SELECT
    DATE_TRUNC(DATE(order_ts), WEEK(MONDAY)) AS week_start,
    COUNT(*) AS orders,
    ROUND(AVG(order_revenue_usd), 2) AS average_order_value_usd,
    APPROX_QUANTILES(order_revenue_usd, 100)[OFFSET(50)] AS median_order_value_usd,   -- approximate median
    COUNTIF(order_revenue_usd < 20) AS orders_under_20_usd,
    COUNTIF(order_revenue_usd = 0) AS zero_revenue_orders
FROM p10_ga4.orders
GROUP BY week_start
ORDER BY week_start;

-- 2.6 Of the new users in each weekly cohort, how many have any event in
--     week N after their first visit? (PROJECT_INFO.md → Week-N retention.)
--     Cohort: the Monday-to-Sunday week of the user's first_visit event.
--     Week N: days 7N to 7N+6 after the first-visit date (week 0 holds the
--     first visit itself). Users with no first_visit event in the window are
--     not new in this sample and are left out. Which cells are observable is
--     worked out in the notebook from each cohort's last first-visit date.
WITH first_visits AS (
    SELECT user_pseudo_id, MIN(event_date) AS first_date
    FROM p10_ga4.events_clean
    WHERE event_name = 'first_visit'
    GROUP BY user_pseudo_id
),
active_days AS (
    SELECT DISTINCT user_pseudo_id, event_date
    FROM p10_ga4.events_clean
),
cohorts AS (
    SELECT
        DATE_TRUNC(first_date, WEEK(MONDAY)) AS cohort_week,
        COUNT(*) AS cohort_users,
        MAX(first_date) AS last_first_visit
    FROM first_visits
    GROUP BY cohort_week
),
retained AS (
    SELECT
        DATE_TRUNC(f.first_date, WEEK(MONDAY)) AS cohort_week,
        DIV(DATE_DIFF(a.event_date, f.first_date, DAY), 7) AS week_n,   -- DIV is whole-number division
        COUNT(DISTINCT f.user_pseudo_id) AS retained_users
    FROM first_visits AS f
    JOIN active_days AS a
      ON a.user_pseudo_id = f.user_pseudo_id AND a.event_date >= f.first_date
    GROUP BY cohort_week, week_n
)
SELECT
    c.cohort_week,
    c.cohort_users,
    c.last_first_visit,
    r.week_n,
    r.retained_users
FROM cohorts AS c
JOIN retained AS r USING (cohort_week)
ORDER BY c.cohort_week, r.week_n;

-- 2.7a How is the item revenue recorded in the sample spread across item
--      categories? Items of an order recorded more than once are counted once:
--      for a real transaction ID, only the items on the user's first purchase
--      event for that ID are kept. Item revenue is used only for these shares
--      (cleaning log: order and item revenue differ by about $1 on 18.6% of
--      orders).
WITH items AS (
    SELECT
        IFNULL(NULLIF(item_category, ''), '(missing)') AS item_category,
        item_revenue_in_usd,
        quantity,
        transaction_id,
        event_ts,
        -- Earliest purchase event of this ID for this user; NULL IDs are not grouped together.
        IF(transaction_id IS NULL, event_ts,
           MIN(event_ts) OVER (PARTITION BY transaction_id, user_pseudo_id)) AS first_event_ts
    FROM p10_ga4.purchase_items_clean
)
SELECT
    item_category,
    COUNT(*) AS item_lines,
    SUM(quantity) AS units,
    SUM(item_revenue_in_usd) AS item_revenue_usd
FROM items
WHERE event_ts = first_event_ts
GROUP BY item_category
ORDER BY item_revenue_usd DESC;

-- 2.7b How many orders and how much revenue recorded in the sample does each
--      purchasing user have? One row per purchasing user; concentration and
--      repeat purchasing are worked out in the notebook.
SELECT
    user_pseudo_id,
    COUNT(*) AS orders,
    SUM(order_revenue_usd) AS revenue_usd
FROM p10_ga4.orders
GROUP BY user_pseudo_id;

-- =============================================================================
-- Section 3 — Validation
-- =============================================================================

-- 2.0b Are segment values constant within a session? Counts sessions whose
--      events carry more than one device, first-touch medium, country or
--      session number. Run before the segment results are read.
SELECT
    COUNTIF(devices > 1) AS sessions_with_several_devices,
    COUNTIF(media > 1) AS sessions_with_several_media,
    COUNTIF(countries > 1) AS sessions_with_several_countries,
    COUNTIF(session_numbers > 1) AS sessions_with_several_session_numbers
FROM (
    SELECT
        session_key,
        COUNT(DISTINCT device_category) AS devices,
        COUNT(DISTINCT first_touch_medium) AS media,
        COUNT(DISTINCT country) AS countries,
        COUNT(DISTINCT ga_session_number) AS session_numbers
    FROM p10_ga4.events_clean
    GROUP BY session_key
);

-- =============================================================================
-- Section 4 — Output
-- =============================================================================

-- The view p10_ga4.sessions, and the results of each query, saved by the
-- notebook to outputs/ under the query number.

-- =============================================================================
-- Assumptions
-- =============================================================================

-- • A session belongs to the day of its first event (UTC).
-- • A session's segment is the value on its first event (checked by 2.0b).

-- =============================================================================
-- Limitations
-- =============================================================================

-- • Descriptive only: gaps between segments are not tested here.
-- • The source is an obfuscated sample; figures describe the sample only.

-- =============================================================================
-- Related Documentation
-- =============================================================================

-- README.md
-- PROJECT_INFO.md
-- docs/phase_02_business_analysis.md
-- docs/data_dictionary.md
-- docs/assumption_register.md

/*
===============================================================================
End of Script
===============================================================================
*/
