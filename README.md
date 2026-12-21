# PowerBI_Project

# Banking KPI & Data Cleaning Dashboard (SQL Server + Power BI)

An end-to-end data engineering and business intelligence project demonstrating **synthetic dirty-data generation**, **SQL-based data cleansing and standardization**, and **interactive KPI reporting in Power BI**.

## 📌 Project Overview

This project creates a realistic banking database (`Power_BI_2`) in SQL Server intentionally populated with common real-world data quality issues—including mixed date formats, inconsistent text casing, NULL/missing values, extreme numerical outliers, and broken referential integrity. After standardizing the dates and consolidating the tables into a single analytical dataset (`CombinedBankingDataset`), the data is visualized in a 2-page Power BI dashboard (`KPI powerbi.pbix`).

## 🗄️ Database Schema (`Power_BI_2`)

The SQL pipeline sets up three core tables without strict foreign-key or primary-key constraints on transactions to simulate raw staging data:

| Table | Purpose | Intentional Data Quality Issues |
| :--- | :--- | :--- |
| **`dbo.Customers`** | Customer demographics (5 records) | Mixed `DateOfBirth` formats, inconsistent name casing (`NAdea KUmar`, `priya singh`), NULL genders/emails, blank addresses |
| **`dbo.Accounts`** | Account details (5 records) | Mixed `OpenDate` formats, inconsistent `Type` casing (`SAVINGS`, `current`, `Savings`), negative outlier balance (`-157,874.40`), orphan `CustomerID` (`99`) |
| **`dbo.Transactions`** | Synthetic transactions (10,000 records) | No PK (allows duplicates), mixed `TransactionDate` formats, inconsistent `Type`/`Currency`/`Description` casing, NULL descriptions, negative/positive outliers (`-99,999.99` and `1,000,000.99`), non-matching `AccountID` (`9999`) |

### Data Transformation & Consolidation
* **Date Standardization:** Uses `TRY_CONVERT` and `FORMAT` across all three tables to parse 5 different date styles (`101`, `23`, `111`, `105`, `103`) into a uniform `MM/dd/yyyy` format.
* **Final Analytical Table (`CombinedBankingDataset`):** Uses `LEFT JOIN`s from `Transactions` → `Accounts` → `Customers` to preserve orphan transaction records and build a flat reporting table ready for Power BI.

## 📊 Power BI Dashboard (`KPI powerbi.pbix`)

Built with the `Fluent2-CY26SU11` theme, the report contains **2 pages** and **11 visuals**:

### Page 1: Transaction & Balance KPIs *(6 visuals)*

| KPI | Description | Visual | DAX / Calculated Column Example |
| :--- | :--- | :--- | :--- |
| **1) Transactions by Type** | Volume or proportion of transactions by type (Credit/Debit) | Pie Chart / Stacked Column | `Axis: TransactionType, Values: COUNT(CombinedBankingDataset[TransactionID])` |
| **2) Monthly Transaction Amount** | Total transaction value grouped by month | Line or Area Chart | `Monthly Transaction Amount = CALCULATE(SUM(CombinedBankingDataset[Amount]), ALLEXCEPT(CombinedBankingDataset, CombinedBankingDataset[TransactionDate].[Month]))` |
| **3) Top N Customers by Transaction Value** | Customers with the highest transaction values | Top N Bar Chart | Use Top N filter:<br>`Axis: Customer Name or ID`<br>`Values: Total by Customer = CALCULATE(SUM(CombinedBankingDataset[Amount]), ALLEXCEPT(CombinedBankingDataset, CombinedBankingDataset[CustomerID]))` |
| **4) Average Account Balance** | Mean balance per account | Column Chart / Gauge | `Average Balance = AVERAGE(CombinedBankingDataset[Balance])` |
| **5) Total Balance by Account Type** | Aggregate balances per account type | Clustered Bar / Column | `Axis: AccountType, Values: Total Balance = SUM(CombinedBankingDataset[Balance])` |
| **6) Inactive Accounts (last 90 days)** | Accounts with no transactions within the past 90 days | Clustered Bar / Table | `Inactive Accounts = CALCULATE(DISTINCTCOUNT(CombinedBankingDataset[Account_AccountID]), FILTER(VALUES(CombinedBankingDataset[Account_AccountID]), CALCULATE(MAX(CombinedBankingDataset[TransactionDate])) < TODAY()-90))` |

### Page 1 : <img width="772" height="432" alt="page_1 KPI" src="https://github.com/user-attachments/assets/b49b1de0-9595-4377-9e33-be02a8cc81aa" />


### Page 2: Customer & Account Demographics *(5 visuals)*

| KPI | Description | Visual | DAX / Calculated Column Example |
| :--- | :--- | :--- | :--- |
| **1) Customer Gender Distribution** | Proportion of customers by gender | Donut Chart / Stacked Column | `Customer Count by Gender = DISTINCTCOUNT(CombinedBankingDataset[CustomerID])`<br>`Axis: Gender, Values: Customer Count by Gender` |
| **2) Customers by Age Group** | Distribution of customers grouped by age brackets | Column Chart / Histogram | `Customer Age = DATEDIFF(CombinedBankingDataset[DateOfBirth], TODAY(), YEAR)`<br>`Customer Age Group = SWITCH(TRUE(), [Customer Age]<=25, "≤25", [Customer Age]<=35, "26-35", [Customer Age]<=50,"36-50","51+")` |
| **3) Accounts by Account Type** | Number of accounts per account type | Clustered Bar / Treemap | `Account Count by Type = COUNT(CombinedBankingDataset[Account_AccountID])`<br>`Axis: AccountType, Values: Account Count by Type` |
| **4) Transaction Volume Trend** | Trend of transactions over time (monthly) | Line or Area Chart | `Transactions by Month = CALCULATE(COUNT(CombinedBankingDataset[TransactionID]), ALLEXCEPT(CombinedBankingDataset, CombinedBankingDataset[TransactionDate].[Month]))` |
| **5) Customer Location Distribution** | Customer distribution across geographic locations | Filled Map / Column Chart | `Axis: City or Region or Address, Values: DISTINCTCOUNT(CombinedBankingDataset[CustomerID])` |

### Page 2 : <img width="777" height="442" alt="page_2_KPI" src="https://github.com/user-attachments/assets/555b081a-e19e-4cd3-826d-2d699c85a6b2" />


## 📁 Repository Structure

```text
├── KPI powerbi.pbix                                            # Power BI Desktop report (2 pages, 11 visuals)
├── perplexity.sql                                              # SQL Server script for schema, data generation, cleaning & join
├── KPI-Description-Visual-DAXCalculatedColumnExample+Page+1.csv # Page 1 KPI & DAX reference
├── KPI-Description-Visual-DAXCalculatedColumnExample+Page+2.csv # Page 2 KPI & DAX reference
└── README.md                                                   # Project documentation
