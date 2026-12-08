-- =====================================================
-- MySQL Day 6: JOINS Part 1 - examples
-- Topics: why joins, keys, aliases, INNER JOIN, LEFT JOIN,
--         RIGHT JOIN, finding missing rows, joins + GROUP BY
-- Run join_dataset.sql first
-- =====================================================
USE join_practice;

-- -----------------------------------------------------
-- 0. THE PROBLEM: data lives in separate tables
--    employees only stores dept_id (a number), not the department name
-- -----------------------------------------------------
SELECT emp_id, emp_name, dept_id FROM employees;   -- 14 rows, dept_id = 10, 20 ...
SELECT dept_id, dept_name FROM departments;         -- 6 rows, 10 = Sales ...

-- Question: "Show every employee with their department NAME"
-- -> we must JOIN the two tables on the common column dept_id

-- -----------------------------------------------------
-- 1. KEYS
--    PRIMARY KEY  = unique id of a row          (departments.dept_id)
--    FOREIGN KEY  = column that points to a PK  (employees.dept_id)
--    The JOIN condition almost always is:  FK = PK
-- -----------------------------------------------------

-- -----------------------------------------------------
-- 2. INNER JOIN : only rows that MATCH in both tables
-- -----------------------------------------------------
SELECT employees.emp_name, departments.dept_name
FROM employees
INNER JOIN departments
    ON employees.dept_id = departments.dept_id;     -- 12 rows

-- Same query with table ALIASES (e, d) - shorter and the standard style
SELECT e.emp_id, e.emp_name, d.dept_name, d.location, e.salary
FROM employees AS e
INNER JOIN departments AS d
    ON e.dept_id = d.dept_id;                       -- 12 rows

-- JOIN alone means INNER JOIN
SELECT e.emp_name, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;        -- 12 rows

-- Who went missing?  14 employees but only 12 rows:
--   Kavya Iyer   (dept_id NULL - NULL never equals anything)
--   Manish Yadav (dept_id 70   - no department 70)
-- And Legal (60) is missing too, because nobody works there.

-- Ambiguous column error: both tables have dept_id
-- SELECT dept_id, emp_name FROM employees e JOIN departments d ON e.dept_id = d.dept_id;
-- ERROR 1052: Column 'dept_id' in field list is ambiguous  -> write e.dept_id

-- -----------------------------------------------------
-- 3. INNER JOIN + WHERE + ORDER BY
-- -----------------------------------------------------
-- IT department employees, highest salary first
SELECT e.emp_name, d.dept_name, e.salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_name = 'IT'
ORDER BY e.salary DESC;                             -- Neha, Rohit, Karan

-- Employees who work in a city different from their department's location
SELECT e.emp_name, e.city AS emp_city, d.dept_name, d.location AS dept_city
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
WHERE e.city <> d.location;                         -- Karan (Indore), Arjun (Gurugram)

-- -----------------------------------------------------
-- 4. INNER JOIN on customers and orders
-- -----------------------------------------------------
SELECT o.order_id, o.order_date, c.customer_name, c.city, o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_id;                                -- 14 rows (order 1012 has customer 999)

-- Delivered orders from Delhi customers
SELECT o.order_id, c.customer_name, o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.city = 'Delhi' AND o.status = 'Delivered';  -- 1001, 1003, 1014 (Rahul)

-- -----------------------------------------------------
-- 5. LEFT JOIN : ALL rows from the LEFT table
--                + matching rows from the right table
--                + NULL where there is no match
-- -----------------------------------------------------
SELECT e.emp_id, e.emp_name, e.dept_id, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.emp_id;                                  -- 14 rows, Kavya & Manish get NULL dept_name

-- Show 'Not Assigned' instead of NULL
SELECT e.emp_name,
       IFNULL(d.dept_name, 'Not Assigned') AS dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;   -- 14 rows

-- All customers and their orders (customers with no order still appear)
SELECT c.customer_id, c.customer_name, o.order_id, o.order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id;                             -- 17 rows (14 matched + 3 with NULL order)

