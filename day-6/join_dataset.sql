-- =====================================================
-- MySQL Day 6 & Day 7: JOINS - practice dataset
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- Business: "ShopKart" - an Indian electronics retail company
-- Used on BOTH days (Day 6 = Joins Part 1, Day 7 = Joins Part 2)
-- =====================================================

CREATE DATABASE IF NOT EXISTS join_practice;
USE join_practice;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS salary_grades;
DROP TABLE IF EXISTS sizes;
DROP TABLE IF EXISTS colors;

-- NOTE: No FOREIGN KEY constraints on purpose.
-- Real-world data often has "orphan" rows (ids that do not match anything).
-- That is exactly what INNER vs LEFT vs RIGHT JOIN will show us.

-- -----------------------------------------------------
-- 1) departments : 6 rows
--    Legal (60) has NO employees  -> shows up in RIGHT JOIN
-- -----------------------------------------------------
CREATE TABLE departments (
    dept_id    INT PRIMARY KEY,
    dept_name  VARCHAR(30),
    location   VARCHAR(30)
);

INSERT INTO departments VALUES
    (10, 'Sales',     'Delhi'),
    (20, 'Marketing', 'Mumbai'),
    (30, 'IT',        'Pune'),
    (40, 'HR',        'Jaipur'),
    (50, 'Finance',   'Bengaluru'),
    (60, 'Legal',     'Delhi');          -- no employee works here yet

-- -----------------------------------------------------
-- 2) employees : 14 rows
--    dept_id    -> departments.dept_id
--    manager_id -> employees.emp_id   (same table = SELF JOIN)
--    emp 13 Kavya  : dept_id is NULL (not assigned yet)
--    emp 14 Manish : dept_id 70 does not exist in departments
--    emp 1  Rajesh : manager_id is NULL (he is the top boss)
-- -----------------------------------------------------
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    emp_name    VARCHAR(40),
    dept_id     INT,
    manager_id  INT,
    salary      DECIMAL(10,2),
    city        VARCHAR(30),
    join_date   DATE
);

INSERT INTO employees VALUES
    (1,  'Rajesh Mehta',   10,   NULL, 150000.00, 'Delhi',     '2015-04-01'),
    (2,  'Aarav Sharma',   10,   1,     55000.00, 'Delhi',     '2021-04-12'),
    (3,  'Priya Verma',    20,   1,     62000.00, 'Mumbai',    '2020-07-01'),
    (4,  'Rohit Kumar',    30,   1,     98000.00, 'Pune',      '2019-03-01'),
    (5,  'Sneha Patel',    40,   1,     48000.00, 'Jaipur',    '2022-03-10'),
    (6,  'Amit Singh',     10,   2,     41000.00, 'Delhi',     '2023-06-05'),
    (7,  'Neha Gupta',     30,   4,    101000.00, 'Pune',      '2018-11-20'),
    (8,  'Vikram Rao',     50,   1,     67000.00, 'Bengaluru', '2020-02-28'),
    (9,  'Anjali Mishra',  20,   3,     45000.00, 'Mumbai',    '2024-01-08'),
    (10, 'Karan Joshi',    30,   4,     83000.00, 'Indore',     '2021-09-17'),
    (11, 'Pooja Nair',     50,   8,     59000.00, 'Bengaluru', '2022-12-01'),
    (12, 'Arjun Reddy',    10,   2,     38000.00, 'Gurugram',  '2024-05-20'),
    (13, 'Kavya Iyer',     NULL, 1,     35000.00, 'Chennai',   '2025-01-06'),
    (14, 'Manish Yadav',   70,   4,     52000.00, 'Noida',     '2023-09-11');

-- -----------------------------------------------------
-- 3) salary_grades : 4 rows  (Day 7 - NON-EQUI JOIN with BETWEEN)
-- -----------------------------------------------------
CREATE TABLE salary_grades (
    grade       CHAR(1) PRIMARY KEY,
    min_salary  DECIMAL(10,2),
    max_salary  DECIMAL(10,2)
);

INSERT INTO salary_grades VALUES
    ('D',      0.00,  39999.99),
    ('C',  40000.00,  59999.99),
    ('B',  60000.00,  89999.99),
    ('A',  90000.00, 999999.99);

-- -----------------------------------------------------
-- 4) customers : 12 rows
--    109, 110, 111 have NEVER placed an order
-- -----------------------------------------------------
CREATE TABLE customers (
    customer_id    INT PRIMARY KEY,
    customer_name  VARCHAR(40),
    city           VARCHAR(30),
    signup_date    DATE
);

INSERT INTO customers VALUES
    (101, 'Rahul Khanna',   'Delhi',      '2024-06-10'),
    (102, 'Simran Kaur',    'Chandigarh', '2024-07-22'),
    (103, 'Imran Sheikh',   'Mumbai',     '2024-08-05'),
    (104, 'Divya Menon',    'Kochi',      '2024-08-19'),
    (105, 'Suresh Patil',   'Pune',       '2024-09-02'),
    (106, 'Meera Joshi',    'Jaipur',     '2024-09-15'),
    (107, 'Farhan Ali',     'Lucknow',    '2024-10-01'),
    (108, 'Tanvi Desai',    'Ahmedabad',  '2024-10-20'),
    (109, 'Gaurav Bansal',  'Delhi',      '2024-11-11'),   -- no orders
    (110, 'Lakshmi Rao',    'Hyderabad',  '2024-12-03'),   -- no orders
    (111, 'Nikhil Jain',    'Indore',     '2025-01-14'),   -- no orders
    (112, 'Ritu Saxena',    'Bhopal',     '2025-02-01');

