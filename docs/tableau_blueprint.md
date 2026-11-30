# Tableau Dashboard Blueprint

<!-- Plan the dashboard before building it. Every visual should support a business decision. -->

---

# Dashboard Overview

| Field | Value |
|--------|-------|
| Dashboard Name | GA4 Funnel: Where to Test First |
| Business Question | Which step of the checkout funnel loses the most sessions, and do sessions from any visitor group reach it at a different rate that meets the Analysis Rules? |
| Audience | Product manager and analyst on the store's product team |
| Last Updated | 2026-11-29 |

---

# Dashboard Objective

Support one decision: which funnel step to A/B test first, and for which sessions. The dashboard shows the step that loses the most sessions (`view_item`), the gap for each segment at that step with its 95% interval, and whether each gap meets the Analysis Rules in the primary run and both sensitivity checks.

---

# Target Audience

- Business Manager: product manager deciding where the next A/B test goes
- Technical Analyst: analyst checking the intervals and the sensitivity results behind that decision

---

# Primary KPIs

| KPI | Definition | Business Purpose |
|-----|------------|------------------|
| Sessions | Sessions in the sample (`q2_1_kpis.csv`, Sessions) | Scale of the evidence |
| Sessions ending without viewing an item | Drop-off at `view_item` in the ordered funnel (`q2_2_funnel.csv`, `drop_off_pct`) | The size of the loss at the step to test |
| View rate: new against returning sessions | Share of new-visitor sessions viewing an item, and the same for returning sessions (`q4_segment_tests.csv`, `view_rate_pct` and `rest_view_rate_pct` for `new`) | The gap behind the recommendation |
| Session conversion rate | Sessions with a purchase ÷ all sessions (`q2_1_kpis.csv`) | Context: the end of the funnel |

---

# Planned Visualizations

| Worksheet | Visualization | Business Question Answered |
|-----------|---------------|----------------------------|
| KPI Sessions, KPI No View, KPI New vs Returning, KPI Conversion | Table/KPI: navy card, gold value, blue-grey label; value from a field | How large is the sample and the loss, and what is the gap? |
| Funnel | Flow → funnel: navy horizontal bars from zero, steps in funnel order, session count on each bar; title from a field: "<drop-off>% of sessions end without viewing an item" | Which step loses the most sessions? |
| Segment Gaps | Deviation → diverging bar from zero with the 95% interval as a thin bar on a synchronised dual axis; the comparison that meets the rules in gold and labelled "meets rules", the others in light grey; title "Only the new-visitor gap at view_item meets the Analysis Rules" | Which segment gaps at `view_item` meet the rules? |
| Sensitivity | Table/KPI: text table, one row per comparison, one column per run, showing the gap in points and whether it meets the rules | Does the decision hold without the peak weeks and without placeholder-medium sessions? |

---

# Filters

- Run (primary; without 23 Nov to 6 Dec 2020; without placeholder medium), single-select, default primary: applies to Segment Gaps
- Dimension (device, first-touch medium, visitor type), multi-select, default all: applies to Segment Gaps and Sensitivity

---

# Dashboard Layout

Fixed size, 1366 × 768 px: the house style's 1600 × 900 scrolled on a 13-inch laptop screen, where most Tableau Public viewers will open it.

```text
+--------------------------------------------------------------------------------+
| GA4 Funnel: Where to Test First                                         [Run]  |
| Google Merchandise Store GA4 sample, November 2020 to January 2021             |
+-------------------+-------------------+-------------------+--------------------+
| KPI Sessions      | KPI No View       | KPI New vs Ret    | KPI Conversion     |
| (navy card)       | (navy card)       | (navy card)       | (navy card)        |
+-------------------+-------------------+------------------------+---------------+
| Funnel (flow)                         | Segment Gaps (deviation)   [Dimension] |
|                                       |                                        |
+---------------------------------------+-------------------+--------------------+
| Sensitivity (table)                   | Insight panel     | Recommendation     |
|                                       | (navy)            | panel (navy)       |
+---------------------------------------+-------------------+--------------------+
|                    Footnote: source, obfuscated sample, link to the repository |
+--------------------------------------------------------------------------------+
```

---

# User Interactions

- Filters: Run (single value, no "All") on Segment Gaps; Dimension (multiple values) on Segment Gaps and Sensitivity.
- Highlight action `Highlight Comparison`: hovering a comparison in Segment Gaps highlights its row in Sensitivity.
- Tooltips: Funnel shows sessions, step conversion and sessions lost; Segment Gaps shows sessions, view rate, rest view rate, gap, 95% interval, relative gap, BH-adjusted p-value and the rules decision; KPI cards state what the value measures.
- Tooltip settings on every sheet: Show tooltips on, Responsive; Include command buttons off; Allow selection by category off. Command buttons would let a viewer Keep Only or Exclude marks and change what the dashboard shows against its own titles.
- Tooltip typography: first line Tableau Bold 9 pt `#1F3864`; the rest Tableau Light 9 pt `#262626`; default white background.
- No drill-down or navigation buttons: one dashboard.

---

# Design Notes

