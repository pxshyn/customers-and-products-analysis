USE classicmodels;

-- All checks return zero for a valid build.
SELECT 'duplicate shipped lines' AS check_name, COUNT(*) AS failures
FROM (SELECT orderNumber, productCode FROM v_shipped_lines
      GROUP BY orderNumber, productCode HAVING COUNT(*) <> 1) bad
UNION ALL
SELECT 'lost or extra joined rows', ABS((SELECT COUNT(*) FROM v_sales_lines) - (SELECT COUNT(*) FROM orderdetails))
UNION ALL
SELECT 'shipped sales difference in cents',
       ABS((SELECT SUM(sales_value) FROM v_shipped_lines) -
           (SELECT SUM(d.quantityOrdered * d.priceEach) FROM orderdetails d
            WHERE EXISTS (SELECT 1 FROM orders o WHERE o.orderNumber = d.orderNumber AND o.status = 'Shipped'))) * 100
UNION ALL
SELECT 'catalog products missing a product line', COUNT(*) FROM products p
WHERE NOT EXISTS (SELECT 1 FROM productlines l WHERE l.productLine = p.productLine);

-- Inspect access paths for counting pairs in one order.
EXPLAIN SELECT a.productCode, b.productCode FROM orderdetails a
JOIN orderdetails b ON a.orderNumber = b.orderNumber AND a.productCode < b.productCode;
