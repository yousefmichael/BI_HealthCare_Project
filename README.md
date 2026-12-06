# Healthcare IoT Monitoring & Analytics — BI & Predictive Analytics Project

An end-to-end Business Intelligence and Predictive Analytics pipeline for hospital IoT patient vital-sign monitoring and medical device reliability:

```text
Raw Data (4 CSV + 2 JSONL) ─► SSIS ETL (Package.dtsx) ─► SQL Server 2022 Galaxy Warehouse (HealthcareIoT) ─► Power BI Dashboards & Python ML
```

## Repository Structure

| Folder | Contents | Description |
|---|---|---|
| [`data/`](data/) | 4 CSV + 2 JSONL files | Unmodified raw source datasets (`135,015` total records, `3,527` injected DQ defects). |
| [`SSIS/`](SSIS/) | `Integration Services Project1.sln`, `Package.dtsx`, `HealthcareIot_ETL.dtproj` | Native 4-stage SSIS ETL package (30 executables, 37 precedence constraints) with C# JSONL parsing, 3-outcome DQ policy, and automated reconciliation. |
| [`SQL/`](SQL/) | `01_create_staging_dq_warehouse.sql`, `02_verification_queries.sql`, `HealthcareIoT_compressed.bak` | SQL Server 2022 database DDL, verification queries, and full compressed backup (4 schemas, 24 tables, Galaxy Schema warehouse). |
| [`PowerBI/`](PowerBI/) | `BiProject_updated_v2.pbix` | Interactive 2-page Power BI report (**Clinical Alerts** & **Devices**) with 20 centralized DAX measures and cross-page synced slicers. |
| [`ML/`](ML/) | `Healthcare_IoT_ML_Implementation.ipynb`, `ML_Clinical_Alert_Predictions.csv`, `ML_Device_Failure_Predictions.csv` | Executed Jupyter Notebook connected directly to SQL Server with 2 Binary Classification tasks (**Cuffless Wearable Clinical Alerts** & **Device Failure Prediction**). |
| [`Docs/`](Docs/) | `Healthcare_IoT_Final_Project_Report.pdf` | Complete consolidated Final Project Report covering all project components. |

## Quick Start
1. **Restore SQL Server Database:** Restore `SQL/HealthcareIoT_compressed.bak` in SSMS on SQL Server 2022 (`localhost` → `HealthcareIoT`), then run `SQL/02_verification_queries.sql` to verify `100% RECONCILED` counts (`0` orphan FKs, `0` duplicate keys).
2. **Inspect SSIS ETL:** Open `SSIS/Integration Services Project1.sln` in Visual Studio 2022 with SSIS Projects extension and review `Package.dtsx`.
3. **Open Power BI Report:** Open `PowerBI/BiProject_updated_v2.pbix` in Power BI Desktop.
4. **Review Machine Learning:** Open `ML/Healthcare_IoT_ML_Implementation.ipynb` in Jupyter / VS Code (all outputs and charts are pre-executed and embedded).
