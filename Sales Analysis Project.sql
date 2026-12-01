-- ============================================================
-- PROJECT: Sales Data Analysis Using MySQL
-- AUTHOR: Mohamed Yasin
-- MYSQL VERSION: MySQL 8.0+
-- DESCRIPTION: Retail sales analysis using joins, aggregates,
--              subqueries, CTEs, window functions and views.
-- ============================================================

-- 1. DATABASE SETUP
DROP DATABASE IF EXISTS SalesAnalysis;
CREATE DATABASE SalesAnalysis;
USE SalesAnalysis;

-- 2. TABLE CREATION
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    gender VARCHAR(10)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Items (
    item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- 3. INSERT SAMPLE DATA
INSERT INTO Customers (customer_id, customer_name, city, gender) VALUES
(1, 'Arun', 'Chennai', 'Male'),
(2, 'Rahul', 'Pondicherry', 'Male'),
(3, 'Priya', 'Bangalore', 'Female'),
(4, 'Divya', 'Chennai', 'Female'),
(5, 'Kumar', 'Hyderabad', 'Male'),
(6, 'Meena', 'Coimbatore', 'Female'),
(7, 'Sanjay', 'Bangalore', 'Male'),
(8, 'Anitha', 'Pondicherry', 'Female'),
(9, 'Vikram', 'Chennai', 'Male'),
(10, 'Kavya', 'Hyderabad', 'Female');

INSERT INTO Products (product_id, product_name, category, price) VALUES
(101, 'Laptop', 'Electronics', 55000.00),
(102, 'Mobile', 'Electronics', 20000.00),
(103, 'Headphones', 'Accessories', 1500.00),
(104, 'Keyboard', 'Accessories', 1000.00),
(105, 'Monitor', 'Electronics', 12000.00),
(106, 'Mouse', 'Accessories', 700.00),
(107, 'Printer', 'Electronics', 8500.00),
(108, 'USB Drive', 'Accessories', 500.00);

INSERT INTO Orders (order_id, customer_id, order_date, order_status) VALUES
(1001, 1, '2026-01-05', 'Delivered'),
(1002, 2, '2026-01-08', 'Delivered'),
(1003, 3, '2026-01-10', 'Delivered'),
(1004, 1, '2026-01-15', 'Delivered'),
(1005, 4, '2026-01-20', 'Delivered'),
(1006, 5, '2026-02-02', 'Delivered'),
(1007, 6, '2026-02-05', 'Delivered'),
(1008, 7, '2026-02-11', 'Cancelled'),
(1009, 8, '2026-02-15', 'Delivered'),
(1010, 9, '2026-02-18', 'Delivered'),
(1011, 10, '2026-03-01', 'Delivered'),
(1012, 2, '2026-03-04', 'Delivered'),
(1013, 3, '2026-03-09', 'Delivered'),
(1014, 4, '2026-03-12', 'Pending'),
(1015, 5, '2026-03-18', 'Delivered');

INSERT INTO Order_Items (item_id, order_id, product_id, quantity, unit_price) VALUES
(1, 1001, 101, 1, 55000.00),
(2, 1001, 103, 2, 1500.00),
(3, 1002, 102, 1, 20000.00),
(4, 1002, 106, 2, 700.00),
(5, 1003, 104, 2, 1000.00),
(6, 1003, 108, 3, 500.00),
(7, 1004, 105, 1, 12000.00),
(8, 1004, 103, 1, 1500.00),
(9, 1005, 101, 1, 55000.00),
(10, 1005, 106, 1, 700.00),
(11, 1006, 107, 1, 8500.00),
(12, 1006, 108, 5, 500.00),
(13, 1007, 102, 1, 20000.00),
(14, 1008, 101, 1, 55000.00),
(15, 1009, 103, 3, 1500.00),
(16, 1010, 105, 2, 12000.00),
(17, 1011, 106, 4, 700.00),
(18, 1012, 102, 1, 20000.00),
(19, 1013, 107, 2, 8500.00),
(20, 1014, 104, 1, 1000.00),
(21, 1015, 101, 1, 55000.00),
(22, 1015, 108, 2, 500.00);

-- ============================================================
-- 4. BASIC DATA EXPLORATION
-- ============================================================

-- Q1. Display all customers.
SELECT * FROM Customers;

-- Q2. Display all products from highest to lowest price.
SELECT *
FROM Products
ORDER BY price DESC;

-- Q3. Count customers, products and orders.
SELECT COUNT(*) AS total_customers FROM Customers;
SELECT COUNT(*) AS total_products FROM Products;
SELECT COUNT(*) AS total_orders FROM Orders;

-- Q4. Find customers from Chennai.
SELECT *
FROM Customers
WHERE city = 'Chennai';

-- ============================================================
-- 5. INTERMEDIATE SQL ANALYSIS
-- ============================================================

-- Q5. Calculate revenue from delivered orders only.
SELECT
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered';

-- Q6. Find revenue by product.
SELECT
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS product_revenue
FROM Products p
JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.product_id, p.product_name
ORDER BY product_revenue DESC;

-- Q7. Find revenue by product category.
SELECT
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue
FROM Products p
JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q8. Count delivered orders placed by each customer.
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS delivered_orders
FROM Customers c
LEFT JOIN Orders o
    ON c.customer_id = o.customer_id
    AND o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY delivered_orders DESC, c.customer_name;

-- Q9. Find customers who placed more than one delivered order.
SELECT
    c.customer_name,
    COUNT(o.order_id) AS delivered_orders
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1;

-- Q10. Find monthly delivered revenue.
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_revenue
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- Q11. Find the highest-value delivered order.
SELECT
    o.order_id,
    c.customer_name,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS order_value
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY o.order_id, c.customer_name
ORDER BY order_value DESC
LIMIT 1;

-- Q12. Find products priced above the average product price (subquery).
SELECT product_name, category, price
FROM Products
WHERE price > (SELECT AVG(price) FROM Products)
ORDER BY price DESC;

-- Q13. Find customers who have never placed an order.
SELECT c.customer_id, c.customer_name
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Q14. Compare order statuses.
SELECT
    order_status,
    COUNT(*) AS number_of_orders
FROM Orders
GROUP BY order_status
ORDER BY number_of_orders DESC;

-- ============================================================
-- 6. ADVANCED-INTERMEDIATE SQL: CTE AND WINDOW FUNCTION
-- ============================================================

-- Q15. Rank products by delivered revenue using a window function.
WITH ProductRevenue AS (
    SELECT
        p.product_id,
        p.product_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM Products p
    JOIN Order_Items oi ON p.product_id = oi.product_id
    JOIN Orders o ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY p.product_id, p.product_name
)
SELECT
    product_name,
    ROUND(revenue, 2) AS revenue,
    DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM ProductRevenue
ORDER BY revenue_rank;

-- Q16. Calculate running monthly revenue.
WITH MonthlyRevenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM Orders o
    JOIN Order_Items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(revenue) OVER (ORDER BY sales_month),
        2
    ) AS running_revenue
FROM MonthlyRevenue
ORDER BY sales_month;

-- ============================================================
-- 7. CREATE A VIEW FOR REUSABLE SALES REPORTING
-- ============================================================

CREATE VIEW DeliveredSalesDetails AS
SELECT
    o.order_id,
    o.order_date,
    c.customer_name,
    c.city,
    p.product_name,
    p.category,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_revenue
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered';

-- View the report.
SELECT * FROM DeliveredSalesDetails;

-- Q17. Use the view to summarize revenue by city.
SELECT
    city,
    ROUND(SUM(line_revenue), 2) AS city_revenue
FROM DeliveredSalesDetails
GROUP BY city
ORDER BY city_revenue DESC;

-- ============================================================
-- 8. FINAL VALIDATION
-- ============================================================

-- Check table row counts.
SELECT 'Customers' AS table_name, COUNT(*) AS row_count FROM Customers
UNION ALL
SELECT 'Products', COUNT(*) FROM Products
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Order_Items', COUNT(*) FROM Order_Items;

-- End of project.