-- -----------------------------------------------------
-- 6. LEFT JOIN + IS NULL : find rows that have NO match  (most used in real jobs!)
-- -----------------------------------------------------
-- Customers who never placed an order
SELECT c.customer_id, c.customer_name, c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;                           -- 109 Gaurav, 110 Lakshmi, 111 Nikhil

-- Products that were never sold
SELECT p.product_id, p.product_name, p.category
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.item_id IS NULL;                           -- 9 JBL Flip 6, 10 Canon PIXMA G3000

-- Employees whose department is missing / invalid
SELECT e.emp_id, e.emp_name, e.dept_id
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL;                            -- 13 Kavya (NULL), 14 Manish (70)

-- -----------------------------------------------------
-- 7. RIGHT JOIN : ALL rows from the RIGHT table
-- -----------------------------------------------------
SELECT e.emp_name, d.dept_id, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_id;                                 -- 13 rows, Legal shows with NULL emp_name

-- Departments with no employees
SELECT d.dept_id, d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;                             -- 60 Legal

-- A RIGHT JOIN is just a LEFT JOIN with the tables swapped.
-- This gives the SAME 13 rows as above:
SELECT e.emp_name, d.dept_id, d.dept_name
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
ORDER BY d.dept_id;

-- Orders whose customer does not exist anymore
SELECT o.order_id, o.customer_id, o.order_date
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;                        -- 1012 (customer 999)

-- -----------------------------------------------------
-- 8. JOIN + GROUP BY : reports across tables
-- -----------------------------------------------------
-- Employees and average salary per department (only departments with staff)
SELECT d.dept_name,
       COUNT(*)               AS total_employees,
       ROUND(AVG(e.salary),0) AS avg_salary
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY total_employees DESC;                      -- Sales 4, IT 3, Marketing 2, Finance 2, HR 1

-- Every department INCLUDING Legal with 0 employees
-- Use COUNT(e.emp_id), not COUNT(*):
-- COUNT(*) counts the NULL row too and would show Legal = 1 (wrong)
SELECT d.dept_name,
       COUNT(e.emp_id) AS total_employees
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY total_employees DESC;                      -- ... Legal 0

-- Number of orders per customer (including customers with 0 orders)
SELECT c.customer_name,
       COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_orders DESC;                         -- Rahul 3 at top, 3 customers with 0

-- Departments with more than 2 employees (HAVING after a JOIN)
SELECT d.dept_name, COUNT(*) AS total_employees
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_name
HAVING COUNT(*) > 2;                                -- Sales 4, IT 3


-- =====================================================
-- PRACTICE QUESTIONS (Day 6) - try before looking at answers
-- =====================================================
-- Q1. Show order_id, order_date and customer_name for every order (INNER JOIN).
-- Q2. Show each employee's name, salary and department location.
-- Q3. List all products with the order_ids they appear in; unsold products must also appear.
-- Q4. Find customers from any city who have NOT ordered anything.
-- Q5. Count how many orders each status has for customers from Delhi or Mumbai.
-- Q6. Show every department and the total salary paid in it (0 for Legal).
-- Q7. Which orders were placed online (no salesperson)? Show customer name too.
-- Q8. Find the total quantity sold for each product (only products that sold).

-- ---------------- ANSWERS ----------------
-- A1
SELECT o.order_id, o.order_date, c.customer_name
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;  -- 14 rows

-- A2
SELECT e.emp_name, e.salary, d.location
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;        -- 12 rows

-- A3
SELECT p.product_name, oi.order_id
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
ORDER BY p.product_id;                              -- 22 rows (20 sold lines + 2 unsold)

-- A4
SELECT c.customer_name, c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;                           -- 3 rows

-- A5
SELECT o.status, COUNT(*) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.city IN ('Delhi', 'Mumbai')
GROUP BY o.status;                                  -- Delivered 4, Cancelled 1

-- A6
SELECT d.dept_name, IFNULL(SUM(e.salary), 0) AS total_salary
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_name;                               -- 6 rows, Legal 0

-- A7
SELECT o.order_id, c.customer_name, o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.emp_id IS NULL;                             -- 1007, 1010, 1013

-- A8
SELECT p.product_name, SUM(oi.quantity) AS total_qty
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_qty DESC;                            -- 8 rows, boAt Airdopes 141 = 5
