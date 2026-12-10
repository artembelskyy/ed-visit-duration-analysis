# Emergency Department Visit Duration Analysis

An end-to-end healthcare data analytics portfolio project using publicly available U.S. Centers for Medicare & Medicaid Services (CMS) hospital data.

**Technologies:** Python, pandas, PostgreSQL, SQL, Jupyter Notebook, Power BI

## Project Roadmap

### Phase 1: Data Pipeline / ETL
- [x] Extract CMS hospital data through APIs
- [x] Handle API pagination and save raw datasets
- [x] Clean and transform hospital performance measures
- [x] Reshape performance data from long to wide format
- [x] Join ED performance measures with hospital characteristics
- [x] Validate the final dataset of 4,658 hospitals

### Phase 2: PostgreSQL / SQL
- [x] Set up PostgreSQL and design the database schema
- [x] Import the processed hospital dataset
- [x] Analyze ED visit duration by hospital volume
- [x] Compare states and hospital ownership types
- [x] Examine hospital quality ratings
- [x] Apply CTEs and window functions

### Phase 3: Python / Exploratory Data Analysis
- [x] Assess missing data and data quality
- [x] Analyze ED visit duration distributions
- [x] Examine hospital volume and visit duration
- [x] Compare geographic and ownership differences
- [x] Evaluate correlations with hospital quality ratings
- [x] Create and document visualizations
- [x] Validate notebook execution
- [x] Optional: Statistical modeling

### Phase 4: Power BI
- [x] Build KPI measures
- [x] Create visualizations
- [x] Develop an interactive dashboard
- [x] Validate dashboard results against Python and SQL

### Phase 5: Portfolio / GitHub
- [x] Document data sources and methodology
- [x] Summarize key findings and limitations
- [x] Add dashboard screenshots
- [x] Finalize README and repository structure
- [x] Publish project on GitHub

## Important Measurement Note

The primary outcome, `median_ed_time_all`, represents the median time patients spent in the emergency department before leaving the visit. It does **not** measure waiting-room time alone.

The project examines associations between hospital characteristics and ED visit duration. Observed relationships should not be interpreted as causal effects.