-- -----------------------------------------------------
-- 5) products : 10 rows
--    9 (JBL Flip 6) and 10 (Canon Printer) were NEVER sold
-- -----------------------------------------------------
CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(40),
    category      VARCHAR(20),
    price         DECIMAL(10,2)
);

INSERT INTO products VALUES
    (1,  'Samsung Galaxy M14',    'Mobiles',      13999.00),
    (2,  'Redmi Note 13',         'Mobiles',      17999.00),
    (3,  'boAt Airdopes 141',     'Accessories',   1299.00),
    (4,  'HP Laptop 15s',         'Laptops',      52990.00),
    (5,  'Lenovo IdeaPad Slim 3', 'Laptops',      47990.00),
    (6,  'Logitech M235 Mouse',   'Accessories',    699.00),
    (7,  'Mi Smart Band 8',       'Wearables',     2999.00),
    (8,  'Noise ColorFit Pro 5',  'Wearables',     3499.00),
    (9,  'JBL Flip 6',            'Audio',         9999.00),   -- never sold
    (10, 'Canon PIXMA G3000',     'Printers',     12499.00);   -- never sold

-- -----------------------------------------------------
-- 6) orders : 15 rows
--    customer_id -> customers.customer_id
--    emp_id      -> employees.emp_id (salesperson)
--    emp_id NULL       = online order (no salesperson)
--    customer_id 999   = customer account was deleted (orphan order)
-- -----------------------------------------------------
CREATE TABLE orders (
    order_id     INT PRIMARY KEY,
    customer_id  INT,
    emp_id       INT,
    order_date   DATE,
    status       VARCHAR(15)
);

INSERT INTO orders VALUES
    (1001, 101, 2,    '2025-01-05', 'Delivered'),
    (1002, 102, 6,    '2025-01-09', 'Delivered'),
    (1003, 101, 2,    '2025-01-15', 'Delivered'),
    (1004, 103, 12,   '2025-01-22', 'Cancelled'),
    (1005, 104, 6,    '2025-02-02', 'Delivered'),
    (1006, 105, 2,    '2025-02-10', 'Shipped'),
    (1007, 106, NULL, '2025-02-14', 'Delivered'),
    (1008, 107, 12,   '2025-02-20', 'Delivered'),
    (1009, 103, 6,    '2025-03-01', 'Delivered'),
    (1010, 108, NULL, '2025-03-05', 'Returned'),
    (1011, 112, 2,    '2025-03-12', 'Delivered'),
    (1012, 999, 6,    '2025-03-18', 'Delivered'),   -- customer 999 not in customers
    (1013, 105, NULL, '2025-03-25', 'Pending'),
    (1014, 101, 12,   '2025-04-02', 'Delivered'),
    (1015, 104, 2,    '2025-04-08', 'Shipped');

-- -----------------------------------------------------
-- 7) order_items : 20 rows  (one order can have many products)
--    order_id   -> orders.order_id
--    product_id -> products.product_id
--    line amount = quantity * products.price
-- -----------------------------------------------------
CREATE TABLE order_items (
    item_id     INT PRIMARY KEY,
    order_id    INT,
    product_id  INT,
    quantity    INT
);

INSERT INTO order_items VALUES
    (1,  1001, 1, 1),
    (2,  1001, 3, 2),
    (3,  1002, 4, 1),
    (4,  1003, 6, 3),
    (5,  1004, 2, 1),
    (6,  1005, 7, 1),
    (7,  1005, 3, 1),
    (8,  1006, 5, 1),
    (9,  1007, 8, 2),
    (10, 1008, 1, 1),
    (11, 1008, 6, 1),
    (12, 1009, 2, 1),
    (13, 1010, 3, 1),
    (14, 1011, 4, 1),
    (15, 1011, 6, 2),
    (16, 1012, 7, 1),
    (17, 1013, 8, 1),
    (18, 1014, 5, 1),
    (19, 1015, 2, 2),
    (20, 1015, 3, 1);

-- -----------------------------------------------------
-- 8) sizes & colors : tiny tables for CROSS JOIN (Day 7)
--    3 sizes x 3 colors = 9 T-shirt variants
-- -----------------------------------------------------
CREATE TABLE sizes (
    size_name  VARCHAR(5)
);
INSERT INTO sizes VALUES ('S'), ('M'), ('L');

CREATE TABLE colors (
    color_name  VARCHAR(10)
);
INSERT INTO colors VALUES ('Black'), ('White'), ('Blue');

-- -----------------------------------------------------
-- Quick check: row counts
-- departments 6 | employees 14 | salary_grades 4 | customers 12
-- products 10   | orders 15    | order_items 20   | sizes 3 | colors 3
-- -----------------------------------------------------
SELECT 'departments' AS table_name, COUNT(*) AS total_rows FROM departments
UNION ALL SELECT 'employees',     COUNT(*) FROM employees
UNION ALL SELECT 'salary_grades', COUNT(*) FROM salary_grades
UNION ALL SELECT 'customers',     COUNT(*) FROM customers
UNION ALL SELECT 'products',      COUNT(*) FROM products
UNION ALL SELECT 'orders',        COUNT(*) FROM orders
UNION ALL SELECT 'order_items',   COUNT(*) FROM order_items
UNION ALL SELECT 'sizes',         COUNT(*) FROM sizes
UNION ALL SELECT 'colors',        COUNT(*) FROM colors;
