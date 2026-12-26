# Chicago Data Analysis Using SQL

![SQL](https://img.shields.io/badge/SQL-MySQL-blue?logo=mysql)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)
![Data](https://img.shields.io/badge/Datasets-3-orange)

An end-to-end data cleaning and SQL analysis project exploring **Crime**, **Public Schools**, and **Socioeconomic Census Indicators** across the City of Chicago using **MySQL Workbench**.

---

## Project Overview

This repository contains the raw and cleaned datasets, the complete set of **16 progressive SQL queries**, the exported query results, and the final analytical report examining the relationship between crime rates, arrest outcomes, school safety, and per capita income across Chicago community areas.

---

## Repository Structure

```text
chicago-sql-analysis/
├── data/
│   ├── raw/
│   │   ├── Chicago_Crime_Data-v2.csv
│   │   ├── Chicago_Public_Schools_-_Progress_Report_Cards__2011-2012-v3.csv
│   │   └── Census_Data_-_Selected_socioeconomic_indicators_in_Chicago__2008___2012-v2.csv
│   └── cleaned/
│       ├── Chicago_Crime_Data_Cleaned.csv
│       ├── Chicago_Public_Schools_Cleaned.csv
│       └── Chicago_Census_Data_Cleaned.csv
├── sql/
│   └── CODES_SQL_1.sql
├── results/
│   └── RESULTAT_1.csv ... RESULTAT_16.csv
├── report/
│   └── chicago_sql_report_en.html
└── README.md
```

---

## Data Cleaning Summary

Before running the analytical queries in MySQL Workbench, all three datasets were audited for duplicates, missing values, placeholder strings, and formatting issues:

| Dataset | Original Shape | Key Issues Found | Cleaning Actions Taken |
| :--- | :--- | :--- | :--- |
| **Crime** | 533 rows × 22 cols | 43 missing values in `WARD` & `COMMUNITY_AREA_NUMBER`; 4 missing coordinates | Trimmed whitespace in headers and values; preserved genuine `NULL` values |
| **Public Schools** | 566 rows × 78 cols | `NDA` placeholders in 40+ columns; 21 headers with trailing/double spaces | Removed extra spaces; replaced `NDA`/`N/A` placeholders with standard nulls |
| **Census** | 78 rows × 9 cols | Summary row for entire city (`CHICAGO`); trailing space in `PER_CAPITA_INCOME` | Dropped the summary row to keep the 77 community areas; trimmed headers |

* **Duplicates:** Zero duplicate rows or duplicate primary IDs were found across all three datasets.

---

## Key Analytical Highlights (MySQL Results)

* **Total Crimes Analyzed:** `353` complete records imported into `chicago_crime_data_cleaned`
* **Total Arrests:** `108` cases (**30.59%** arrest rate)
* **Average School Safety Score:** `50.15`
* **Lowest School Safety Score:** `1.0` in **Washington Park** (Per Capita Income: `$13,785`)
* **Highest Crime Community Area:** **Austin** (`26` crimes, Average Safety Score: `39.63`)
* **Unmatched Crime Records (Question 16):** `0` rows (100% match rate against the census table)

### Top 5 Community Areas by Crime Count (Question 15)

| Community Area | Crime Count | Per Capita Income | Avg. Safety Score |
| :--- | :---: | :---: | :---: |
| Austin | 26 | $15,957 | 39.63 |
| Humboldt park | 14 | $13,781 | 42.75 |
| Englewood | 13 | $11,888 | 34.36 |
| Near North Side | 12 | $88,669 | 61.00 |
| Near West Side | 12 | $44,689 | 49.00 |

---

## Tools & SQL Techniques Used

* **Database Management:** MySQL Workbench
* **SQL Concepts:** `JOIN` (`INNER`, `LEFT`), Common Table Expressions (`WITH` / CTEs), Subqueries, Aggregations (`COUNT`, `AVG`, `SUM`, `MIN`), Conditional Logic (`CASE`), String/Type Cleaning (`TRIM`, `UPPER`, `NULLIF`, `CAST`)

---

## Author

* **Name:** Chabane Mohamed
* **GitHub:** [@chabane-mohamed09](https://github.com/chabane-mohamed09)
