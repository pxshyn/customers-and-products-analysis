USE classicmodels;

-- Export: monthly_sales.csv
SELECT CAST(DATE_FORMAT(orderDate, '%Y-%m-01') AS DATE) AS month_start,
       COUNT(DISTINCT orderNumber) AS shipped_orders, SUM(sales_value) AS sales_value,
       SUM(estimated_profit) AS estimated_profit
FROM v_shipped_lines GROUP BY month_start ORDER BY month_start;

-- Export: product_line_performance.csv
WITH line_totals AS (
    SELECT productLine AS product_line, SUM(sales_value) AS sales_value,
           SUM(estimated_profit) AS estimated_profit
    FROM v_shipped_lines GROUP BY productLine
)
SELECT product_line, sales_value, estimated_profit,
       sales_value / NULLIF(SUM(sales_value) OVER (), 0) AS sales_share,
       estimated_profit / NULLIF(SUM(estimated_profit) OVER (), 0) AS profit_share,
       estimated_profit / NULLIF(sales_value, 0) AS margin
FROM line_totals ORDER BY sales_value DESC, product_line;

-- Export: product_performance.csv
WITH product_totals AS (
    SELECT p.productCode AS product_code, p.productName AS product_name,
           p.productLine AS product_line, p.quantityInStock AS stock_units,
           COALESCE(SUM(s.quantityOrdered), 0) AS units_sold,
           COALESCE(SUM(s.sales_value), 0) AS sales_value,
           COALESCE(SUM(s.estimated_profit), 0) AS estimated_profit
    FROM products p LEFT JOIN v_shipped_lines s ON p.productCode = s.productCode
    GROUP BY p.productCode, p.productName, p.productLine, p.quantityInStock
), ranked AS (
    SELECT t.*, estimated_profit / NULLIF(sales_value, 0) AS margin,
           SUM(estimated_profit) OVER () / NULLIF(SUM(sales_value) OVER (), 0) AS portfolio_margin,
           ROW_NUMBER() OVER (ORDER BY units_sold DESC, product_code) AS volume_rank,
           ROW_NUMBER() OVER (PARTITION BY (units_sold = 0) ORDER BY units_sold, product_code) AS low_rank
    FROM product_totals t
)
SELECT product_code, product_name, product_line, stock_units, units_sold, sales_value,
       estimated_profit, margin, portfolio_margin, volume_rank,
       CASE WHEN units_sold = 0 THEN 'No shipped sales'
            WHEN low_rank <= 10 THEN 'Slow seller' ELSE 'Other' END AS demand_group,
       CASE WHEN volume_rank <= 10 AND margin < portfolio_margin THEN 1 ELSE 0 END AS review_price
FROM ranked ORDER BY volume_rank;