House style: navy and gold, as set in Project 8 (`fintech-credit-risk-analysis`, Phase 5 dashboard design record and workbook).

## Colour Palette

| Use | Hex | RGB |
|-----|-----|-----|
| Primary: KPI cards, panels, funnel bars, titles | `#1F3864` | 31, 56, 100 |
| Gold: KPI values, panel headings, the comparison that meets the rules | `#D4AF37` | 212, 175, 55 |
| Light grey: comparisons that do not meet the rules, axis lines | `#D9D9D9` | 217, 217, 217 |
| Primary text: labels, table text, interval bars, zero line | `#262626` | 38, 38, 38 |
| Muted blue-grey: KPI labels, panel text | `#A9B4C2` | 169, 180, 194 |
| Background | `#FFFFFF` | 255, 255, 255 |

Gold is `#D4AF37`, the gold the Project 8 workbook uses; its design record says `#C9A84C`, which the workbook uses only for a few marks. No red: nothing on this dashboard is a severity.

---

## Typography

| Element | Font | Size | Colour |
|---|---|---:|---|
| Dashboard title | Tableau Bold | 16 pt | `#1F3864` |
| Dashboard subtitle | Tableau Light | 10 pt | `#262626` |
| KPI value | Tableau Bold | 28 pt | `#D4AF37` |
| KPI label | Tableau Bold | 11 pt | `#A9B4C2` |
| Tooltip | Tableau Bold 9 pt `#1F3864` for the first line; Tableau Light 9 pt `#262626` for the rest | 9 pt | `#1F3864` / `#262626` |
| Chart title | Tableau Bold | 10 pt | `#1F3864` |
| Axis labels | Tableau Light | 8 pt | `#262626` |
| Data labels, table text | Tableau Light | 9 pt | `#262626` |
| Panel heading | Tableau Bold | 11 pt | `#D4AF37` |
| Panel text | Tableau Light | 9 pt | `#A9B4C2` |
| Footer | Tableau Light | 8 pt | `#262626`, right-aligned |

---

## Accessibility

| Pair | Contrast | Use |
|---|---:|---|
| Gold on navy | 5.52 : 1 | KPI values, panel headings |
| Blue-grey on navy | 5.53 : 1 | KPI labels, panel text |
| Navy on white | 11.62 : 1 | Titles |
| Dark grey on gold | 7.2 : 1 | Label on the gold bar |
| Gold against light grey | 1.49 : 1 | Too close in lightness to rely on |

Because gold and light grey are close in lightness, the comparison that meets the rules is also labelled "meets rules" in text, so the finding does not depend on colour. All text meets the WCAG AA ratio of 4.5:1; no text below 8 pt.

---

## Layout Notes

- Visual hierarchy: KPI cards → charts → insight and recommendation panels (house style).
- Title and subtitle left-aligned; footer right-aligned.
- KPI cards: navy rounded rectangles, 6 pt corner radius, 8–10 pt internal padding, no border.
- Charts: no gridlines, no borders, legends and axes removed where they repeat a label.
- Bar charts start at zero (Chart Integrity); the diverging bar is centred on zero.

---

# Validation Checklist

- [ ] KPIs verified against source data
- [ ] Calculated fields validated
- [ ] Filters tested
- [ ] Parameters tested
- [ ] Tooltips reviewed
- [ ] Titles and annotations completed
- [ ] Dashboard answers the intended business question
- [ ] Performance acceptable
- [ ] Ready for publication

---

# Business Commentary

Two navy panels on the dashboard, with no typed figures.

**Insight**

- Most sessions end without viewing an item, the largest loss in the funnel.
- Only new-visitor sessions view an item less often than the rest by more than the gap fixed before the analysis, and this holds in every run.
- Device shows no gap, and traffic medium gaps are below the threshold.

**Recommendation**

- Test the product-view step with new visitors first.
- Before the test, check that `view_item`, cart and purchase revenue events are recorded completely.
- The gap shows where to test, not how much a change would gain; the test measures that.

---

# Future Improvements

- Add retention and revenue as a separate dashboard if a question about them is set, rather than adding them to this one.
- Replace the CSV sources with a live connection if the analysis moves to a Tableau edition that connects to BigQuery.

---

# Notes

- Data sources (all from `outputs/`, aggregates only): `q2_1_kpis.csv`, `q2_2_funnel.csv`, and a union of `q4_segment_tests.csv`, `q4_sensitivity_seasonal.csv` and `q4_sensitivity_no_placeholder.csv`; Tableau's union adds a Table Name field, which becomes the Run field.
- Workbook saved as `tableau/ga4_funnel_dashboard.twbx`; each worksheet gets a row in `docs/charts.md` as `tableau/ga4_funnel_dashboard.twbx > <worksheet>`.
- Dashboard preview image saved in `assets/dashboard_preview.png` and linked in the README as a preview of the live dashboard (issue #2, `[P10]`).
- Canvas reduced from the house style's 1600 × 900 to 1366 × 768 so the dashboard fits a laptop browser without scrolling; row heights scaled by about 0.85, fonts unchanged.
