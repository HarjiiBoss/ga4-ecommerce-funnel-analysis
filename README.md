# GA4 E-Commerce Funnel & Retention Analysis

Where the Google Merchandise Store's checkout funnel loses the most sessions in Google's obfuscated GA4 sample, and whether any visitor segment differs at that step, to decide which step to A/B test first and for whom.

Built with the Data Analysis Playbook v3.6.4.

> **Status:** Phase 4 complete (segment tests). Findings will be added when the project is complete.

---

# Business Problem

The store's product team needs to know where in the purchase journey sessions end without a purchase, and whether some groups of visitors drop out at a different rate from others, so that improvement and testing effort goes to the step and the group where it can matter most.

# Business Question

At which step of the session-based checkout funnel does the sample lose the most sessions, and do device category, traffic medium or new versus returning status show gaps at that step that meet the Analysis Rules? The decision each answer leads to is set out in [PROJECT_INFO.md](PROJECT_INFO.md) → Primary Business Question.

---

# Approach

- **Primary metric:** step conversion and sessions lost at each step of the session-based ordered checkout funnel; steps ranked by sessions lost.
- **Segment comparisons:** device category, traffic medium and new versus returning status at the chosen step, under Analysis Rules (minimum segment size, multiple-comparison correction and the gap worth acting on) fixed before any outcome data; see [PROJECT_INFO.md](PROJECT_INFO.md) → Analysis Rules.
- **Secondary metrics:** session conversion rate and weekly cohort retention of new users, with revenue recorded in the sample as context.
- **Stack:** BigQuery SQL, Python (BigQuery client, pandas, statsmodels), Tableau Public.

Full scoping (hypotheses, metric definitions, scope, risks and assumptions): [PROJECT_INFO.md](PROJECT_INFO.md)

---

# Dataset

| Item | Details |
|------|---------|
| Source | BigQuery public dataset `bigquery-public-data.ga4_obfuscated_sample_ecommerce`, published by Google |
| Contents | Obfuscated GA4 event export for the Google Merchandise Store, one table per day, 1 November 2020 to 31 January 2021 (dataset documentation) |
| Licence | No dataset-specific licence is stated in Google's documentation; the documentation page itself is under Creative Commons Attribution 4.0 |
| Size | Recorded in `data/raw/WAREHOUSE_SNAPSHOT.csv` (one row per daily table, with its row count) |

The data stays in BigQuery and is not stored in this repository. Every figure describes the obfuscated sample, not the store's actual performance.

---

# Progress

- [x] Phase 0 — Scoping & Project Setup
- [x] Phase 1 — Data Loading, Cleaning & Exploration
- [x] Phase 2 — Business Analysis
- [x] Phase 3 — Analytical Method Selection
- [x] Phase 4 — Advanced Analytics & Modelling
- [ ] Phase 5 — Reporting, Communication & Publication

---

# Reproducibility

1. Clone the repository and create the environment:
   ```bash
   git clone <repository-url>
   cd ga4-ecommerce-funnel-analysis
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```
2. Copy `.env.example` to `.env`. Set `GCP_PROJECT_ID` to your own Google Cloud project (the BigQuery sandbox is enough) and `BQ_SOURCE_DATASET` to `bigquery-public-data.ga4_obfuscated_sample_ecommerce`.
3. Sign in for the BigQuery client:
   ```bash
   gcloud auth application-default login
   ```
4. Run `notebooks/00_connection_check.ipynb` to check the connection, the cost cap and the source location.
5. Run `notebooks/01_data_loading.ipynb`. Its first run writes `data/raw/WAREHOUSE_SNAPSHOT.csv`; later runs stop if a source table was added, removed or changed size. It then creates the `p10_ga4` dataset (location US) and copies the fields the project uses, unchanged, into `events_raw` and `purchase_items_raw`. The events build scans more than the default 1 GB cap, so it runs with its own 2 GB cap, set in the notebook; every other query keeps 1 GB. In the BigQuery sandbox these tables expire after 60 days and each build uses part of the lifetime storage allowance, so the notebook skips tables that already exist; set `REBUILD = True` in it to build them again.
6. Run `notebooks/02_cleaning_eda.ipynb`: profiling and quality checks on the raw layer, the clean-layer views defined in `sql/01_data_preparation.sql`, the raw-to-clean reconciliation (the notebook stops if any difference is unexplained) and the exploratory analysis.
7. Run `notebooks/03_business_analysis.ipynb`: it creates the `p10_ga4.sessions` view and runs the Phase 2 queries in `sql/02_business_analysis.sql`, saving each result to `outputs/`.
8. Run `notebooks/04_segment_tests.ipynb`: it runs query 4.1 in `sql/04_segment_tests.sql`, tests the 8 segment comparisons and both sensitivity checks, and saves the results to `outputs/`.

Steps for later phases are added as each phase is completed.

---

# Repository Structure

```text
ga4-ecommerce-funnel-analysis/
├── assets/            # Images used in documentation
├── data/
│   ├── raw/           # Provenance notes for the BigQuery source (the data stays in BigQuery)
│   └── processed/     # Local extracts (not committed)
├── docs/              # Phase documents, registers and notes
├── notebooks/         # Jupyter notebooks, run in numbered order
├── outputs/           # Finished charts (chart_*.png) and result tables
├── reports/           # Written reports
├── sql/               # SQL scripts, run in numbered order
├── tableau/           # Dashboard files
├── tools/             # Playbook check tools
├── .env.example       # Template for local configuration
├── PROJECT_INFO.md    # Project charter
├── README.md
└── requirements.txt
```

---

# Documentation

| Document | Purpose |
|----------|---------|
| [PROJECT_INFO.md](PROJECT_INFO.md) | Project charter: question, metrics, analysis rules, scope, risks |
| [docs/phase_00_setup.md](docs/phase_00_setup.md) | Phase 0 record: decisions, setup, issues and exit checklist |
| [docs/phase_01_data_preparation.md](docs/phase_01_data_preparation.md) | Phase 1 record: provenance, profiling, quality checks, cleaning, reconciliation and EDA |
| [docs/phase_02_business_analysis.md](docs/phase_02_business_analysis.md) | Phase 2 record: KPIs, funnels, segments, trend, retention, revenue and findings |
| [docs/phase_03_method_selection.md](docs/phase_03_method_selection.md) | Phase 3 record: method, comparison family, sensitivity checks and validation plan |
| [docs/phase_04_advanced_analysis.md](docs/phase_04_advanced_analysis.md) | Phase 4 record: segment tests, validation, sensitivity checks, findings and recommendations |
| [docs/charts.md](docs/charts.md) | Register of kept charts, with the relationship each shows (Chart Selection) |
| [docs/data_dictionary.md](docs/data_dictionary.md) | Definition of every column |
| [docs/cleaning_log.md](docs/cleaning_log.md) | Every change between the raw and clean data |
| [docs/project_glossary.md](docs/project_glossary.md) | Terms used in the project |
| [docs/assumption_register.md](docs/assumption_register.md) | Assumptions and their validation status |
| [docs/security_notes.md](docs/security_notes.md) | Security checks and data handling |
| [docs/documentation_index.md](docs/documentation_index.md) | Index of all project documents |
| [docs/published_surfaces.md](docs/published_surfaces.md) | Every place the findings appear outside this repository |

---

# License

The code and documentation in this repository are released under the MIT License. The data is not part of this repository: it is published by Google in the BigQuery public datasets programme, and Google's documentation states no dataset-specific licence.