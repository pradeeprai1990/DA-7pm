-- =====================================================
-- MySQL Day 7: JOINS Part 2 - examples
-- Topics: FULL OUTER JOIN (UNION trick), CROSS JOIN, SELF JOIN,
--         multi-table joins, join reports, NON-EQUI join,
--         ON vs WHERE trap, USING / NATURAL, row explosion
-- Uses the SAME database as Day 6: run day-6/join_dataset.sql first
-- =====================================================
USE join_practice;

-- -----------------------------------------------------
-- QUICK RECAP (Day 6)
--   INNER JOIN : matching rows only                      -> 12 employees
--   LEFT JOIN  : all left rows + matches (NULL if none)  -> 14 employees
--   RIGHT JOIN : all right rows + matches                -> 13 rows (Legal added)
-- -----------------------------------------------------

-- -----------------------------------------------------
-- 1. FULL OUTER JOIN : all rows from BOTH tables
--    MySQL has NO "FULL OUTER JOIN" keyword.
--    Trick: LEFT JOIN  UNION  RIGHT JOIN
-- -----------------------------------------------------
-- This FAILS in MySQL:
-- SELECT * FROM employees e FULL OUTER JOIN departments d ON e.dept_id = d.dept_id;

SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
UNION
SELECT e.emp_name, e.dept_id AS emp_dept, d.dept_id, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;  -- 15 rows = 12 matched + Kavya + Manish + Legal

-- UNION removes duplicate rows (the 12 matched rows came from both halves).
-- UNION ALL would keep them and give 27 rows - wrong for a full join.

-- Only the mismatches from both sides (data quality check)
SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL
UNION
SELECT e.emp_name, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;                             -- Kavya, Manish, Legal

-- -----------------------------------------------------
-- 2. CROSS JOIN : every row x every row (cartesian product)
--    no ON condition. rows = rows(A) x rows(B)
-- -----------------------------------------------------
SELECT s.size_name, c.color_name
FROM sizes s
CROSS JOIN colors c
ORDER BY s.size_name, c.color_name;                 -- 3 x 3 = 9 T-shirt variants

-- Real use: a report grid of every department x every grade,
-- so that "0" combinations are visible too
SELECT d.dept_name, g.grade
FROM departments d
CROSS JOIN salary_grades g
ORDER BY d.dept_name, g.grade;                      -- 6 x 4 = 24 rows

-- Careful: forgetting the ON condition = accidental CROSS JOIN
-- SELECT * FROM employees, departments;            -- 14 x 6 = 84 rows (wrong!)

-- -----------------------------------------------------
-- 3. SELF JOIN : join a table to ITSELF (aliases are compulsory)
--    employees.manager_id points to employees.emp_id
-- -----------------------------------------------------
SELECT emp.emp_name  AS employee,
       mgr.emp_name  AS manager
FROM employees emp
JOIN employees mgr ON emp.manager_id = mgr.emp_id
ORDER BY mgr.emp_name;                              -- 13 rows (Rajesh has no manager)

-- LEFT self join so the top boss also appears
SELECT emp.emp_name AS employee,
       IFNULL(mgr.emp_name, 'Top Boss') AS manager
FROM employees emp
LEFT JOIN employees mgr ON emp.manager_id = mgr.emp_id
ORDER BY emp.emp_id;                                -- 14 rows

-- How many people report to each manager?
SELECT mgr.emp_name AS manager, COUNT(*) AS team_size
FROM employees emp
JOIN employees mgr ON emp.manager_id = mgr.emp_id
GROUP BY mgr.emp_name
ORDER BY team_size DESC;                            -- Rajesh 6, Rohit 3, Aarav 2, Priya 1, Vikram 1

-- Employees who earn MORE than their manager
SELECT emp.emp_name, emp.salary, mgr.emp_name AS manager, mgr.salary AS manager_salary
FROM employees emp
JOIN employees mgr ON emp.manager_id = mgr.emp_id
WHERE emp.salary > mgr.salary;                      -- Neha Gupta (101000 > Rohit 98000)

