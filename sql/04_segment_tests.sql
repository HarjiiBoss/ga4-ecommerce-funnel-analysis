/*
===============================================================================
Project      : GA4 E-Commerce Funnel & Retention Analysis
Repository   : ga4-ecommerce-funnel-analysis
Author       : Taofeek Salami
Date Created : 2026-11-29
Last Updated : 2026-11-29

Phase        : Phase 4 - Advanced Analytics & Modelling
Purpose      : Return one row per session for the segment tests at
               view_item planned in Phase 3.
Status       : In progress

Business Question
-----------------
At which step of the session-based checkout funnel does the sample lose the
most sessions, and do device category, traffic medium or new versus returning
status show gaps at that step that meet the Analysis Rules?
(PROJECT_INFO.md → Primary Business Question)

Notes
-----
- Reads the p10_ga4.sessions view built by query 2.0 in
  sql/02_business_analysis.sql.
- notebooks/04_segment_tests.ipynb reads each query from this file by its
  number. The tests run in the notebook (statsmodels), because BigQuery has
  no clustered standard errors.
- The result is held in memory only and never saved: outputs/ holds
  aggregates only (docs/security_notes.md).
===============================================================================
*/

-- 4.1 For each session: which user it belongs to, when it started, its
--     segments, and whether it viewed an item (the step with the most
--     sessions lost, 2.2). Same definitions as query 2.4.
--     user_key replaces user_pseudo_id with a 64-bit hash: the tests only need
--     to know which sessions share a user, so the identifier itself never
--     leaves BigQuery, and an integer column downloads faster than a string.
SELECT
    FARM_FINGERPRINT(user_pseudo_id) AS user_key,
    session_date,
    device_category,
    first_touch_medium,
    is_placeholder_medium,
    visitor_type,
    -- 0/1 rather than TRUE/FALSE, because the regression needs a number.
    IF(first_view_item IS NOT NULL, 1, 0) AS viewed
FROM p10_ga4.sessions;
