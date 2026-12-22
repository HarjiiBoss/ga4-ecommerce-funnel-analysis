# Executive Summary

> This document provides a concise, decision-focused summary of the project.
>
> It is intended for stakeholders who need to understand the business problem, key findings, recommendations, and expected business impact without reviewing the full technical analysis.
>
> Every statement should be supported by evidence presented elsewhere in the project.

---

# Project Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Industry | Ecommerce |
| Domain | Product Analytics |
| Project Type | Portfolio Project |
| Analyst | Taofeek Salami |
| Date | 2026-11-29 |

---

# Business Problem

The product team of the Google Merchandise Store needs to know where in the purchase journey sessions end without a purchase, and whether sessions from some visitor groups reach each step at a different rate, so that testing effort goes to the step and the group where it can matter most. The evidence is Google's obfuscated GA4 sample of the store: 360,129 sessions from 270,154 users, 1 November 2020 to 31 January 2021, of which 1.35% include a purchase.

---

# Business Objective

- Find the step of the session-based checkout funnel that loses the most sessions.
- Test whether device, traffic medium or new versus returning status shows a gap at that step that meets rules fixed before any data was seen: BH-adjusted $p \le 0.10$ and a relative gap of at least 10%.
- Recommend which step to test first, and for whom.

---

# Key Findings

| Finding | Business Implication |
|----------|----------------------|
| `view_item` loses the most sessions: 283,109 (78.61%) end without viewing an item | The first step to test is getting sessions to a product page |
| New-visitor sessions view an item less often than returning sessions: 19.97% against 25.13%, a gap of −5.16 points (95% interval −5.53 to −4.79), −20.5% relative | The only segment gap that meets the rules; it holds without the Black Friday and Cyber Monday weeks (−5.65 points) and without sessions whose traffic medium is a placeholder value (−5.10 points) |
| Device shows no gap, and traffic medium gaps are small: 3.0% to 5.4% relative | A test does not need to be split by device or medium |
| 1,852 sessions with a purchase have no cart event in order, and 240 of the final week's 343 orders carry $0 revenue | Cart events and late-January revenue need checking before they are used for decisions |

---

# Recommendations

| Recommendation | Expected Benefit |
|----------------|------------------|
| Run an A/B test at the `view_item` step aimed at new-visitor sessions | Testing effort goes to the step that loses the most sessions and the only group whose gap meets the rules |
| Check that `view_item`, cart and purchase revenue events are recorded completely before the test | The test measures what it is meant to, and later funnel steps can be used for decisions |
| Compare session-level rates with standard errors clustered by user | Intervals that allow for repeated sessions from the same user; here the clustered standard errors were up to 1.23 times the naive ones |

---

# Expected Business Impact

The analysis shows where to test, not how much a change would raise conversion: no change was randomised in this data. The size of any gain is what the recommended test measures.

---

# Risks & Limitations

- The sample is obfuscated, so figures describe the sample, not the store.
- A gap between visitor groups can reflect who the visitors are rather than the page they see.
- One person on several browsers or devices counts as several users.
- New-visitor sessions also purchase less often than returning ones (0.68% against 3.10%), a wider relative gap than at `view_item`. Segments were not tested at later steps, so `view_item` may not be where new visitors fall furthest behind.
- Ranking steps by sessions lost favours the first step: `view_item` ranks first whenever fewer than half of sessions view an item. By drop-off rate, `add_to_cart` is slightly higher (80.31% against 78.61%).

---

# Next Steps

- Set the minimum effect worth detecting and size the test, using 19.97% as the new-visitor baseline.
- Run the tracking checks on `view_item`, cart and purchase events.
- Run the test and compare everyone as assigned.

---

# Supporting Deliverables

| Deliverable | Location |
|-------------|----------|
| README | README.md |
| Technical Documentation | docs/ |
| SQL Scripts | sql/ |
| Python Notebooks | notebooks/ |
| Dashboard | tableau/ |
| Outputs | outputs/ |

---

# Executive Takeaway

In the store's GA4 sample, 78.61% of 360,129 sessions end without viewing an item, the step where the funnel loses the most sessions. New-visitor sessions reach a product page less often than returning ones (19.97% against 25.13%), and this is the only segment gap that meets the rules fixed before the analysis. Device and traffic medium do not separate sessions by enough to matter.

The next step is an A/B test at the product-view step aimed at new visitors, after checking that the events it relies on are recorded completely. The test, not this analysis, will show how much a change can lift conversion.
