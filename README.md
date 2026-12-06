# Healthcare IoT Monitoring & Analytics — BI & Predictive Analytics Project

An end-to-end Business Intelligence and Predictive Analytics pipeline for hospital IoT patient vital-sign monitoring and medical device reliability:

```text
Raw Data (4 CSV + 2 JSONL) ─► SSIS ETL (Package.dtsx) ─► SQL Server 2022 Galaxy Warehouse (HealthcareIoT) ─► Power BI Dashboards & Early-Warning ML
```

## Repository Structure

| Folder | Contents | Description |
|---|---|---|
| [`data/`](data/) | 4 CSV + 2 JSONL files | Unmodified raw source datasets (`135,015` total records, `3,527` injected DQ defects). |
| [`SSIS/`](SSIS/) | `Integration Services Project1.sln`, `Package.dtsx`, `HealthcareIot_ETL.dtproj` | Native 4-stage SSIS ETL package (30 executables, 37 precedence constraints) with C# JSONL parsing, 3-outcome DQ policy, and automated reconciliation. |
| [`SQL/`](SQL/) | `01_create_staging_dq_warehouse.sql`, `02_verification_queries.sql`, `HealthcareIoT_compressed.bak` | SQL Server 2022 database DDL, verification queries, and full compressed backup (4 schemas, 24 tables, Galaxy Schema warehouse). |
| [`PowerBI/`](PowerBI/) | `BiProject_updated_v2.pbix` | Interactive 2-page Power BI report (**Clinical Alerts** & **Devices**) with 20 centralized DAX measures and cross-page synced slicers. |
| [`ML/`](ML/) | `knn.joblib`, `knn_test.csv`, `logistic_regression_test.csv`, `decision_tree_test.csv` | Early-Warning 12-hour deterioration ML component (`deterioration_in_next_12h`) comparing **KNN (`k = 25`, selected, threshold `0.36`)**, **Logistic Regression**, and **Decision Tree** on `16,797` held-out test readings (`306` patients). |
| [`Docs/`](Docs/) | `Healthcare_IoT_Final_Project_Report.pdf` | Complete consolidated Final Project Report covering all project components. |

## Early-Warning Machine Learning Summary (Held-Out Test Set)

- **Target:** `deterioration_in_next_12h` (whether a patient will have at least one warning-level vital-sign reading in the next 12 hours), trained on 6 vital signs only with a leak-free patient-level split (60% / 20% / 20%, `1,527` patients, `86,666` labeled rows).
- **Selected Model (`ML/knn.joblib`):** **KNN (`k = 25`, validation threshold `0.36`)** — **95.0%** Accuracy, **84.1%** Precision, **71.2%** Recall (`1,428 / 2,006` deteriorations caught), **0.771** F1-Score, **0.912** ROC-AUC, **0.802** PR-AUC.

## Quick Start
1. **Restore SQL Server Database:** Restore `SQL/HealthcareIoT_compressed.bak` in SSMS on SQL Server 2022 (`localhost` → `HealthcareIoT`), then run `SQL/02_verification_queries.sql` to verify `100% RECONCILED` counts (`0` orphan FKs, `0` duplicate keys).
2. **Inspect SSIS ETL:** Open `SSIS/Integration Services Project1.sln` in Visual Studio 2022 with SSIS Projects extension and review `Package.dtsx`.
3. **Open Power BI Report:** Open `PowerBI/BiProject_updated_v2.pbix` in Power BI Desktop.
4. **Use the Early-Warning ML Model & Predictions:** Load `ML/knn.joblib` with `joblib.load("ML/knn.joblib")` (uses `bundle["pipeline"].predict_proba(df[bundle["features"]])[:, 1] >= bundle["threshold_validation_selected"]`) or inspect the held-out test predictions in `ML/knn_test.csv`, `ML/logistic_regression_test.csv`, and `ML/decision_tree_test.csv`.
