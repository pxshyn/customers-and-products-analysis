USE classicmodels;

-- Export: customer_concentration.csv
WITH ranked AS (
    SELECT productLine, customerNumber, sales_value,
           ROW_NUMBER() OVER (PARTITION BY productLine ORDER BY sales_value DESC, customerNumber) AS buyer_rank
    FROM v_customer_line
)
SELECT productLine AS product_line, SUM(sales_value) AS line_sales,
       SUM(CASE WHEN buyer_rank <= 3 THEN sales_value ELSE 0 END) AS top_three_sales,
       SUM(CASE WHEN buyer_rank <= 3 THEN sales_value ELSE 0 END) / NULLIF(SUM(sales_value), 0) AS top_three_share
FROM ranked GROUP BY productLine ORDER BY top_three_share DESC, product_line;

-- Export: repeat_customers.csv
SELECT productLine AS product_line, COUNT(*) AS buyers,
       SUM(order_count >= 2) AS repeat_buyers,
       SUM(order_count >= 2) / COUNT(*) AS repeat_share
FROM v_customer_line GROUP BY productLine ORDER BY repeat_share DESC, product_line;

-- Export: product_line_markets.csv
WITH markets AS (
    SELECT productLine AS product_line, country, SUM(sales_value) AS market_sales
    FROM v_shipped_lines GROUP BY productLine, country
), ranked AS (
    SELECT m.*, market_sales / SUM(market_sales) OVER (PARTITION BY product_line) AS line_sales_share,
           ROW_NUMBER() OVER (PARTITION BY product_line ORDER BY market_sales DESC, country) AS market_rank
    FROM markets m
)
SELECT * FROM ranked WHERE market_rank <= 3 ORDER BY product_line, market_rank;
