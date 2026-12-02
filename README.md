# Myna Data Analyst Intern Assignment

## 1. Project Overview

This project analyses a synthetic dataset containing registered users, platform events, and chatbot interactions. The objective is to assess data quality, perform SQL-based analysis, identify user engagement patterns, and develop actionable insights.

## 2. Tools and Technologies

- **Microsoft Excel:** Data inspection and cleaning
- **Python (Pandas):** Data preparation and validation
- **PostgreSQL:** Data storage, querying, and analysis
- **pgAdmin:** Database management and SQL execution
- **Power BI:** Dashboard development

## 3. Project Structure

```text
MYNA_DATA_ANALYST_ASSIGNMENT/
│
├── 01_Raw_Data/
│   └── Original dataset
│
├── 02_Cleaned_Data/
│   └── Cleaned workbook and CSV files
│
├── 03_SQL/
│   └── myna_analysis.sql
│
├── 04_PowerBI/
│   └── Dashboard files and exports
│
├── 05_Insights_Report/
│   └── Task_E_Insight_Note
│
├── 06_Final_Submission/
│   ├── Task_A_B_Data_Quality_Report.md
│   └── Task_F_Learning_Agility.md
│
└── README.md
```

## 4. Database and SQL Analysis

**Database:** `myna_analytics`  
**SQL Dialect:** PostgreSQL

Three main tables were created:

- `users` – Registered user information.
- `events` – User activity and platform events.
- `chatbot_interactions` – Chatbot usage and interaction details.

The SQL analysis covers registered users, event distribution, chatbot adoption, monthly active users, user-level activity, state rankings, and signup-month retention.

## 5. Data Cleaning and Assumptions

- Exact duplicate records were removed while retaining the original records.
- Missing categorical values were labelled as `Unknown` or `Unspecified`.
- Events with missing timestamps were retained and flagged.
- Events with unmatched user IDs were retained for audit purposes and excluded from registered-user analysis.
- Invalid negative chatbot message counts were flagged, with the cleaned count set to NULL.
- Retention is defined as a registered user having at least one event in the calendar month following their signup month, among users active during their signup month.
- January 2027 activity data is incomplete, ending on January 17, 2027.

## 6. Reproducibility

1. Create a PostgreSQL database named `myna_analytics`.
2. Create the three tables using the documented schema and primary-key definitions.
3. Import the cleaned CSV files into their respective tables.
4. Open `03_SQL/myna_analysis.sql` in pgAdmin.
5. Execute the queries to reproduce the analysis results.
6. Open the Power BI project file to review the dashboard when available.

## 7. AI Assistance Disclosure

ChatGPT was used for guidance, SQL query drafting and review, troubleshooting, and documentation support. The queries were executed and their outputs checked against the PostgreSQL database.

## 8. Dataset Limitation

The dataset is synthetic and does not represent actual users or real service outcomes. Findings should therefore be interpreted as analysis of the supplied dataset rather than evidence of real-world user behaviour.