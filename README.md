# Emergency Department Visit Duration Analysis

Hello and welcome to my real-world data analysis project. It was a multi-week delight of a journey to make it, and I've learned a ton along the way. I'm very grateful and excited to share the full process and the results. Let's get into it.

How do emergency department visit durations in the US vary by patient volume, ownership, location, and hospital rating?

To answer this question, I pulled some publicly available data directly from the Centers for Medicare & Medicaid Services (CMS) through the CMS Provider Data Catalog API. I cleaned and standardized the data and combined it into a hospital-level dataset to explore in Python, query in PostgreSQL, and visualize in an interactive Power BI dashboard (links included). This project covers **4,658 hospitals**, with the overall ED visit duration reported for **4,052 hospitals (87.0%)**.

> **[Read the full publication notebook →](publication/ED%20Visit%20Duration%20Analysis%20Publication.ipynb)**
>
> Follow the complete analysis, from data collection and cleaning to Python exploration, SQL results, and the Power BI dashboard.

**Tools:** Python, pandas, Matplotlib, Jupyter Notebook, PostgreSQL, SQL, Power Query, DAX, Power BI

## Explore the Project via These Links

- [Download the Power BI report](powerbi/ED_Visit_Duration_Analysis.pbix) to explore the saved dashboard in Power BI Desktop.
- [Browse the Power BI project](powerbi/ED_Visit_Duration_Analysis.pbip), [report definitions](powerbi/ED_Visit_Duration_Analysis.Report/), and [semantic model](powerbi/ED_Visit_Duration_Analysis.SemanticModel/).
- [Read the annotated Python scripts](src/) and [SQL queries](sql/).
- [View the data dictionary](data/raw/ed_data_dictionary.csv).

## Dashboard

![Emergency Department Visit Overview with hospital counts and ED duration comparisons, as well as state, ownership, and volume filters.](assets/ed_dashboard.png)

The dashboard shows **163 minutes** as the rounded mean of reported hospital median ED visit durations. Its slicers support exploring state, ownership, and ED volume together.

## Main Findings

- **ED volume:** Mean hospital median duration rises from **131.2 minutes** in low-volume hospitals to **202.5 minutes** in very-high-volume hospitals, a difference of **71.3 minutes**.
- **Geography:** Comparing low- and very-high-volume hospitals, the difference is **67.4 minutes in California**, **19.9 in Florida**, and **51.1 in Texas**. In New York, the high-volume group averages **240.5 minutes**, compared with **232.5 minutes** for the very-high-volume group.
- **Ownership:** Private nonprofit hospitals have longer mean hospital median durations than proprietary hospitals in three of four volume categories. In the very-high-volume category, the difference is **60.3 minutes**.
- **Ratings:** Among **2,966 hospitals** with both values available, ED duration and overall hospital rating have a Pearson correlation of approximately **−0.044**, indicating little linear association.

These findings describe associations. The group comparisons do not adjust for differences in patient complexity, services, or other hospital characteristics.

## Data Sources and Reporting Periods

