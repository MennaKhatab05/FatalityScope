
# FatalityScope | Road Safety Analytics

### Turning Traffic Fatality Data into Actionable Insights

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Tableau](https://img.shields.io/badge/Tableau-E97627?style=for-the-badge&logo=tableau&logoColor=white)

---

## Project Overview

**FatalityScope** is an end-to-end data analytics and business intelligence project developed as part of the Digital Egypt Pioneers Initiative (DEPI).

The project analyzes the 2024 Fatality Analysis Reporting System (FARS) dataset to explore fatal traffic crashes across the United States, identify contributing factors, and transform complex data into meaningful and interactive visual insights.

## Project Objectives

- Analyze the geographical distribution of fatal traffic crashes.
- Identify temporal patterns across months, days, and hours.
- Explore environmental conditions and contributing crash factors.
- Analyze vehicle characteristics and driver-related factors.
- Investigate crash severity and fatalities.
- Support data-driven road safety decisions through interactive dashboards.

## Dataset

The project uses the **FARS 2024** dataset provided by the National Highway Traffic Safety Administration (NHTSA).

The data includes information about:

- Accidents and fatalities
- Vehicles and persons involved
- Crash factors and events
- Vehicle factors and events
- Driver-related characteristics
- Environmental and road conditions

The datasets are organized into three stages:

1. Raw Data
2. Cleaned Data
3. SQL Exported Data

[Download Project Datasets](https://drive.google.com/drive/folders/1aPbMkdrZo7K6lQuUQwGTnme7jKyqAdRY?usp=sharing)

[Dataset Details and Official Source](./01_Dataset/README.md)

## Project Workflow

```mermaid
flowchart LR
    A[Raw FARS Data] --> B[Python Cleaning and EDA]
    B --> C[SQL Analysis]
    C --> D[Data Modeling]
    D --> E[Power BI]
    D --> F[Tableau]
    E --> G[Insights and Reporting]
    F --> G
```

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Data cleaning, preprocessing, and exploratory data analysis |
| Pandas | Data manipulation and transformation |
| NumPy | Numerical operations |
| Matplotlib and Seaborn | Exploratory data visualization |
| SQL | Data integration, querying, and analytical processing |
| Power BI | Data modeling, DAX measures, and interactive dashboards |
| Tableau | Visual analytics and interactive dashboards |

## Project Implementation

### 1. Python — Data Cleaning and EDA

- Data inspection and quality assessment.
- Handling missing and inconsistent values.
- Data preprocessing and transformation.
- Exploratory data analysis.
- Preparing datasets for further analysis.

[Explore Python Notebook](./02_Python)

### 2. SQL — Data Analysis

- Integrating related datasets.
- Joining and querying multiple tables.
- Calculating analytical metrics.
- Investigating crash patterns and contributing factors.
- Preparing data for business intelligence dashboards.

[Explore SQL Scripts](./03_SQL)

### 3. Power BI — Business Intelligence

- Relational data modeling.
- DAX measures and analytical KPIs.
- Interactive filters and slicers.
- Geographical and temporal analysis.
- Crash factor and vehicle analysis.
- Interactive visualizations and report navigation.

[Explore Power BI Project](./04_PowerBI)

### 4. Tableau — Visual Analytics

- Interactive analytical dashboards.
- Visual exploration of fatal crash patterns.
- Comparative analysis across different dimensions.
- Data storytelling and insight communication.

[Explore Tableau Project](./05_Tableau)

---

## Dashboard Previews

### Power BI

![Power BI Dashboard](./08_Screenshots/PowerBI/Screenshot%202026-12-14%20171014.png)

[View All Power BI Dashboards](./08_Screenshots/PowerBI)

### Tableau

![Tableau Dashboard](./08_Screenshots/Tableau/WhatsApp%20Image%202026-12-14%20at%205.18.52%20PM.jpeg)

[View All Tableau Dashboards](./08_Screenshots/Tableau)

---

## Analytical Focus

The project provides insights into:

- States with higher recorded fatal crash counts.
- Monthly, daily, and hourly crash patterns.
- Weather and environmental conditions.
- Contributing crash and vehicle factors.
- Vehicle involvement and fatality patterns.
- Differences in crash characteristics across analytical dimensions.

These insights can support road safety awareness, targeted investigations, and evidence-based decision-making.

**Scope:** FARS covers fatal traffic crashes. The findings should not be interpreted as representing all traffic accidents or exposure-adjusted crash risk.

## Project Infographic

![FatalityScope Infographic](./9_Infographic/DEPI_Final_Infographic.png)

---

## Repository Structure

```text
FatalityScope/
├── 01_Dataset/
├── 02_Python/
├── 03_SQL/
├── 04_PowerBI/
├── 05_Tableau/
├── 06_Documentation/
├── 07_Presentation/
├── 08_Screenshots/
│   ├── PowerBI/
│   └── Tableau/
├── 9_Infographic/
└── README.md
```

## Project Deliverables

| Deliverable | Access |
|---|---|
| Dataset | [Download](./01_Dataset) |
| Python Notebook | [View](./02_Python) |
| SQL Scripts | [View](./03_SQL) |
| Power BI Project | [View](./04_PowerBI) |
| Tableau Project | [View](./05_Tableau) |
| Project Documentation | [View](./06_Documentation) |
| Final Presentation | [View](./07_Presentation) |
| Dashboard Screenshots | [View](./08_Screenshots) |
| Project Infographic | [View](./9_Infographic) |

## Getting Started

1. Clone or download this repository.
2. Download the datasets using the provided Google Drive link.
3. Open the Python notebook and update local dataset paths if necessary.
4. Configure the database and execute the SQL scripts.
5. Open the Power BI and Tableau project files.
6. Update data source connections if required.

## Acknowledgments

- Digital Egypt Pioneers Initiative (DEPI)
- National Highway Traffic Safety Administration (NHTSA)
- FatalityScope Project Team

---

**FatalityScope — From Data to Safer Roads.**
