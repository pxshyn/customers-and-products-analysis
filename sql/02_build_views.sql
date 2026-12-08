USE classicmodels;

CREATE OR REPLACE VIEW v_sales_lines AS
SELECT o.orderNumber, o.orderDate, o.status, c.customerNumber, c.country,
       p.productCode, p.productName, p.productLine, d.quantityOrdered, d.priceEach,
       d.quantityOrdered * d.priceEach AS sales_value,
       d.quantityOrdered * (d.priceEach - p.buyPrice) AS estimated_profit
FROM orders o
JOIN orderdetails d ON d.orderNumber = o.orderNumber
JOIN customers c ON c.customerNumber = o.customerNumber
JOIN products p ON p.productCode = d.productCode;

CREATE OR REPLACE VIEW v_shipped_lines AS
SELECT * FROM v_sales_lines WHERE status = 'Shipped';

CREATE OR REPLACE VIEW v_customer_line AS
SELECT productLine, customerNumber, COUNT(DISTINCT orderNumber) AS order_count,
       SUM(sales_value) AS sales_value
FROM v_shipped_lines GROUP BY productLine, customerNumber;
