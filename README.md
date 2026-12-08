# Customers and Products Analysis Using SQL

[![MySQL 8.4.8](images/badges/mysql.svg)](sql/) [![Power BI Desktop](images/badges/power-bi.svg)](powerbi/Customers%20and%20Products.pbix) [![Dataset ClassicModels](images/badges/dataset.svg)](data/raw/classicmodels.sql)

I wanted to choose one product line to focus on, one bundle to test, and one market to start with. I used the sales records of ClassicModels, a sample model shop. I wrote the analysis in MySQL and used seven CSV files to build a three-page Power BI report.

**[Open my Power BI Desktop report](powerbi/Customers%20and%20Products.pbix)** · [My SQL queries](sql/) · [The seven CSV files](data/exports/)

I have kept this version local. The pictures below show the actual report pages.

![Sales overview with the monthly sales trend and a comparison of the seven product lines](images/sales-overview.png)

## What I found in the sales records

I checked 326 orders and kept the 303 marked `Shipped`. Their sales value was **8,865,094.64**, and I estimated gross profit at **3,537,527.87**. That gave me an overall margin of **39.9%**.

1. **When were sales highest?** November 2003 led with **965,061.55**. November 2004 came second with **935,712.95**. I would check another year before using those two peaks to plan a season. The file ends on May 31, 2005. The last order marked as shipped was placed on May 17, so the May point only counts six orders.
2. **Which line brought in the most sales and profit?** Classic Cars led on both measures. It brought in **3,623,600.63** in sales and **1,435,639.62** in estimated gross profit. That was **40.9%** of sales and **40.6%** of estimated gross profit.

## Which products would I review?

![Product report showing the ten highest-volume products, slow stock, product margins and common pairs](images/product-decisions.png)

3. **Which popular products had a low margin?** I ranked products by units sold. Three of the top ten fell below the overall margin. The 1956 Porsche 356A Coupe stood out: **1,013 units** sold at a **23.3%** margin. The other two were the 1937 Lincoln Berline and the 1913 Ford Model T Speedster. I would check the Porsche's selling price and cost first.
4. **Which products sold slowly or had no shipped sales?** The 1985 Toyota Supra had **7,733 units in stock** and **zero units** in shipped orders. Among products that sold, the 1957 Ford Thunderbird had the lowest volume at **621 units**. I would check when the Supra became available before deciding to order more. The file gives me one stock figure for each product.
5. **Which products did customers buy together?** The 1974 Ducati 350 Mk3 Desmo and the 2002 Yamaha YZR M1 appeared together in **26 orders**. Each model appeared in 27 orders, so the other bike was present **96.3%** of the time in either direction. A Ford coupe and a horse carriage also appeared together 26 times. I would test the two bikes as a bundle because they also fit the same theme.

## Which customers and markets would I focus on?

![Customer report showing the share of sales from the top three buyers, repeat purchase rates and country results](images/customers-and-markets.png)

6. **Which line relied most on a few customers?** In Trains, the three largest buyers accounted for **32.8%** of sales. In Motorcycles, the share was **13.9%**. Losing a large buyer would matter more to the train line.
7. **Which line brought buyers back?** In Classic Cars, **56 of 93 buyers (60.2%)** bought from the line in at least two separate orders. In Trains, only **4 of 34 (11.8%)** did. I counted each buyer once per line.
8. **Where did each line sell best?** The USA ranked first for all seven lines. US customers bought **1,197,382.14** in Classic Cars, or **33.0%** of that line. Spain came second for Classic Cars at **12.0%**, followed by France at **10.4%**.

I would focus on **Classic Cars in the USA**, and test the **Ducati and Yamaha bundle** with motorcycle buyers. Before buying more stock, I would also ask why the Toyota Supra had no shipped sales.

## How I worked with the data

- I started from [the original SQL file](data/raw/classicmodels.sql). I joined customers to orders, orders to order details, and order details to products. One row represented one product in one order. I used the customer's country for the market analysis. [Dataset description](https://www.mysqltutorial.org/getting-started-with-mysql/mysql-sample-database/) · [Source of the SQL file](https://github.com/danielrubens/mysql-sample-database/blob/master/classicmodels.sql)
- I used the order date for the monthly trend. I multiplied units sold by the actual unit price on each line. I estimated gross profit with `units × (selling price − buy price)`. The file gives one buy price per product, so the estimate may miss past cost changes. To find the overall margin, I divided total estimated profit by total sales.
- I kept all 110 products in the stock review with a left join. I separated products with no shipped sales from the ten lowest-volume products that sold. In the high-volume table, a **1** in *Review price* marks a product below the overall margin.
- I matched products within the same order with a self join. I kept one copy of each pair and used a minimum of three shared orders. The CSV contains **1,383 pairs**. The report shows the first ten, ranked by shared orders, with product codes used to break ties. In the table, *B with A* means “of the orders with A, how many also had B?”
- I used views to share the sales calculation, window functions to rank customers and countries, and a stored procedure to change the minimum number of shared orders. I checked the existing index with `EXPLAIN`. I left out triggers, data updates and deletes because my questions used the shop records as supplied.

## How I ran the project

1. I used **MySQL 8.4.8** on a fresh local database server. I loaded [classicmodels.sql](data/raw/classicmodels.sql) first. This script recreates tables in the database named `classicmodels`, so I used a separate practice instance.
2. I ran the scripts in [sql](sql/) from `01` to `06`, in order. I checked the starting counts of 122 customers, 110 products, 326 orders and 2,996 order lines. The checks in script 06 returned zero for duplicate lines, missing rows and the sales difference.
3. I exported each result marked `-- Export:` to the matching file in [data/exports](data/exports/). To repeat this in MySQL Workbench, run the full script and use the export button above each result grid. Choose CSV with a header and UTF-8 encoding. Script 05 uses the last result from the procedure call.
4. I opened the [PBIX file](powerbi/Customers%20and%20Products.pbix) in Power BI Desktop. It includes the data used for this report. To refresh it with new CSV files, open **Home → Transform data → Edit parameters**, set `ExportsFolder` to the full folder path for `data/exports`, and choose **Refresh**. An empty parameter uses the saved CSV snapshots.
5. I checked that the monthly, product and product-line files gave the same total sales and estimated profit. I also checked that each product pair appeared once and that every repeat rate and sales share stayed between 0% and 100%.
