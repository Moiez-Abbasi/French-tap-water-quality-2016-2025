# French-tap-water-quality-2016-2025
Analysis of 2016–2025 French tap water compliance and solving user needs and problems using KNIME, SQL, and Tableau

# French Tap Water Quality Analysis (2016–2025)

An end-to-end data analysis project evaluating a decade of French tap water compliance across **13,411 communes** using **KNIME**, **SQL**, and **Tableau**.

## Key Findings & Methodology
- **Weighted Global Failure Rate:** **39.1%** — calculated by prioritizing sample volume over simple commune counts to avoid skewing results toward small municipalities.
- **Compliance Definition:** A "failed" year is defined by at least one regulatory breach (bacteriological zero-tolerance violation or chemical threshold exceedance).
- **Chronic Streaks:** Defined as **3+ consecutive failed years** for a given commune.
- **Geographic Handling:** Integrated specific code normalization for Corsican departments (**2A / 2B**).

## Project Structure & Workflow
- **KNIME ETL (`Tap_Water_Quality_ETL.knwf`):** Data ingestion, cleaning, date parsing, and database loading.
  - ➡️ **[Download the KNIME Workflow (v1.0 Release)](https://github.com/moizabbasi8/French-tap-water-quality-2016-2025/releases/tag/v1.0)** *(hosted in Releases due to GitHub's 25 MB web upload limit).*
- **SQL (`SQL_Queries.sql`):** Analytical queries for compliance aggregation, weighted failure rates, and multi-year streak detection.
- **Tableau (`Dashboard.twb`):** Interactive visualization of regional trends, failure rates, and chronic non-compliance.
- **Reports & Slides:** `Concise Presentation.pptx`, `Commulative report.pdf`, `phase 2 report delayed.pdf`, and `phase 3 upload.pdf`.

## Data Source
Raw municipal tap water quality records (2016–2025) sourced from **data.gouv.fr** (French Ministry of Health / ARS). Large raw CSVs and the 4.38 GB executed KNIME cache are excluded from the repository.