| CMS dataset | Contribution |
|---|---|
| [Timely and Effective Care — Hospital](https://data.cms.gov/provider-data/dataset/yv7e-xc69) | ED volume, hospital-reported median visit durations, and the percentage of patients who left before being seen |
| [Hospital General Information](https://data.cms.gov/provider-data/dataset/xubh-q36u) | Hospital type, ownership, emergency services availability, and overall rating |

The retained raw data records these reporting periods:

| Measures | Period |
|---|---|
| OP_18a–OP_18d, ED visit durations | October 1, 2024–September 30, 2025 |
| EDV, ED volume; OP_22, left before being seen | January 1–December 31, 2024 |

Each ED measure covers 12 months, with different reporting windows. Overall hospital ratings combine measures with separate reporting periods.

Measure definitions are documented in the [CMS Hospital Data Dictionary](https://data.cms.gov/provider-data/sites/default/files/data_dictionaries/hospital/HOSPITAL_Data_Dictionary.pdf). CMS updates its published files over time; the saved CSVs define the snapshot used in this analysis.

## Workflow

1. **Download:** Inspect CMS API responses and retrieve records in batches using limit and offset parameters.
2. **Prepare:** Select six ED measures, standardize missing scores, check hospital–measure pairs, pivot to one row per hospital, and join hospital characteristics.
3. **Explore:** Examine missingness, distributions, potential outliers, and comparisons by volume, geography, ownership, and rating.
4. **Query:** Use grouping, CASE expressions, joins, CTEs, and window functions in PostgreSQL.
5. **Present:** Build the Power BI dashboard with numeric measures, formatted cards, and filters.

## Repository Structure

```text
assets/          Dashboard image used in this README
data/raw/        Saved CMS downloads and data dictionary
data/processed/  Prepared hospital-level dataset
notebooks/       Original exploratory analysis notebook
publication/     Publication notebook
powerbi/         PBIX report and PBIP source folders
sql/             Annotated analysis queries
src/             Download and cleaning scripts
requirements.txt
```

## Reproduce the Analysis

### Python and Notebook

This project uses Python 3.14. From the repository root, create an environment and install the recorded dependencies:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python -m jupyter lab
```

Open `publication/ED Visit Duration Analysis Publication.ipynb`. To reproduce the reported Python results using the retained data snapshot, run the **Exploratory Data Analysis** section in order, starting with its imports and CSV-loading cells. That section reads the prepared CSV directly.

The download cells retrieve CMS data again, and the export cells write to their specified CSV paths. A fresh CMS release may differ from the saved snapshot and produce different results. Use separate output files if refreshing the data while retaining the published snapshot.

The standalone scripts in `src/` use paths relative to the repository root. The notebooks use paths relative to their own folder.

### PostgreSQL

The SQL analyses use database `ed_wait_time_analysis` and table `public.ed_merged_hospital_metrics`. With PostgreSQL running and the command-line tools available, run these commands from the repository root to create a fresh database and import the saved CSV:

```bash
createdb ed_wait_time_analysis
psql -X -v ON_ERROR_STOP=1 -d ed_wait_time_analysis -f sql/00_create_and_import.sql
```

`createdb` creates the database. The setup script creates the hospital table and uses psql's `\copy` command to load the CSV from your computer. Table creation and import run in one transaction, so a failed load rolls back the new table. An existing table causes the script to stop before importing records. If the analysis database and table are already populated, proceed to the queries.

The saved snapshot imports **4,658 hospitals**, with **4,052** reported overall ED durations and an average of **162.8 minutes** to one decimal place. Text types preserve leading zeros in hospital IDs and ZIP codes.

Run a query from the repository root:

```bash
psql -X -v ON_ERROR_STOP=1 -d ed_wait_time_analysis -f sql/02_ed_volume_vs_wait_times_comparison.sql
```

The ownership query casts the average to `NUMERIC` before rounding so PostgreSQL's `MOD()` function can calculate the remaining minutes. The notebook and SQL file use the same expression.

### Power BI

Open `powerbi/ED_Visit_Duration_Analysis.pbix` in Power BI Desktop to explore the saved report. To inspect the project source, open the PBIP while keeping its companion Report and SemanticModel folders beside it.

The project uses PostgreSQL import mode. Refresh requires a server connection and credentials for your environment, with the source pointing to `public.ed_merged_hospital_metrics` in `ed_wait_time_analysis`. The model keeps its existing display name, `public hospitals`, for its DAX references.

## Interpretation and Limitations

- Duration values are hospital-level medians. Averaging them gives each reporting hospital equal weight.
- ED visit duration covers the visit from arrival to departure; it is broader than waiting-room time.
- Missing measurements change the hospital counts available for each comparison.
- Reporting windows differ across measures.
- Hospital ratings are ordinal. Pearson correlation summarizes the linear association with their numeric encoding.
- The exploratory state ranking uses at least 30 reporting hospitals per group. The dashboard includes all available state and territory groups.
- Potential outliers are flagged for inspection and retained.
- State and ownership comparisons are descriptive and do not establish causation.

## Acknowledgment

Data was provided by the U.S. Centers for Medicare & Medicaid Services. This independent portfolio project is not affiliated with CMS.
