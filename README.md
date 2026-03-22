# CRM Survival Analysis Exam

Graduate-level exam applying survival analysis and CRM analytics techniques in R across two datasets — a telecom customer churn dataset and an e-commerce transaction dataset. Covers statistical testing, logistic regression, Kaplan-Meier survival curves, Cox proportional hazards modeling, RMST analysis, and market basket association rule mining.

---

## Skills Demonstrated

- **Survival Analysis** — Kaplan-Meier estimators, log-rank tests, and survival curve comparison stratified by gender and contract type
- **Cox Proportional Hazards Model** — Multi-variable survival regression with concordance evaluation
- **RMST Analysis** — Restricted Mean Survival Time calculations across contract type segments (tau = 30 months)
- **Statistical Testing** — ANOVA (TotalCharges by contract type), t-tests (MonthlyCharges by gender), logistic regression for churn prediction
- **Market Basket Analysis** — Apriori association rule mining on 25,900 e-commerce transactions; network visualization of product associations
- **Data Visualization** — Survival curves, boxplots, bar charts, and association rule network plots using `ggplot2` and `survminer`
- **R Programming** — Reproducible analysis in both `.R` script and R Markdown formats

---

## Repository Contents

| File | Description |
|------|-------------|
| `code/survival_analysis_exam.R` | Primary R script — complete exam analysis across both datasets |
| `code/survival_analysis_exam.Rmd` | R Markdown version of the final exam submission |
| `code/survival_analysis_draft_v1.Rmd` | Early draft focusing on core statistical methods |
| `code/survival_analysis_draft_v2.Rmd` | Expanded draft with full analysis pipeline |
| `code/survival_analysis_draft_v3.Rmd` | Refined draft with improved error handling for RMST calculations |
| `visuals/kaplan_meier_overall.png` | Kaplan-Meier survival curve — overall customer retention |
| `visuals/kaplan_meier_by_gender.png` | Survival curves stratified by gender |
| `visuals/total_charges_by_contract.png` | Boxplot — TotalCharges by contract type (ANOVA result) |
| `visuals/monthly_charges_by_gender.png` | Boxplot — MonthlyCharges by gender (t-test result) |
| `visuals/top_products_bar_chart.png` | Bar chart — top 20 most purchased products (market basket dataset) |
| `visuals/final_summary_plot.png` | Final summary visualization |

---

## Repository Structure

```text
crm-survival-analysis-exam/
├── README.md
├── code/
│   ├── survival_analysis_exam.R
│   ├── survival_analysis_exam.Rmd
│   ├── survival_analysis_draft_v1.Rmd
│   ├── survival_analysis_draft_v2.Rmd
│   └── survival_analysis_draft_v3.Rmd
└── visuals/
    ├── kaplan_meier_overall.png
    ├── kaplan_meier_by_gender.png
    ├── total_charges_by_contract.png
    ├── monthly_charges_by_gender.png
    ├── top_products_bar_chart.png
    └── final_summary_plot.png
```

---

## Analysis Summary

### Dataset 1 — Telecom Customer Churn (~4,925 customers)
- **Q1:** ANOVA — significant difference in TotalCharges across contract types (F = 696.4, p < 0.001)
- **Q2:** t-test — significant difference in MonthlyCharges by gender (p = 0.034)
- **Q3:** Logistic regression predicting churn using tenure, charges, contract type, and internet service
- **Q4:** Kaplan-Meier survival curves overall and by gender; Cox PH model (concordance = 0.625); RMST by contract type
- **Q5:** Identified 300 high-value customers in the top 10% for both TotalCharges and MonthlyCharges

### Dataset 2 — E-Commerce Transactions (25,900 transactions, 4,070 unique items)
- Apriori association rule mining (support = 0.005, confidence = 0.8)
- Top 20 rules by lift (range 106–112) with confidence near 1.0
- Network visualization of product association rules

---

## Tools & Technologies

`R` `R Markdown` `survival` `survminer` `ggplot2` `tidyverse` `arules` `arulesViz` `Logistic Regression` `Cox PH Model` `Market Basket Analysis`

---

## About This Repository

This repository is part of a broader data and analytics portfolio. The work here reflects applied skills in statistical modeling and customer analytics directly relevant to roles in:

- Data Science
- Customer Analytics
- Marketing Analytics
- Data Analysis
- Business Intelligence Engineering
