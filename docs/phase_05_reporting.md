# Phase 5 — Reporting, Communication & Publication

> This document records the preparation of all stakeholder-facing deliverables produced during **Phase 5 — Reporting, Communication & Publication**.
>
> The objective of this phase is to transform validated analytical work into clear, trustworthy, and decision-ready communication tailored to the intended audience.
>
> Every conclusion, recommendation, and visualization should accurately reflect the strength of the supporting evidence.

---

# Phase Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Phase | Phase 5 — Reporting, Communication & Publication |
| Status | Complete |
| Started | 2026-11-29 |
| Completed | 2026-11-30 |
| Analyst | Taofeek Salami |
| Last Updated | 2026-11-30 |

---

# Phase Objective

Turn the validated results of Phases 2 and 4 into deliverables the store's product team can act on: which funnel step to A/B test first, and for which sessions. The executive summary was written first and fixes the wording of every finding; the README, report charts, Tableau dashboard, project page and presentation notes are built from it, and every figure in the reader-facing text is checked against the saved outputs.

---

# Target Audience

| Audience | Primary Need |
|----------|--------------|
| Product manager | Which step to test first, for whom, and how sure the evidence is |
| Analyst | The method behind the recommendation, and the files to reproduce it |
| Portfolio reviewer | The question, the decision rule, the result and its limits, in a few minutes |

---

# Deliverables

