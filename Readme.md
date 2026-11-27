
# Bank Loan Analytics

### End-to-end portfolio analysis · MySQL + Power BI

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?logo=powerbi&logoColor=black)
![SQL](https://img.shields.io/badge/SQL-Analytics-003B57)
![Status](https://img.shields.io/badge/status-complete-success)

A complete analytics project that takes a **38,576-row consumer loan dataset** from raw CSV all the way to a three-page interactive dashboard. The SQL layer defines every KPI, every time-based filter, and every dimensional cut; the Power BI layer gives business stakeholders a self-service view on top of those same queries.

The project answers the fundamental questions any lending institution has about its book:

- **How much have we funded, and how much has been repaid?**
- **Which loans perform, and which default?**
- **How are the numbers trending month over month?**
- **Where — geographically, demographically, by purpose — is the risk concentrated?**

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Key Metrics at a Glance](#key-metrics-at-a-glance)
3. [The Dataset](#the-dataset)
4. [Architecture](#architecture)
5. [Tech Stack](#tech-stack)
6. [Repository Structure](#repository-structure)
7. [The SQL Layer](#the-sql-layer)
8. [The Power BI Dashboard](#the-power-bi-dashboard)
9. [Key Findings](#key-findings)
10. [How to Run](#how-to-run)
11. [Presentation Deck](#presentation-deck)
12. [Future Work](#future-work)
13. [Acknowledgements](#acknowledgements)

---

## Project Overview

### The Problem

A lending institution holds 38,576 consumer loan applications but has no unified view of portfolio health. Leadership needs answers to fundamental questions without having to poke around in spreadsheets: How much is funded? How much is being repaid? Which loans are good, which are bad? How do the numbers trend over time? And which segments of the book carry the most risk?

### The Approach

Build two complementary layers on top of a single fact table:

1. **SQL Query Layer** — a set of 25+ parameterised MySQL queries covering every KPI, time filter, risk classification, and dimensional breakdown. Every business question maps to exactly one query.
2. **Power BI Dashboard Layer** — a three-page interactive dashboard (Summary, Overview, Details) that consumes the same measures and gives non-technical stakeholders a click-and-filter view of the portfolio.

The SQL layer is the source of truth; the Power BI layer is a rendering of it.

---

## Key Metrics at a Glance

| Metric | Value | Notes |
|---|---:|---|
| **Total Loan Applications** | 38,576 | Entire dataset, all statuses |
| **Total Funded Amount** | $435.8M | Capital deployed to borrowers |
| **Total Amount Received** | $473.1M | Principal + interest collected to date |
| **Average Interest Rate** | 12.0% | Portfolio-wide mean |
| **Average DTI** | 13.3% | Borrower debt-to-income ratio |
| **Good Loan %** | 85.0% | `Fully Paid` + `Current` |
| **Bad Loan %** | 15.0% | `Charged Off` |

**Month-to-Date (December 2021):** 4,314 applications · $54.0M funded · $58.1M received
**Month-over-Month growth:** +6.9% applications · +13.0% funded · +15.8% received

---

## The Dataset

**Source:** LendingClub-style consumer loan data (snapshot ending December 2021).
**Grain:** One row per loan application.
**Size:** 38,576 rows × 24 columns.
**Format:** CSV → imported into MySQL as `bank_loan_data`.

### Schema

```
bank_loan_data
├── Identifiers           id · member_id
├── Dates                 issue_date · last_credit_pull_date ·
│                         last_payment_date · next_payment_date
├── Borrower              emp_title · emp_length · home_ownership ·
│                         annual_income · dti · verification_status ·
│                         address_state
├── Loan                  loan_amount · term · int_rate · installment ·
│                         grade · sub_grade · purpose · application_type
└── Status                loan_status · total_acc · total_payment
```

### Key columns used in analysis

| Column | Type | Used for |
|---|---|---|
| `id` | INT | Row counts (applications) |
| `loan_amount` | INT | Funded amount totals |
| `total_payment` | INT | Amount received totals |
| `int_rate` | DECIMAL(6,4) | Average interest calculations |
| `dti` | DECIMAL(6,4) | Borrower risk indicator |
| `issue_date` | DATE | All time-based filtering (MTD/PMTD) |
| `loan_status` | VARCHAR | Good vs Bad classification |
| `grade` / `sub_grade` | VARCHAR | Risk tiering |
| `purpose` | VARCHAR | Loan reason segmentation |
| `address_state` | VARCHAR | Geographic breakdown |
| `term` | VARCHAR | 36 vs 60 month cuts |
| `emp_length` | VARCHAR | Employment stability analysis |
| `home_ownership` | VARCHAR | Rent / Own / Mortgage split |

---

## Architecture

```
┌────────────┐      ┌────────────┐      ┌────────────────┐      ┌──────────────┐
│  CSV file  │─────▶│   MySQL    │─────▶│   SQL query    │─────▶│  Power BI    │
│  38,576    │      │    8.0     │      │     layer      │      │  dashboard   │
│  rows      │      │ bank_loan_ │      │ (25+ queries)  │      │   3 pages    │
└────────────┘      │    data    │      └────────────────┘      └──────────────┘
  LOAD DATA         └────────────┘             │                       │
  LOCAL INFILE                                 ▼                       ▼
                                           Analysts               Leadership
                                           run ad-hoc             self-serve
                                           queries                dashboard
```

1. **Import** — the CSV is bulk-loaded into MySQL using `LOAD DATA LOCAL INFILE` (seconds, not minutes).
2. **Clean** — `issue_date` is converted from VARCHAR to a real DATE with `STR_TO_DATE` so time functions work correctly.
3. **Query** — 25+ parameterised queries cover every KPI, time filter, and dimensional cut.
4. **Visualise** — the same measures are re-expressed as DAX in a Power BI model that feeds three dashboard pages.

---

## Tech Stack

| Layer | Tool | Purpose |
|---|---|---|
| **Database** | MySQL 8.0 | Relational store + query engine |
| **IDE** | MySQL Workbench | Query development and execution |
| **Data Ingestion** | `LOAD DATA LOCAL INFILE` | Bulk import of 38k rows in seconds |
| **Query Language** | ANSI SQL + MySQL extensions | `COUNT`, `SUM`, `AVG`, `CASE WHEN`, `STR_TO_DATE`, `MONTH`, `MONTHNAME` |
| **Visualisation** | Microsoft Power BI Desktop | Three-page interactive dashboard |
| **Modelling** | Power BI / DAX | 28 measures + disconnected parameter table |
| **Map Asset** | USA states TopoJSON | Geographic filled map |
| **Theme** | Power BI 2024 Summer (CY24SU10) | Default dashboard styling |

---

## Repository Structure

```
bank-loan-analytics/
│
├── README.md                              ← this file
│
├── sql/
│   ├── bank_loan_report_mysql.sql         ← consolidated query script
│   ├── bank_loan_report_mysql_dynamic.sql ← dynamic MTD/PMTD/YTD version
│   └── mtd_pmtd_queries_mysql.sql         ← focused MTD/PMTD reference
│
├── powerbi/
│   └── Project_Finance.pbix               ← Power BI report file
│
├── deck/
│   └── Bank_Loan_SQL_Presentation.pptx    ← 12-slide project presentation
│
├── assets/
│   ├── dashboard-summary.jpeg             ← Summary page screenshot
│   ├── dashboard-overview.jpeg            ← Overview page screenshot
│   └── dashboard-details.jpeg             ← Details page screenshot
│
└── data/
    └── financial_loan.csv                 ← source dataset (not committed)
```

---

## The SQL Layer

Every query targets the single `bank_loan_data` fact table — no joins, no subqueries, just disciplined aggregation. The layer is organised into six categories.

### 1. Core KPIs (5 queries)

Five single-line aggregations that every other metric is built on.

```sql
-- Total Loan Applications
SELECT COUNT(id) AS Total_Applications FROM bank_loan_data;

-- Total Funded Amount
SELECT SUM(loan_amount) AS Total_Funded_Amount FROM bank_loan_data;

-- Total Amount Received
SELECT SUM(total_payment) AS Total_Amount_Received FROM bank_loan_data;

-- Average Interest Rate
SELECT AVG(int_rate) * 100 AS Avg_Int_Rate FROM bank_loan_data;

-- Average DTI
SELECT AVG(dti) * 100 AS Avg_DTI FROM bank_loan_data;
```

### 2. Time-based filters — MTD / PMTD (10 queries)

Each of the 5 KPIs is also computed as Month-to-Date (MTD) and Prior Month-to-Date (PMTD) by adding a `WHERE MONTH(issue_date) = …` clause.

```sql
-- MTD Loan Applications (latest month in the data)
SELECT COUNT(id) AS Total_Applications
FROM bank_loan_data
WHERE MONTH(issue_date) = 12;

-- PMTD Loan Applications (prior month)
SELECT COUNT(id) AS Total_Applications
FROM bank_loan_data
WHERE MONTH(issue_date) = 11;
```

> **Note on data types:** if `issue_date` was imported as VARCHAR (common when using Workbench's import wizard), wrap it with `STR_TO_DATE(issue_date, '%d-%m-%Y')`. The cleanest fix is a one-time `ALTER TABLE bank_loan_data MODIFY issue_date DATE;`.

### 3. Good vs Bad Loan Segmentation (9 queries)

Classification driven by `loan_status`: `Fully Paid` and `Current` are Good, `Charged Off` is Bad. This single rule powers nine derived measures — counts, funded amounts, received amounts, and percentage splits.

```sql
-- Good Loan Percentage (conditional aggregation with CASE WHEN)
SELECT
  (COUNT(CASE WHEN loan_status IN ('Fully Paid','Current')
              THEN id END) * 100.0)
  / COUNT(id) AS Good_Loan_Percentage
FROM bank_loan_data;

-- Good Loan Applications / Funded / Received
SELECT
  COUNT(id)          AS Good_Loan_Applications,
  SUM(loan_amount)   AS Good_Loan_Funded_Amount,
  SUM(total_payment) AS Good_Loan_Amount_Received
FROM bank_loan_data
WHERE loan_status IN ('Fully Paid','Current');

-- Bad Loan equivalents
SELECT
  COUNT(id)          AS Bad_Loan_Applications,
  SUM(loan_amount)   AS Bad_Loan_Funded_Amount,
  SUM(total_payment) AS Bad_Loan_Amount_Received
FROM bank_loan_data
WHERE loan_status = 'Charged Off';
```

### 4. Loan Status Grid (1 query)

The flagship multi-aggregate query — six aggregates in a single `GROUP BY`.

```sql
SELECT
  loan_status,
  COUNT(id)            AS LoanCount,
  SUM(total_payment)   AS Total_Amount_Received,
  SUM(loan_amount)     AS Total_Funded_Amount,
  AVG(int_rate * 100)  AS Interest_Rate,
  AVG(dti * 100)       AS DTI
FROM bank_loan_data
GROUP BY loan_status;
```

### 5. Dimensional Breakdowns (6 queries)

Six `GROUP BY` queries cover every cut the business can ask for — by month, state, term, employee length, purpose, and home ownership. All share the same template.

```sql
-- Monthly trend (multi-column GROUP BY + ORDER BY)
SELECT
  MONTH(issue_date)     AS Month_Number,
  MONTHNAME(issue_date) AS Month_Name,
  COUNT(id)             AS Total_Loan_Applications,
  SUM(loan_amount)      AS Total_Funded_Amount,
  SUM(total_payment)    AS Total_Amount_Received
FROM bank_loan_data
GROUP BY MONTH(issue_date), MONTHNAME(issue_date)
ORDER BY MONTH(issue_date);

-- By state
SELECT
  address_state      AS State,
  COUNT(id)          AS Total_Loan_Applications,
  SUM(loan_amount)   AS Total_Funded_Amount,
  SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_data
GROUP BY address_state
ORDER BY address_state;
```

### 6. Filter Example — Grade A drill-down (1 query)

Demonstrates how a dashboard-level filter translates into a `WHERE` clause.

```sql
SELECT
  purpose            AS Purpose,
  COUNT(id)          AS Total_Loan_Applications,
  SUM(loan_amount)   AS Total_Funded_Amount,
  SUM(total_payment) AS Total_Amount_Received
FROM bank_loan_data
WHERE grade = 'A'
GROUP BY purpose
ORDER BY purpose;
```

---

## The Power BI Dashboard

Three pages, 1280 × 720 px each, sharing the same KPI header row and the same slicer rail for consistent navigation. Every visual on every page is driven by one of the queries listed above, re-expressed as a DAX measure on the `financial_loan` table.

### Page 1 — Summary

![Summary page](./assets/dashboard-summary.jpeg)

The landing page. Five big KPI cards across the top show Total Applications, Funded Amount, Amount Received, Average Interest Rate and Average DTI — each paired with its MTD and MOM comparison underneath. The middle band shows the **Good vs Bad Loan** split as two donut charts surrounded by multi-row cards breaking down applications, funded amount and amount received for each category. The bottom of the page carries a **Loan Status** table grouped by status with all the key aggregates. The screenshot above shows the dashboard with a filter active (`Purpose = medical`) demonstrating the cross-filtering behaviour — the tooltip shows the bad-loan share of that slice at 14.99%.

### Page 2 — Overview

![Overview page](./assets/dashboard-overview.jpeg)

Trends and geography. Below the same KPI header row, five analytical visuals fan out:

- **Total Funded Amount by Month** — area chart showing the monthly trend. Funding climbs from around $25M in January to $54M in December, more than doubling across the year.
- **Total Loan Applications by State** — filled US map highlighting geographic concentration.
- **Total Funded Amount by Term** — donut chart comparing 36-month vs 60-month loans (36-month dominates).
- **Total Funded Amount by Employee Length** — horizontal bar chart with `10+ years` as the largest segment.
- **Total Funded Amount by Purpose** — bar chart dominated by `debt consolidation`, followed by `credit card`, `home improvement` and others.

A **Measures** field parameter in the left rail lets users swap which measure drives the charts on the fly.

### Page 3 — Details

![Details page](./assets/dashboard-details.jpeg)

Record-level drill view. The same KPI header row sits above a large table listing individual loans with columns for `ID`, `Purpose`, `Home Ownership`, `Grade`, `Sub Grade`, `Funded Amount`, `Int rate`, `Installment`, `Total Amount Received`, and `Issue date`. Users can slice by State, Purpose, Grade, or the Measures field parameter and get the drilled record set in seconds.

### Model summary

| Property | Value |
|---|---|
| Fact table | `financial_loan` (38,576 rows) |
| Date dimension | `Date Table` (generated) |
| Parameter table | `Measures 2` (disconnected field parameter) |
| Measures | 28 total (Totals, MTD, PMTD, Good/Bad families) |
| Pages | 3 (Summary, Overview, Details) |
| Total visuals | 147 |
| Canvas size | 1280 × 720 px |
| Theme | CY24SU10 (Power BI 2024 Summer default) |

---

## Key Findings

### Portfolio Health
**85.0% of the book is performing** — either fully paid or still current. Only 15.0% has charged off. For a consumer lending book, that's a strong underwriting record.

### Capital Efficiency
**$473.1M received against $435.8M funded** — recoveries exceed principal by $37.3M, reflecting interest income collected on top of the repaid capital.

### Growth Trajectory
**Funding more than doubled across 2021** — from $25M in January to $54M in December. Month-over-month growth is positive on every core metric:

- Applications **+6.9%**
- Funded Amount **+13.0%**
- Amount Received **+15.8%**
- Average Interest Rate **+3.5%** (slight upward drift)
- Average DTI **+2.7%** (borrowers carrying marginally more debt)

### Concentration
- **Purpose:** `debt consolidation` is the overwhelming leader, followed by `credit card` refinancing.
- **Term:** 36-month loans dominate over 60-month.
- **Employment:** `10+ years` is the largest employee-length bucket — the book skews toward stable, tenured borrowers.
- **Geography:** loan activity is distributed across all 50 states with visible concentration on the east and west coasts.

### Risk
Average portfolio interest rate of **12.0%** with average DTI of **13.3%** suggests the book is priced for moderate risk, consistent with the ~15% charge-off rate observed in the data.

---

## How to Run

### Prerequisites

- **MySQL 8.0** (or any 5.7+ release)
- **MySQL Workbench** — free, any recent version
- **Power BI Desktop** — free, Windows only (or run through a VM on macOS/Linux)
- The `financial_loan.csv` source file

### Step 1 — Set up the database

```sql
CREATE DATABASE IF NOT EXISTS bank_loan_db;
USE bank_loan_db;

CREATE TABLE bank_loan_data (
    id                    INT,
    address_state         VARCHAR(10),
    application_type      VARCHAR(20),
    emp_length            VARCHAR(20),
    emp_title             VARCHAR(255),
    grade                 VARCHAR(5),
    home_ownership        VARCHAR(20),
    issue_date            DATE,
    last_credit_pull_date DATE,
    last_payment_date     DATE,
    loan_status           VARCHAR(20),
    next_payment_date     DATE,
    member_id             INT,
    purpose               VARCHAR(50),
    sub_grade             VARCHAR(5),
    term                  VARCHAR(20),
    verification_status   VARCHAR(30),
    annual_income         DECIMAL(15,2),
    dti                   DECIMAL(6,4),
    installment           DECIMAL(10,2),
    int_rate              DECIMAL(6,4),
    loan_amount           INT,
    total_acc             INT,
    total_payment         INT
);
```

### Step 2 — Enable `LOCAL INFILE` in Workbench

**Database → Manage Connections → your connection → Advanced → Others** box, add:

```
OPT_LOCAL_INFILE=1
```

Click OK and reconnect.

### Step 3 — Load the data

```sql
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/path/to/financial_loan.csv'
INTO TABLE bank_loan_data
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(id, address_state, application_type, emp_length, emp_title, grade,
 home_ownership, @issue_date, @last_credit_pull_date, @last_payment_date,
 loan_status, @next_payment_date, member_id, purpose, sub_grade, term,
 verification_status, annual_income, dti, installment, int_rate,
 loan_amount, total_acc, total_payment)
SET
 issue_date            = STR_TO_DATE(@issue_date, '%Y-%m-%d'),
 last_credit_pull_date = STR_TO_DATE(@last_credit_pull_date, '%Y-%m-%d'),
 last_payment_date     = STR_TO_DATE(@last_payment_date, '%Y-%m-%d'),
 next_payment_date     = STR_TO_DATE(@next_payment_date, '%Y-%m-%d');
```

> Use forward slashes in the file path even on Windows. Adjust the date format string if your CSV uses `dd-mm-yyyy` or another layout.

### Step 4 — Verify

```sql
SELECT COUNT(*) FROM bank_loan_data;         -- should return 38,576
SELECT MIN(issue_date), MAX(issue_date) FROM bank_loan_data;
```

### Step 5 — Run the queries

Open `sql/bank_loan_report_mysql.sql` in Workbench, click inside any query, and press **Ctrl+Enter** (or **Cmd+Enter** on Mac) to execute. The script is organised into sections matching the six categories above.

### Step 6 — Open the Power BI report

Double-click `powerbi/Project_Finance.pbix` in Power BI Desktop. The model contains an imported snapshot of the data, so it will open and render immediately without needing a live database connection.

---

## Presentation Deck

A 12-slide professional presentation covering the entire project lives in `deck/Bank_Loan_SQL_Presentation.pptx`. It walks through:

1. Title
2. Agenda
3. Project Overview
4. Dataset & Tech Stack
5. Methodology
6. Core KPIs (with full SQL)
7. MTD / PMTD
8. Good vs Bad Loan
9. Dimensional Breakdowns
10. Queries in Practice (Loan Status Grid + Grade-A Filter Drill)
11. Advanced Patterns (Monthly Trend + Good Loan Percentage)
12. Key Findings

The deck uses a deep-navy and gold finance palette and includes every major query from the project as rendered code blocks, so it works as a standalone teaching asset as well as a project presentation.

---

## Future Work

Several natural extensions would strengthen the project:

- **Full MoM and YoY growth measures** — extend the current MTD/PMTD pattern into proper month-over-month and year-over-year growth percentages with conditional formatting (green up-arrow / red down-arrow).
- **Dynamic date parameters** — replace hardcoded `MONTH = 12` and `MONTH = 11` with `MAX(issue_date)`-based subqueries so the queries stay correct as new data arrives.
- **Star-schema refactor** — split `bank_loan_data` into a narrow fact table plus `Borrower`, `Loan`, and `Date` dimensions. Shrinks the model and speeds up every visual.
- **Loan Status dimension table** — replace the hard-coded `Fully Paid`/`Current`/`Charged Off` logic baked into DAX with a small lookup table carrying an `Is Good Loan` flag.
- **Scheduled refresh** — publish the Power BI report to the Service and schedule daily refreshes against a live MySQL source instead of the imported snapshot.
- **Drillthrough pages** — add a borrower-detail drillthrough that activates on right-click over the map and bar charts.
- **Tooltip pages** — replace the default hover tooltips with custom report pages showing mini-charts for each segment.

---

## Acknowledgements

- **Dataset:** consumer loan data modelled on the publicly available LendingClub format.
- **Map asset:** `usa.states.topo` (Power BI built-in TopoJSON).
- **Theme:** CY24SU10 (Power BI 2024 Summer default theme).

---

*Built with MySQL, Power BI, and a healthy respect for `WHERE` clauses.*
