# Chart Register

<!-- One row for every chart kept in the project (Playbook Part IV → Chart Selection):
     - every image saved to outputs/ or reports/;
     - every worksheet in a Tableau workbook, written as  tableau/<workbook> > <worksheet name>.
     Relationship: deviation, correlation, ranking, distribution, change over time, magnitude,
     part-to-whole, spatial, flow, or Table/KPI for a text table or KPI card.
     Chart type: one listed for that relationship in Chart Selection, or give the reason in Note.
     Title: the finding, not the measure ("Defaults doubled after June", not "Default trend").
     tools/check_charts.py checks this file. Exploratory plots that are not saved need no row.
     Delete this comment before the repository goes public. -->

| File | Relationship | Chart type | Title | Note |
|---|---|---|---|---|
| outputs/chart_01_funnel.png | flow | Funnel | 78.61% of sessions end without viewing an item | Horizontal bars from zero, first step at the top; ordered funnel, 1-second tolerance |
| outputs/chart_02_segment_gaps.png | deviation | Diverging bar | Only the new-visitor gap at view_item meets the Analysis Rules | 95% intervals (standard errors clustered by user) as whiskers; the comparison that meets the rules in gold and labelled in text |
| tableau/ga4_funnel_dashboard.twbx > 01 - KPI - Sessions | Table/KPI | KPI card | 360,129 sessions in the sample | Value from `q2_1_kpis.csv` |
| tableau/ga4_funnel_dashboard.twbx > 02 - KPI - No View Item | Table/KPI | KPI card | 78.61% of sessions end without viewing an item | Drop-off at view_item from `q2_2_funnel.csv` |
| tableau/ga4_funnel_dashboard.twbx > 03 - KPI - New vs Returning View Rate | Table/KPI | KPI card | New-visitor sessions view an item at 19.97% against 25.13% for returning | Primary run, `q4_segment_tests.csv` |
| tableau/ga4_funnel_dashboard.twbx > 04 - KPI - Session Conversion | Table/KPI | KPI card | 1.35% of sessions include a purchase | Value from `q2_1_kpis.csv` |
| tableau/ga4_funnel_dashboard.twbx > 05 - Chart - Funnel | flow | Funnel | 78.61% of sessions end without viewing an item | Horizontal bars from zero; axis hidden because every bar is labelled; title figure from a calculated field |
| tableau/ga4_funnel_dashboard.twbx > 06 - Chart - Segment Gaps | deviation | Diverging bar | Only the new-visitor gap at view_item meets the Analysis Rules | 95% intervals (clustered by user) as Gantt whiskers on a synchronised dual axis; Run filter single value; the comparison that meets the rules in gold and labelled in bold |
| tableau/ga4_funnel_dashboard.twbx > 07 - Table - Sensitivity | Table/KPI | Text table | The new-visitor gap meets the rules in every run | One column per run; the rule-meeting row in bold |
