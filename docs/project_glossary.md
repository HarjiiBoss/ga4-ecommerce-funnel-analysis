# Project Glossary

Terms used in this project's documentation, code and findings. Definitions are written for this project.

---

# Glossary

| Term | Category | Definition | Notes |
|------|----------|------------|------|
| Benjamini-Hochberg correction | Analytical | A method that limits the expected share of false findings among the comparisons reported | Applied at q = 0.10 to the segment comparisons |
| Cart-optional funnel | Analytical | The funnel computed with `add_to_cart` optional, so `begin_checkout` can follow `view_item` directly | Sensitivity check for the 4,766 checkout sessions without a cart event |
| Drop-off | Analytical | The share of sessions reaching a step that do not reach the next one | 1 − step conversion |
| Ordering tolerance | Analytical | A funnel step counts if logged no earlier than 1 second before the previous step's first event | Set from the Phase 1 timing evidence |
| Sensitivity check | Analytical | Repeating an analysis with one choice changed, to see whether the result depends on it | User-based funnel, cart-optional funnel, Black Friday weeks |
| Sessions lost | Analytical | Sessions reaching the previous step minus sessions reaching this step | Ranks the funnel steps |
| Step conversion | Analytical | Sessions reaching a step ÷ sessions reaching the previous step | |
| Week-N retention | Analytical | Share of a weekly cohort with any event in days 7N to 7N+6 after their first visit | |
| Weekly cohort | Analytical | New users grouped by the calendar week (Monday to Sunday) of their `first_visit` event | |
| Average order value | Business | Revenue recorded in the sample ÷ number of orders | Reported with the median order value |
| Funnel | Business | The ordered steps from viewing a product to purchasing: `view_item`, `add_to_cart`, `begin_checkout`, `add_shipping_info`, `add_payment_info`, `purchase` | Starts from all sessions |
| Order | Business | One real transaction ID within one session, or one purchase event without a real ID | Each order is counted once |
| Revenue recorded in the sample | Business | Sum of order revenue over orders, in US dollars | The sample is obfuscated, so it is not the store's actual revenue |
| Session conversion rate | Business | Sessions with at least one `purchase` event ÷ all sessions | |
| Event | Dataset | One action recorded by GA4, such as a page view or a purchase | One row of `events_clean` |
| Event parameter | Dataset | A key and value attached to an event, stored in the `event_params` array | `ga_session_id`, `ga_session_number` and `medium` were used |
| First-touch medium | Dataset | The medium of the user's first visit to the store, from `traffic_source.medium` | Used for medium segments |
| Obfuscated sample | Dataset | Google's sample export with values altered and placeholders added to protect the store's data | Figures describe the sample only |
| Placeholder value | Dataset | A value that stands in for missing or hidden data: `<Other>`, `(data deleted)`, `(not set)`, empty or NULL | |
| Session | Dataset | One visit: a `user_pseudo_id` and `ga_session_id` pair | 360,129 sessions |
| `user_pseudo_id` | Dataset | GA4's identifier for a browser or device | Not a person |
| BigQuery sandbox | Technical | Google's free BigQuery mode: 1 TiB of queries a month, 10 GiB of storage for life, no DML, tables expire after 60 days | |
| Clean layer | Technical | Views over the raw layer that apply the cleaning rules | `sql/01_data_preparation.sql` |
| Cost cap | Technical | `maximum_bytes_billed`: a query that would scan more fails instead of running | 1 GB by default; 2 GB for the events build |
| Dry run | Technical | A query that returns the bytes it would scan without running | Costs nothing |
| Raw layer | Technical | The fields the project uses, copied unchanged from the source into `p10_ga4` | Built once by notebook 01 |
| View | Technical | A saved query that behaves like a table but stores no data | |
| Warehouse Snapshot Check | Technical | The loading notebook's comparison of the source tables with `data/raw/WAREHOUSE_SNAPSHOT.csv` | Stops if a table was added, removed or changed size |