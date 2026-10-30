# Phase 3 — Analytical Method Selection

> This document records the analytical reasoning used to determine whether advanced analytical methods are required after completing **Phase 2 — Business Analysis**.
>
> The purpose of this phase is **not to build models**, but to ensure that any analytical method selected is appropriate for the business question, supported by the available evidence, and justified according to the principles of the Data Analysis Playbook.
>
> Always select the **simplest method capable of answering the business question**.

---

# Phase Overview

| Field | Value |
|--------|-------|
| Project | GA4 E-Commerce Funnel & Retention Analysis |
| Repository | ga4-ecommerce-funnel-analysis |
| Phase | Phase 3 — Analytical Method Selection |
| Status | Not Started |
| Started | |
| Completed | |
| Analyst | Taofeek Salami |
| Last Updated | 2026-10-30 |

---

# Phase Objective

Describe why this phase is necessary.

What remaining business question requires further analytical investigation?

---

# Business Question

To be defined in Phase 0

---

# Remaining Analytical Questions

List the questions that could not be answered through descriptive or diagnostic analysis.

-

-

-

---

# Decision to Proceed

Why is Phase 4 required?

Describe why descriptive analysis alone is insufficient.

---

# Method Selection Framework

Select the business question category.

| Business Question | Selected |
|-------------------|:--------:|
| What happened? (Descriptive) | ☐ |
| Where is the problem? (Diagnostic) | ☐ |
| Is the difference meaningful? (Statistical Inference) | ☐ |
| What is likely to happen? (Predictive Modelling) | ☐ |
| When will it happen? (Forecasting / Survival Analysis) | ☐ |
| Did the intervention work? (Experimentation / Causal Analysis) | ☐ |
| What happens under uncertainty? (Scenario Analysis / Monte Carlo Simulation) | ☐ |

---

# Selected Analytical Method

| Item | Description |
|------|-------------|
| Method | |
| Reason for Selection | |
| Expected Output | |
| Business Decision Supported | |

---

# Alternative Methods Considered

Document alternative approaches and explain why they were not selected.

| Method | Reason Not Selected |
|--------|----------------------|
| | |

---

# Evidence Required

What evidence is required for this method to produce trustworthy results?

Examples may include:

- Sufficient sample size
- Historical outcome data
- Independent observations
- Balanced target variable
- Time-series continuity
- Experimental groups

-

-

-

---

# Assumptions

Document the assumptions introduced by the selected method.

| Assumption | Reason | Potential Impact |
|------------|--------|------------------|
| | | |

---

# Validation Plan

Describe how the selected method will be validated before interpretation.

| Validation Activity | Purpose |
|---------------------|---------|
| | |

Examples include:

- Hold-out evaluation
- Cross-validation
- Assumption testing
- Residual diagnostics
- Back-testing
- Balance checks
- KPI reconciliation

---

# Expected Deliverables

Identify the outputs expected from Phase 3.

- Statistical results
- Predictive model
- Forecast
- Risk score
- Feature importance
- Model evaluation metrics
- Business interpretation
- Recommendations

---

# Risks & Limitations

Identify risks associated with the selected analytical approach.

Examples include:

- Small sample size
- Data leakage
- Missing predictors
- Class imbalance
- Violated statistical assumptions
- Limited historical data

-

-

-

---

# Decision Summary

Summarize the rationale for the selected method.

Explain why this method is appropriate, what business question it answers, and why simpler approaches are insufficient.

---

# Phase Deliverables

- [ ] Remaining analytical questions identified
- [ ] Business question classified
- [ ] Analytical method selected
- [ ] Method justification documented
- [ ] Assumptions recorded
- [ ] Validation plan prepared
- [ ] Risks and limitations documented

---

# Methods Explained

<!-- The reasoning behind this phase's choices, written for a reviewer such as a hiring manager or a client's analyst (Playbook Part V → Reasoning in the Project Files). One block per method, rule or definition; state each point once, plainly. This is a decision record, not a tutorial: background on how a method works belongs in financial-model-foundation. Delete the example block if the phase used none. -->

### [Method, rule or definition]

- **Decision:** what was used, with its settings
- **Alternatives considered:** and why they were not used
- **How to read the result:** what the output means for the business question, and its limits

---

# Exit Checklist

Proceed only when:

- [ ] The business question clearly requires advanced analysis.
- [ ] The selected method is the simplest appropriate approach.
- [ ] Method selection has been justified.
- [ ] Assumptions have been documented.
- [ ] A validation strategy has been defined.
- [ ] Expected outputs align with the business decision.
- [ ] Methods Explained filled in for every method, rule or definition used in this phase
- [ ] `python3 tools/check_phase.py 3` passes (includes every notebook run from a fresh kernel)

---

# Notes

Use this section to document stakeholder discussions, methodological decisions, references to the Financial Model Foundation, or any considerations that may influence the analytical approach in Phase 4.
