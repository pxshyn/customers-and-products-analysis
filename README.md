# Customers and Products Analysis Using SQL

[![MySQL 8.4.8](images/badges/mysql.svg)](sql/) [![Power BI Desktop](images/badges/power-bi.svg)](powerbi/Customers%20and%20Products.pbix) [![Dataset: ClassicModels](images/badges/dataset.svg)](data/raw/classicmodels.sql)

Which products should ClassicModels promote, and where? **Classic Cars in the US** stand out. The line accounted for **40.9% of sales** worldwide, and US customers bought a third of it.

[Power BI report](powerbi/Customers%20and%20Products.pbix) · [SQL queries](sql/) · [CSV exports](data/exports/)

## Sales overview

The 303 shipped orders generated **8.87M in sales** and **3.54M in estimated gross profit**, a **39.9% margin**. Profit estimates use a single buy price per product, so they may miss changes in cost over time.

![Monthly sales and performance by product line](images/sales-overview.png)

## Product decisions

- **Test a bundle.** The 1974 Ducati 350 Mk3 Desmo and 2002 Yamaha YZR M1 each appeared in 27 orders. Customers bought them together in 26.
- **Review pricing.** The 1956 Porsche 356A Coupe sold 1,013 units, yet its margin was just 23.3%.
- **Check availability before restocking.** The 1985 Toyota Supra had 7,733 units in stock but appeared in no shipped orders.

![Top sellers, slow-moving stock, margins and product pairs](images/product-decisions.png)

## Customers and markets

The US led sales across all seven product lines. **Classic Cars** also had a strong repeat customer base. Of 93 buyers, 56 ordered from the line more than once (60.2%). For **Trains**, just 4 of 34 buyers returned (11.8%), and the top three buyers accounted for 32.8% of sales.

![Customer concentration, repeat purchases and sales by country](images/customers-and-markets.png)

## How to run

Open the [report](powerbi/Customers%20and%20Products.pbix) in Power BI Desktop to explore the included data.

To rebuild the report data from SQL, follow these three steps.

1. Import [classicmodels.sql](data/raw/classicmodels.sql) into a fresh MySQL 8.4 instance. The script replaces existing `classicmodels` tables.
2. Run [scripts 01–06](sql/) in order. Save each result marked `-- Export:` as a UTF-8 CSV with headers in [data/exports](data/exports/), using the indicated filename.
3. In Power BI Desktop, go to **Transform data → Edit parameters**, set `ExportsFolder` to the full path of `data/exports`, then select **Refresh**.

[Dataset description](https://www.mysqltutorial.org/getting-started-with-mysql/mysql-sample-database/) · [Original SQL file](https://github.com/danielrubens/mysql-sample-database/blob/master/classicmodels.sql)
