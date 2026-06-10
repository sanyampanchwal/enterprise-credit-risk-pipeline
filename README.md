# Enterprise Credit Risk & Early Warning Data Pipeline

**Author:** Sanyam Panchwal

## 📌 Project Overview
This project is an end-to-end modern data stack designed to audit a $184B lending portfolio. The objective was to shift risk detection away from simple internal metrics (like Debt-to-Income) and build an Early Warning System based on external behavioral red flags. 

This repository contains the complete analytical engineering pipeline: from Python data ingestion into Snowflake, to `dbt` dimensional modeling, culminating in a C-Suite Power BI diagnostic dashboard.

### 💾 Data Source
The data utilized for this pipeline is derived from the **Home Credit Default Risk** dataset, representing hundreds of thousands of loan applications alongside millions of rows of external credit bureau history and installment payment logs. 

chunks - $i=1; Get-Content previous_application.csv -ReadCount 1000000 | ForEach-Object { $_ | Out-File "previous_app_part_$i.csv" -Encoding utf8; $i++ }
---

## 🏗️ System Architecture
**Stack:** Python $\rightarrow$ Snowflake $\rightarrow$ dbt $\rightarrow$ Power BI (DAX)

1. **Extraction & Load (EL):** Python scripts chunked and loaded millions of rows of raw application, bureau, and installment ledger data into Snowflake (`CREDIT_RISK_DB.RAW_BRONZE`).
2. **Transformation (dbt):** Executed a 3-layer dbt architecture (Staging $\rightarrow$ Intermediate $\rightarrow$ Marts) to clean, aggregate, and structure the data into a Star Schema (`SILVER_SILVER` schema).
3. **Semantic Model (Power BI):** Built complex DAX measures to calculate portfolio exposure and isolate behavioral cohorts for the final executive dashboard.

---

## ⚙️ The `dbt` Architecture & Data Modeling

The `dbt` project is structured for strict modularity, flattening millions of relational logs into a clean Star Schema optimized for BI compute.

### 1. Staging (`models/staging/`)
The base layer responsible for standardizing data types, handling schema anomalies, and executing initial feature engineering.
* **`stg_application.sql`**: Ingests the core application spine. Handled the infamous `365243` days-employed data trap by nullifying it, calculated `age_years`, and filtered out corrupt demographic rows (`code_gender != 'XNA'`).
* **`stg_bureau.sql`**: Standardized foreign keys (`sk_id_curr` $\rightarrow$ `client_id`) and cast all financial strings to floats to prevent downstream BI math errors.
* **`stg_installments.sql`**: Engineered row-level risk flags immediately upon ingestion, calculating `days_late` and `is_underpaid` by comparing expected vs. actual payment amounts and dates.
* **`stg_previous_application.sql`**: Extracted historical application statuses to flag clients with a history of internal rejections.

### 2. Intermediate (`models/intermediate/`)
This layer handles the heavy compute, flattening one-to-many relationships (millions of ledger rows) into one-to-one client risk profiles using `GROUP BY` and conditional aggregations.
* **`int_bureau_aggregated.sql`**: Flattens external bureau loans into aggregated metrics: `total_bureau_loans`, `active_bureau_loans`, and total overdue debt using `COALESCE` to handle nulls safely.
* **`int_installments_aggregated.sql`**: Rolls up individual payment events to find the maximum days late (`max_days_late`) and total frequency of late/underpaid behavior per client.
* **`int_previous_apps_aggregated.sql`**: Pivots categorical historical statuses into hard numeric counts (`total_previous_approvals`, `total_previous_refusals`).

### 3. Marts / Star Schema (`models/marts/`)
The final presentation layer structured as a Star Schema, tested via `marts_schema.yml` for primary key uniqueness and non-null constraints.
* **`fact_application_risk.sql`**: The central fact table uniting the application staging data with all intermediate aggregations via `LEFT JOIN`. Utilizes `COALESCE` to ensure applicants with no outside history register as `0` instead of `NULL` for accurate DAX calculations.
* **`dim_client.sql`**: Houses demographic dimensions, including engineered `age_bracket` bins for generational risk analysis.
* **`dim_external_risk.sql`**: Converts raw mathematical aggregations into explicit categorical flags for the business layer (e.g., converting `max_days_late > 30` into a `'Chronic Late'` tag).
* **`dim_loan_profile.sql`**: Categorical details regarding the contract type and collateral, including a `$5K` floor grouping for loan annuities.

---

## 📊 Business Intelligence & Core Insights

The final Power BI layer translates the engineered Star Schema into actionable C-Suite insights, utilizing Row-Level constraints and Drill-Through targets for operational auditing.

### Key Analytical Findings
1. **Underwriting Blind Spot:** Automated approvals systematically miss peak default risk in the 21-30% DTI band. 
2. **Product Toxicity:** Cash loans carry nearly double the default risk (8%) compared to revolving credit (4%).
3. **Demographic Loan Sizing is Disciplined:** The "Upsell Trap" hypothesis was disproven; loan sizing drops proportionately with income in the 20-29 age bracket, proving sales reps are not over-leveraging low-income youth.
4. **The Behavioral Risk Cliff:** Default risk compounds exponentially with historical late payments at outside institutions. A highly concentrated "toxic cluster" (14.2% default rate) was isolated among 20-29 year olds with 3-5 historical late payments.

### Dashboard Previews
*(Note: View the `/images` folder for high-resolution captures of the Executive Summary, Unit Economics Matrix, Early Warning System, and Operational Drill-Through pages).*




Get-Content .env | Where-Object { $_ -match '=' } | ForEach-Object {
    $parts = $_.Split('=', 2)
    [Environment]::SetEnvironmentVariable($parts[0].Trim(), $parts[1].Trim())
}
or
.\load_env.ps1