# AdventureWorks Sales Analysis

A Power BI dashboard, a SQL Server query set and an executive handover report built on the AdventureWorks bike-shop sales data (January 2020 – June 2022).

**What the analysis finds in one sentence:** monthly revenue tripled while revenue per customer fell 68% in two months, and both are true; the report traces this to a range extension in July 2021.

## Highlights

All figures are computed from the CSV files and can be reproduced with the queries in `AdventureWorks_SQL_Analysis.sql` (question numbers in brackets). Revenue uses list price (quantity x list price), with no discounts.

- **Scale:** $24.9M revenue, $10.46M profit (42.0% margin), 25,164 orders, 17,416 customers, 2.17% of units returned [Q1, Q11].
- **Growth:** $6.40M (2020), $9.32M (2021) and $9.19M in the first six months of 2022, about 3.1x the same months of 2021. Monthly revenue goes from $0.59M (January 2020) to $1.83M (June 2022) [Q2a, Q2b, Q2c].
- **Turning point, July 2021:** the number of customers active in a month jumps from 312 (June 2021) to 1,479 (August 2021), while revenue per customer drops from $1,711 to $544 [Q12]. The report explains why.
- **Orders by category:** accessories receive the most orders (16,983), ahead of bikes (13,929) and clothing (6,976) [Q4]. The most ordered product is the 30 oz water bottle (3,983 orders, $39,755 revenue) [Q5].
- **Frequency is not value:** the customers with the most orders have 26 orders and about $1.5K–$1.8K revenue each, while the top customer by revenue has 6 orders and $12,408 [Q15, Q16].
- **Markets:** the United States (8,700 orders) and Australia (6,060) lead; Canada is third (3,024), ahead of the United Kingdom, France and Germany [Q7a].
- **Returns:** the product type with the highest return rate is Shorts (4.24%); Sport-100 Helmet in red and blue is returned more (3.33% and 3.31%) than the black one (2.68%) [Q5, Q6].

## Dashboard pages

| Page | What it shows |
|---|---|
| Excel Dashboard | KPI cards, revenue trend, orders by category, top 10 products, most ordered and most returned product type |
| Map | Orders by country, with continent filters |
| Product Detail | One product against its monthly target, adjusted profit with a price slider, monthly metrics |
| Customer Detail | Customers and revenue per customer, income and occupation mix, top customers |

<p align="center">
  <img src="docs/screenshots/excel_dashboard.png" alt="Excel Dashboard" width="700">
  <br>
  <em><b>Page 1 – Excel Dashboard:</b> KPI cards, revenue trend, orders by category, top 10 products, and most ordered/returned product types.</em>
</p>

<br>

<p align="center">
  <img src="docs/screenshots/map.png" alt="Map" width="700">
  <br>
  <em><b>Page 2 – Map:</b> Geographic distribution of orders by country with interactive continent filters.</em>
</p>

<br>

<p align="center">
  <img src="docs/screenshots/product_detail.png" alt="Product Detail" width="700">
  <br>
  <em><b>Page 3 – Product Detail:</b> Individual product performance against monthly targets, monthly metrics, and adjusted profit simulation via a price slider.</em>
</p>

<br>

<p align="center">
  <img src="docs/screenshots/customer_detail.png" alt="Customer Detail" width="700">
  <br>
  <em><b>Page 4 – Customer Detail:</b> Customer count, revenue per customer, income and occupation segmentation, and top customers breakdown.</em>
</p>

## Repository structure

```
.
├── data/                                        # Raw and processed dataset files
├── docs/                                        # Documentation and visual assets
│   ├── AdventureWorks_Executive_Business_Review.pptx.pdf.pdf            # Executive summary and insights report
│   └── screenshots/                             # Dashboard screenshots used in README
├── AdventureWorks Sales Analysis.pbix           # Interactive Power BI dashboard
├── AdventureWorks_SQL_Analysis.sql              # SQL queries for data exploration & KPIs
└── README.md
```

## Getting started

### Power BI dashboard

1. Open `AdventureWorks Sales Analysis.pbix` in Power BI Desktop. It should open with the data already loaded.
2. To refresh from the CSV files, go to **Transform data > Manage parameters** and set the parameter **`Udemy`** to the folder that contains the files in `data/`. Keep the trailing backslash, for example `C:\AdventureWorks\data\`.
3. The queries read the files by their original names, with spaces (for example `AdventureWorks Sales Data 2020.csv`). Do not rename them.
4. Click **Refresh**.

### SQL queries (SQL Server 2012 or later)

1. Import the CSV files from `data/` into a database, for example with SSMS: right-click the database > **Tasks > Import Flat File**. Name each table after its file with underscores instead of spaces, in the `dbo` schema (for example `AdventureWorks_Sales_Data_2020`), exactly as listed at the top of the `.sql` file. The wizard lets you edit the table name.
2. Run each query on its own: select it and press **F5**.
3. Compare the result with the "Expected result" written under the query and with the dashboard chart named above it. If your table names differ, change them only inside the first CTEs of each query.

## SQL query set

`AdventureWorks_SQL_Analysis.sql` has 16 questions (20 queries), one per dashboard chart or group of cards. Each question states who would ask it, which dashboard page and chart it matches, and the dashboard figure the result should reproduce. For example, question 8 reproduces the three gauges on Product Detail, and question 15 reproduces the TOP100 CUSTOMERS table including its total row.

## Definitions

- **Revenue** = order quantity x product list price (no discounts).
- **Cost** = order quantity x product cost. **Profit** = revenue - cost.
- **Orders** = number of distinct order numbers.
- **Return rate** = units returned / units sold.

## Data notes and known limitations

- Data runs from January 2020 to June 2022. 2022 is a half year, so compare it with the same months of 2021.
- Revenue is at list price. The data has no discounts, sales channel, marketing cost or return reasons, so explanations of causes in the report are hypotheses to test, not conclusions.
- The customer file has a few junk rows at the end (`30---`, a blank row, `Export date ...`). The Power Query steps and the SQL queries ignore them.
- Dashboard quirks, kept as in the original course dashboard:
  - The Monthly Return card counts rows of the returns table (166 for June 2022), while return rate uses units (167) [Q3].
  - A few measures show the currency symbol `₫` on USD data.
  - The "TOP100" table contains 182 customers, because customers tied on the last included order count are all kept [Q15].
  - The Price Adjustment slider changes only the adjusted-profit chart. Check its value before reading that chart.
- This is a public sample dataset with fictional customers. Patterns in it do not necessarily describe a real business.

## Tech stack

Power BI Desktop (DAX, Power Query), SQL Server (T-SQL).

## Credits

- Data: [Maven Analytics](https://mavenanalytics.io/data-playground), AdventureWorks sales dataset. The files are included here for convenience; see the source for its terms of use.