-- Employees who joined BEFORE their manager
SELECT emp.emp_name, emp.join_date, mgr.emp_name AS manager, mgr.join_date AS manager_join
FROM employees emp
JOIN employees mgr ON emp.manager_id = mgr.emp_id
WHERE emp.join_date < mgr.join_date;               -- Neha (2018) joined before Rohit (2019)

-- Pairs of employees in the same city (a < b removes duplicates and self-pairs)
SELECT a.emp_name AS employee_1, b.emp_name AS employee_2, a.city
FROM employees a
JOIN employees b ON a.city = b.city AND a.emp_id < b.emp_id
ORDER BY a.city;                                    -- 6 pairs

-- -----------------------------------------------------
-- 4. MULTI-TABLE JOIN : chain joins one after another
--    customers -> orders -> order_items -> products
-- -----------------------------------------------------
SELECT o.order_id, c.customer_name, p.product_name,
       oi.quantity, p.price,
       oi.quantity * p.price AS line_amount
FROM orders o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
ORDER BY o.order_id;                                -- 19 rows (order 1012 drops: customer 999)

-- Add the salesperson (5 tables). LEFT JOIN keeps online orders (emp_id NULL)
SELECT o.order_id, c.customer_name, p.product_name,
       IFNULL(e.emp_name, 'Online') AS sold_by,
       oi.quantity * p.price AS line_amount
FROM orders o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
LEFT JOIN employees e ON o.emp_id    = e.emp_id
ORDER BY o.order_id;                                -- 19 rows

-- Order total (bill amount) for every order
SELECT o.order_id, c.customer_name, o.status,
       SUM(oi.quantity * p.price) AS order_total
FROM orders o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
GROUP BY o.order_id, c.customer_name, o.status
ORDER BY order_total DESC;                          -- 14 orders

-- -----------------------------------------------------
-- 5. BUSINESS REPORTS with JOIN + GROUP BY  (only non-cancelled/returned sales)
-- -----------------------------------------------------
-- Revenue by category
SELECT p.category,
       SUM(oi.quantity)           AS units_sold,
       SUM(oi.quantity * p.price) AS revenue
FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY p.category
ORDER BY revenue DESC;                              -- Laptops on top

-- Top 3 customers by spend
SELECT c.customer_name, c.city,
       SUM(oi.quantity * p.price) AS total_spend
FROM customers c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY total_spend DESC
LIMIT 3;                                            -- Rahul 66684, Ritu 54388, Simran 52990

-- Salesperson performance (store sales only) with their department
SELECT e.emp_name, d.dept_name,
       COUNT(DISTINCT o.order_id)  AS orders_handled,
       SUM(oi.quantity * p.price)  AS sales_value
FROM employees e
JOIN departments d  ON e.dept_id     = d.dept_id
JOIN orders      o  ON o.emp_id      = e.emp_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY e.emp_id, e.emp_name, d.dept_name
ORDER BY sales_value DESC;                          -- Aarav, Amit, Arjun

-- Monthly revenue (JOIN + date function)
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       COUNT(DISTINCT o.order_id)         AS orders,
       SUM(oi.quantity * p.price)         AS revenue
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY order_month
ORDER BY order_month;                               -- 2025-01 .. 2025-04

-- -----------------------------------------------------
-- 6. NON-EQUI JOIN : join condition is not "=" (BETWEEN, >, <)
-- -----------------------------------------------------
SELECT e.emp_name, e.salary, g.grade
FROM employees e
JOIN salary_grades g
    ON e.salary BETWEEN g.min_salary AND g.max_salary
ORDER BY e.salary DESC;                             -- 14 rows, each with a grade

-- Headcount per grade
SELECT g.grade, COUNT(e.emp_id) AS employees
FROM salary_grades g
LEFT JOIN employees e
    ON e.salary BETWEEN g.min_salary AND g.max_salary
GROUP BY g.grade
ORDER BY g.grade;                                   -- A 3, B 3, C 6, D 2

-- -----------------------------------------------------
-- 7. TRAP: filter in ON vs filter in WHERE (with LEFT JOIN)
-- -----------------------------------------------------
-- Goal: ALL customers, and their DELIVERED orders count

