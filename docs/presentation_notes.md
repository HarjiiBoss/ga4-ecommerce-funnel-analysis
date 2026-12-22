# Presentation Notes

> This document supports the preparation and delivery of presentations based on the completed analytical project.
>
> It is intended to help structure the narrative, anticipate stakeholder questions, and ensure that technical findings are communicated in a clear, business-focused manner.
>
> Slides should support the presentation—not replace it.

---

# Presentation Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Audience | Store product team: product manager and analyst |
| Presenter | Taofeek Salami |
| Date | Prepared 2026-11-30 |
| Duration | 10 minutes, then questions |
| Presentation Type | Stakeholder briefing, presented from the Tableau dashboard |

---

# Presentation Objective

- The audience can say where the funnel loses the most sessions and which visitor group falls short at that step.
- The audience sees that the rules for what counts as a gap were fixed before any data was examined, and how the tests guard against false positives.
- The audience leaves with the next step: an A/B test at `view_item` aimed at new-visitor sessions, after the tracking checks.

---

# Audience

| Audience | Primary Interest |
|----------|------------------|
| Product manager | Which step to test first, for whom, and how sure the evidence is |
| Analyst | The method: the session funnel, the rules fixed in advance, clustered standard errors, Benjamini-Hochberg |

---

# Core Message

> 78.61% of sessions end without viewing an item, and new-visitor sessions are the only group that falls short there by more than the rule set in advance, so the first A/B test belongs at the product-view step, aimed at new visitors.

---

# Story Structure

```
Situation
↓
Business Problem
↓
Evidence
↓
Key Insights
↓
Recommendations
↓
Expected Business Impact
```

---

# Presentation Outline

| Step | Purpose | Key Message |
|-------|---------|-------------|
| 1 | Title and question | Which funnel step to test first, and for whom |
| 2 | Context | Google's obfuscated GA4 sample: 360,129 sessions, November 2020 to January 2021; figures describe the sample, not the store |
| 3 | Where sessions are lost (Funnel) | `view_item` loses the most sessions: 78.61% end without viewing an item |
| 4 | How gaps were judged | Rules fixed before the data: a gap counts only with BH-adjusted p ≤ 0.10 and a relative gap of at least 10%; standard errors clustered by user |
| 5 | Who falls short (Segment Gaps) | Only new-visitor sessions: 19.97% against 25.13%, a gap of −5.16 points |
| 6 | Does it hold (Sensitivity) | Yes: without the peak weeks and without placeholder-medium sessions |
| 7 | Recommendation | A/B test at `view_item` aimed at new visitors, after the tracking checks |
| 8 | Limits | A gap shows where to test, not what a change would gain |

---

# Key Talking Points

## Context

- The data is Google's public, obfuscated GA4 export of its merchandise store, queried in BigQuery; every figure describes the sample.
- The question and the rules for judging gaps were written before any query returned outcome data.

---

## Business Problem

- The product team needs one place to start testing: the step that loses the most sessions, and the visitor group that falls short there.

---

## Methodology

- Steps are ranked by sessions lost, not by drop-off rate, because the biggest rate is not always the biggest loss.
- Each segment is compared with all other sessions. One user can have several sessions, so standard errors are clustered by user; clustering widened the new-versus-returning standard error by 18.7%.
- Eight comparisons are corrected together with Benjamini-Hochberg, and a gap must also be at least 10% relative to count.

---

## Key Findings

- 78.61% of sessions end without viewing an item.
- New-visitor sessions view an item at 19.97% against 25.13% for returning sessions; it is the only gap that meets the rules, and it holds in both sensitivity checks.
- Organic, referral and cpc pass the correction but are under 10% relative, so they do not count; device shows no gap.

---

## Recommendations

- Run an A/B test at `view_item` aimed at new-visitor sessions.
- First check that `view_item`, cart and purchase revenue events are recorded completely: 1,852 purchasing sessions have no cart event in order, and 240 of the final week's 343 orders carry $0.

---

## Business Impact

- The analysis points the first test at the step and group where the gap is largest; the test itself measures what a change would gain.

---

# Demonstrations

| Item | Purpose |
|------|---------|
| Tableau dashboard, Run filter | Show the new-visitor gap holding in all three runs |
| Tableau dashboard, Dimension filter and hover | Show that filters reach only the segment views, and the tooltip's interval and p-value |
| `notebooks/04_segment_tests.ipynb`, section 4.3 | For the analyst: the clustered and naive standard errors side by side |

---

# Questions to Anticipate

| Question | Response |
|----------|----------|
| Why cluster the standard errors? | 360,129 sessions come from 270,154 users, and sessions of one user are related; treating them as independent makes intervals too narrow. Clustering widened the new-versus-returning standard error by 18.7% |
| Organic and referral are significant. Why not act on them? | The rule fixed in advance needs both significance and a gap of at least 10% relative; theirs are 3.0% to 5.4%. With this many sessions, small gaps are significant |
| Why `view_item` and not checkout? | The rule ranks steps by sessions lost; `view_item` loses 283,109, far more than any later step |
| Does being a new visitor cause the lower rate? | The data cannot say. No change was randomised, so the gap shows where to test; the A/B test measures the effect |
| Why Benjamini-Hochberg and not Bonferroni? | This is a scan to choose where to test, so a small share of false leads is acceptable; every lead is tested before anything ships |

---

# Risks During Presentation

- Reading the gap as an effect: the data shows that new-visitor sessions view items less often, not why.
- Significance against size: the two-part rule needs explaining before the medium gaps are shown.
- Data limits: the sample is obfuscated, and cart events and late-January revenue have recording issues.

---

# Presentation Checklist

Before presenting, confirm:

- [x] Business objective is clear.
- [x] Story follows a logical sequence.
- [x] Every claim is supported by evidence.
- [x] Visualizations are accurate.
- [x] Recommendations are actionable.
- [x] Technical language matches the audience.
- Timing has been rehearsed: not applicable. The briefing was written for a portfolio project and has not been presented; rehearse it before any real presentation.
- [x] Questions have been anticipated.

---

# Follow-up Actions

- Share the Tableau Public link and the repository.
- Agree the minimum effect worth detecting, so the A/B test can be sized.
- Record any question that could not be answered, and add it to Questions to Anticipate.

---

# Presentation Notes

- Present from the dashboard with Run set to Primary; switch the Run filter during step 6 so the audience sees the new-visitor bar stay the only one that meets the rules.