| Deliverable | Status | Location |
|-------------|--------|----------|
| README | Complete | `README.md` |
| Executive Summary | Complete | `docs/executive_summary.md` |
| Technical Report | Not produced: the phase documents hold the technical record | `docs/phase_00_setup.md` to `docs/phase_05_reporting.md` |
| Dashboard | Complete, published | `tableau/ga4_funnel_dashboard.twbx`; [Tableau Public](https://public.tableau.com/app/profile/taofeek.salami/viz/GA4FunnelWheretoTestFirst/DB01-WheretoTestFirst) |
| Report charts | Complete | `notebooks/05_report_charts.ipynb`; `outputs/chart_01_funnel.png`, `outputs/chart_02_segment_gaps.png` |
| Project page | Complete | `docs/index.html` |
| SQL Scripts | Complete | `sql/` |
| Python Notebooks | Complete | `notebooks/00` to `notebooks/05` |
| Presentation | Notes complete; presented from the dashboard | `docs/presentation_notes.md` |
| Documentation | Complete | `docs/documentation_index.md` |

---

# Executive Summary

See `docs/executive_summary.md`. In short: 78.61% of the sample's 360,129 sessions end without viewing an item, the step where the funnel loses the most sessions. New-visitor sessions view an item less often than returning ones (19.97% against 25.13%), the only segment gap that meets the rules fixed before the analysis, and it holds in both sensitivity checks. The recommendation is an A/B test at `view_item` aimed at new-visitor sessions, after checking that the events it relies on are recorded completely.

---

# Key Findings

| Finding | Supporting Evidence | Business Impact |
|----------|---------------------|-----------------|
| `view_item` loses the most sessions | 283,109 of 360,129 sessions (78.61%) end without viewing an item (`outputs/q2_2_funnel.csv`) | The first test belongs at the product-view step |
| Only the new-visitor gap meets the Analysis Rules | −5.16 points (95% interval −5.53 to −4.79), −20.5% relative; −5.65 and −5.10 points in the sensitivity checks (`outputs/q4_*.csv`) | The test is aimed at new-visitor sessions |
| Device shows no gap; medium gaps are under 10% relative | Organic, referral and cpc at 3.0% to 5.4% relative (`outputs/q4_segment_tests.csv`) | The test need not be split by device or medium |
| Cart and late-January revenue have recording issues | 1,852 purchasing sessions with no cart event in order; 240 of the final week's 343 orders at $0 | Tracking checks come before the test |

---

# Recommendations

| Recommendation | Evidence | Expected Business Value |
|----------------|----------|-------------------------|
| Run an A/B test at `view_item` aimed at new-visitor sessions | The only gap meeting the Analysis Rules, holding in both sensitivity checks | Testing effort goes where the gap is largest; the test measures the gain |
| Check that `view_item`, cart and purchase revenue events are recorded completely before the test | Recording issues found in Phases 1 and 2 | The test measures what it is meant to |
| Size the test from the new-visitor baseline once the minimum worthwhile effect is set | 19.97% of new-visitor sessions view an item | A test large enough to detect the effect the team cares about |

---

# Business Impact

Decision support: the analysis selects the step and the visitor group for the first funnel test, using rules fixed before the data was examined. It does not estimate the conversion gain from a change, because no change was randomised in this data; the recommended A/B test measures that.

---

# Dashboard Summary

| Dashboard | Business Question Answered |
|-----------|----------------------------|
| `DB01 - Where to Test First` (Tableau Public, 1366 × 768) | Which funnel step loses the most sessions, which segment gaps at that step meet the Analysis Rules, and whether the result holds in both sensitivity checks |

---

# Visualizations Included

| Visualization | Purpose |
|--------------|---------|
| Funnel (flow; README chart 1 and dashboard sheet 05) | Where sessions are lost |
| Segment gaps with 95% intervals (deviation, diverging bar; README chart 2 and dashboard sheet 06) | Which gaps meet the rules |
| Sensitivity table (dashboard sheet 07) | Whether the decision holds in each run |
| Four KPI cards (dashboard sheets 01 to 04) | Scale of the sample, the loss and the gap |

All kept charts and worksheets are registered in `docs/charts.md` and pass `tools/check_charts.py`.

---

# Documentation Completed

- [x] README
- [x] Documentation Index
- [x] Project Information
- [x] Data Dictionary
- [x] Cleaning Log
- [x] Assumption Register
- [x] Project Glossary
- [x] Phase Documentation
- [x] Executive Summary
- [x] Presentation Notes

---

# Repository Review

- [x] Folder structure organised
- [x] SQL scripts included
- [x] Python notebooks reproducible
- [x] Dashboard exported
- [x] Output files saved
- [x] Screenshots included (where appropriate)
- [x] Requirements file updated, with exact versions pinned
- [x] Every notebook run from a restarted kernel
- [x] No debug cells or absolute local paths
- [x] Raw data access documented (source, licence, checksum); raw files not committed
- [x] .gitignore verified
- [x] No credentials committed, including in the full Git history

---

# Publication Checklist

- [x] Business questions answered
- [x] Findings supported by evidence
- [x] Recommendations are actionable
- [x] Assumptions documented
- [x] Limitations documented
- [x] Visualizations verified
- [x] Dashboard reviewed, including Chart Integrity (zero baselines, axes, filter scope, no typed figures)
- [x] `tools/check_figures.py` passes on README, project page and executive summary
- [x] Each metric's name matches its definition
- [x] Every external figure has a linked source
- [x] `docs/published_surfaces.md` filled in, each surface checked and dated
- [x] `python3 tools/check_publication.py` passes: no template comments or placeholders left, no local paths, no private notes in the repository
- [x] Executive summary written first; README, dashboard text and presentation built from it
- [x] README finalized
- [x] Documentation complete
- [x] Repository reproducible

---

# Lessons Learned

- Writing the executive summary first gave one source of wording for every deliverable, and `check_figures.py` caught nothing because every figure was copied from it.
- Kept charts belong in their own notebook that reads saved results, with each title's figure read from the data and an assert that the finding still holds; the playbook has no template for this yet (issue #2).
- The house style lived only in Project 8's design record and was missed until checked; it also scrolled on a 13-inch laptop at 1600 × 900, so this dashboard uses 1366 × 768 (issue #2).
- Building the dashboard surfaced Tableau behaviours worth knowing in advance: unions sum across runs unless a single-value filter is enforced, one-part number formats double the sign, and tooltip fields must exist on every marks card they are shown for.

---

# Future Opportunities

- Design and size the recommended A/B test at `view_item` for new-visitor sessions.
- Repeat the funnel and segment analysis on the store's own, unobfuscated GA4 export, if available.
- Analyse retention and revenue against a question of their own, as a separate dashboard.

---

# Project Status

- [x] Completed
- [x] Published
- [ ] Archived
- [ ] Ongoing
- [ ] Future Enhancement Planned

---

# Methods Explained

### Executive summary first

- **Decision:** the executive summary was written and approved before any other reader-facing text; the README findings, dashboard panels, project page and presentation notes reuse its wording and figures.
- **Alternatives considered:** writing each deliverable separately, which lets wording and figures drift apart.
- **How to read the result:** a figure or claim that appears in more than one place has one source; `tools/check_figures.py` confirms each figure exists in `outputs/`.

### Report charts drawn by code

- **Decision:** the two README charts are drawn in `notebooks/05_report_charts.ipynb` from `outputs/q2_2_funnel.csv` and `outputs/q4_segment_tests.csv`; the title figure is read from the data, and an assert stops the notebook if the finding a title states no longer holds.
- **Alternatives considered:** saving charts from the analysis notebooks, or screenshots of the dashboard, which go stale without warning.
- **How to read the result:** re-running notebook 05 redraws both charts from the current results; the dashboard image in `assets/` is a preview only.

### Dashboard design

- **Decision:** one dashboard for the one business question, in the navy-and-gold house style, at 1366 × 768; data from the aggregated `outputs/` CSVs; a single-value Run filter so runs are never summed; the comparison that meets the rules in gold and labelled in bold text.
- **Alternatives considered:** the house style's 1600 × 900, which scrolled on a 13-inch laptop; adding retention and revenue, which answer other questions.
- **How to read the result:** the dashboard shows the same figures as the README and summary; switching the Run filter shows the decision holding in each run.

---

# Exit Checklist

The project is complete only when:

- [x] Business objectives have been addressed.
- [x] Every conclusion is supported by evidence.
- [x] Recommendations are actionable.
- [x] Deliverables are complete.
- [x] Documentation is up to date.
- [x] The repository is reproducible.
- [x] The project is ready for publication or stakeholder delivery.
- [x] Methods Explained filled in for every method, rule or definition used in this phase
- [x] `python3 tools/check_phase.py 5` passes (adds figures in text and the publication check)

---

# Notes

- Charts follow v3.6.8 Chart Selection and the register in `docs/charts.md`; the project's recorded playbook version stays v3.6.4.
- Project page: https://taofeeksalami.com/ga4-ecommerce-funnel-analysis/ (GitHub Pages, published 2026-11-30); repository made public the same day.
- Dashboard: [GA4 Funnel: Where to Test First](https://public.tableau.com/app/profile/taofeek.salami/viz/GA4FunnelWheretoTestFirst/DB01-WheretoTestFirst), published 2026-11-30.
- Playbook gaps found in this phase are logged in `analytics-playbook` issue #2 under `[P10]`.
