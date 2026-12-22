# Security Notes

---

# Data Classification

| Dataset | Classification | Notes |
|----------|----------------|-------|
| `bigquery-public-data.ga4_obfuscated_sample_ecommerce` | Public | Obfuscated by Google before publication; the data stays in BigQuery and only the schema (`outputs/ga4_columns.csv`) is stored in the repository |

---

# Sensitive Information Review

- [x] No passwords committed
- [x] No API keys committed
- [x] No database credentials committed: the BigQuery client uses Application Default Credentials, and no key file exists in the project
- [x] No access tokens committed
- [x] No confidential client data committed: the project uses a public dataset only
- [x] Personally identifiable information (PII) reviewed: `user_pseudo_id` is a pseudonymous browser or device identifier, and no row-level data is stored in the repository
- [x] Dataset anonymized where required: obfuscated by the publisher

---

# Environment Configuration

- [x] `.env` file created (if required)
- [x] `.env` included in `.gitignore`
- [x] Secrets loaded securely: `.env` holds only the project ID, source dataset and cost cap; sign-in is through gcloud
- [x] Local environment tested (`notebooks/00_connection_check.ipynb`)

---

# Repository Security

- [x] `.gitignore` verified
- [x] Raw data excluded where appropriate: the data stays in BigQuery, and `data/` is ignored apart from the provenance files in `data/raw/`
- [x] Processed data reviewed before commit: `data/processed/` holds no committed data; only aggregated results are saved, in `outputs/`
- [x] Large files handled appropriately: pre-commit blocks files over 5 MB
- [x] License requirements reviewed

---

# Data Usage & Licensing

| Dataset | License / Usage Terms | Compliant |
|----------|-----------------------|-----------|
| `bigquery-public-data.ga4_obfuscated_sample_ecommerce` | Published by Google in the BigQuery public datasets programme; no dataset-specific licence is stated in Google's documentation, and the documentation page is under Creative Commons Attribution 4.0 | Yes, used for analysis with the source named; no data is redistributed |

---

# Security Risks

| Risk | Potential Impact | Mitigation | Status |
|------|------------------|------------|--------|
| A service-account key file is committed | Anyone with the file can use the GCP project | No key file is used (Application Default Credentials); key and credential file patterns are in `.gitignore`; the private-key hook runs on every commit | Mitigated |
| Row-level event data is exported into the repository | Data is redistributed beyond its published form | Only aggregated results go to `outputs/`; `data/` folders are ignored | Mitigated |
| The GCP project is shared with Project 9 | Tables from the two projects are mixed up | Project 10 tables are kept in their own dataset, `p10_ga4` | Mitigated |

---

# Final Security Checklist

- [x] Repository safe for publication: full-history scan for keys, tokens and passwords found none (22 December 2026)
- [x] No sensitive files tracked by Git: no `.env`, key or data file in any commit
- [x] Documentation reviewed
- [x] Dataset permissions confirmed: public dataset, used for analysis with the source named
- [x] Project ready for public release