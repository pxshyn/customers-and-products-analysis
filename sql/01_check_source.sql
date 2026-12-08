USE classicmodels;

SELECT 'customers' AS source_table, COUNT(*) AS rows_found FROM customers
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'orderdetails', COUNT(*) FROM orderdetails
UNION ALL SELECT 'products', COUNT(*) FROM products;

SELECT status, COUNT(*) AS orders, MIN(orderDate) AS first_order, MAX(orderDate) AS last_order
FROM orders GROUP BY status ORDER BY orders DESC;

SELECT MIN(quantityOrdered) AS min_units, MAX(quantityOrdered) AS max_units,
       MIN(priceEach) AS min_price, ROUND(AVG(priceEach), 2) AS average_line_unit_price
FROM orderdetails;

SELECT COUNT(*) AS invalid_lines
FROM orderdetails d
LEFT JOIN orders o ON o.orderNumber = d.orderNumber
LEFT JOIN products p ON p.productCode = d.productCode
LEFT JOIN customers c ON c.customerNumber = o.customerNumber
WHERE o.orderNumber IS NULL OR p.productCode IS NULL OR c.customerNumber IS NULL
   OR d.quantityOrdered <= 0 OR d.priceEach IS NULL OR p.buyPrice IS NULL;