-- WRONG: WHERE runs after the join and throws away the NULL rows
SELECT c.customer_name, COUNT(o.order_id) AS delivered_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name;            -- only 7 customers, the 0s vanished

-- RIGHT: put the filter on the right table inside ON
SELECT c.customer_name, COUNT(o.order_id) AS delivered_orders
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
   AND o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name;            -- all 12 customers

-- Rule: with LEFT JOIN, a WHERE on the RIGHT table turns it into an INNER JOIN.

-- -----------------------------------------------------
-- 8. USING and NATURAL JOIN (short-cuts)
-- -----------------------------------------------------
-- USING: when the join column has the SAME name in both tables
SELECT emp_name, dept_id, dept_name
FROM employees
JOIN departments USING (dept_id);                   -- 12 rows, dept_id printed once

-- NATURAL JOIN joins on ALL columns with the same name - risky!
SELECT emp_name, dept_name
FROM employees
NATURAL JOIN departments;                           -- works today (only dept_id is common)
-- If someone later adds a "city" column to departments, NATURAL JOIN
-- silently starts matching on city too. Prefer ON in real projects.

-- -----------------------------------------------------
-- 9. TRAP: row explosion (joining two "many" tables)
-- -----------------------------------------------------
-- Customer 101 has 3 orders. Each order has items.
-- Summing a value from the "one" side after joining the "many" side repeats it.
SELECT c.customer_name, COUNT(*) AS rows_after_join
FROM customers c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE c.customer_id = 101
GROUP BY c.customer_name;                           -- 4 rows, but only 3 orders!

-- Fix: count DISTINCT ids when you join a one-to-many table
SELECT c.customer_name,
       COUNT(DISTINCT o.order_id) AS total_orders,
       COUNT(*)                   AS total_items
FROM customers c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE c.customer_id = 101
GROUP BY c.customer_name;                           -- 3 orders, 4 items


-- =====================================================
-- PRACTICE QUESTIONS (Day 7) - try before looking at answers
-- =====================================================
-- Q1. Show every customer and every order in one list, including customers
--     with no orders AND orders with no valid customer (FULL OUTER JOIN).
-- Q2. List every employee with their manager's name and manager's department.
-- Q3. Show a full bill: order_id, customer, product, qty, price, line amount
--     for order 1011 only.
-- Q4. Which city's customers spent the most (delivered orders only)?
-- Q5. For every product, show units sold (0 if never sold).
-- Q6. Show each employee's salary grade and department name, including Kavya.
-- Q7. Generate all product x size combinations for the Accessories category.

-- ---------------- ANSWERS ----------------
-- A1
SELECT c.customer_id, c.customer_name, o.order_id
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
UNION
SELECT c.customer_id, c.customer_name, o.order_id
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;  -- 18 rows

-- A2
SELECT emp.emp_name AS employee, mgr.emp_name AS manager, d.dept_name AS manager_dept
FROM employees emp
JOIN employees   mgr ON emp.manager_id = mgr.emp_id
JOIN departments d   ON mgr.dept_id    = d.dept_id;    -- 13 rows

-- A3
SELECT o.order_id, c.customer_name, p.product_name, oi.quantity, p.price,
       oi.quantity * p.price AS line_amount
FROM orders o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.order_id = 1011;                              -- 2 lines: HP Laptop + 2 mouse

-- A4
SELECT c.city, SUM(oi.quantity * p.price) AS total_spend
FROM customers c
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
WHERE o.status = 'Delivered'
GROUP BY c.city
ORDER BY total_spend DESC
LIMIT 1;                                              -- Delhi 66684

-- A5
SELECT p.product_name, IFNULL(SUM(oi.quantity), 0) AS units_sold
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC;                             -- 10 rows, JBL & Canon = 0

-- A6
SELECT e.emp_name, IFNULL(d.dept_name, 'Not Assigned') AS dept_name, g.grade
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
JOIN salary_grades    g ON e.salary BETWEEN g.min_salary AND g.max_salary;  -- 14 rows

-- A7
SELECT p.product_name, s.size_name
FROM products p
CROSS JOIN sizes s
WHERE p.category = 'Accessories';                     -- 2 products x 3 sizes = 6 rows
