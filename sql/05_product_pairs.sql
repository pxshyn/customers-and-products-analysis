USE classicmodels;

DROP PROCEDURE IF EXISTS report_product_pairs;
DELIMITER $$
CREATE PROCEDURE report_product_pairs(IN min_shared_orders INT)
BEGIN
    IF min_shared_orders IS NULL OR min_shared_orders < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Use a positive minimum order count';
    END IF;
    WITH appearances AS (
        SELECT productCode, COUNT(*) AS orders_with_product
        FROM v_shipped_lines GROUP BY productCode
    ), pairs AS (
        SELECT a.productCode AS code_a, b.productCode AS code_b, COUNT(*) AS shared_orders
        FROM v_shipped_lines a
        JOIN v_shipped_lines b ON b.orderNumber = a.orderNumber AND a.productCode < b.productCode
        GROUP BY a.productCode, b.productCode HAVING COUNT(*) >= min_shared_orders
    )
    SELECT q.code_a, pa.productName AS product_a, q.code_b, pb.productName AS product_b,
           q.shared_orders, a.orders_with_product AS orders_a, b.orders_with_product AS orders_b,
           q.shared_orders / a.orders_with_product AS b_given_a,
           q.shared_orders / b.orders_with_product AS a_given_b
    FROM pairs q JOIN appearances a ON a.productCode = q.code_a
    JOIN appearances b ON b.productCode = q.code_b
    JOIN products pa ON pa.productCode = q.code_a JOIN products pb ON pb.productCode = q.code_b
    ORDER BY q.shared_orders DESC, q.code_a, q.code_b;
END$$
DELIMITER ;

SET @minimum_orders = 3;
-- Export: product_pairs.csv
CALL report_product_pairs(@minimum_orders);
