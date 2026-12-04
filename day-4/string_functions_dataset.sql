-- =====================================================
-- MySQL Day 4: String (pre-defined) Functions - practice dataset
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- =====================================================

CREATE DATABASE IF NOT EXISTS string_practice;
USE string_practice;

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS products;

-- -----------------------------------------------------
-- 1) employees : messy names, extra spaces, mixed case
-- -----------------------------------------------------
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    first_name  VARCHAR(30),
    last_name   VARCHAR(30),
    email       VARCHAR(100),
    phone       VARCHAR(20),
    department  VARCHAR(30),
    city        VARCHAR(40),
    salary      DECIMAL(10,2),
    skills      VARCHAR(100),      -- comma separated list
    join_date   DATE
);

-- Some rows are messy on purpose (spaces, case, dashes in phone, NULL last name)
INSERT INTO employees VALUES
    (1,  'Aarav',    'Sharma',  'aarav.sharma@gmail.com',      '9876543210',     'Sales',     'Delhi',      55000.00, 'Excel,SQL,Power BI',    '2021-04-12'),
    (2,  '  Priya',  'Verma  ', 'priya.verma@yahoo.com',       '98123-45678',    'Marketing', 'Mumbai',     62000.50, 'SEO,Content,Canva',     '2020-07-01'),
    (3,  'rohit',    'kumar',   'ROHIT.KUMAR@OUTLOOK.COM',     '9876543211',     'IT',        'pune',       78500.00, 'Python,SQL,AWS',        '2019-01-15'),
    (4,  'Sneha',    'Patel',   'sneha.patel@wscubetech.com',  '70123 45678',    'HR',        'Ahmedabad',  48000.00, 'Recruiting,Excel',      '2022-03-10'),
    (5,  'Amit',     'Singh',   'amit.singh@gmail.com',        '9812345678',     'Sales',     'Jaipur',     51000.75, 'Excel,CRM',             '2023-06-05'),
    (6,  'Neha',     'Gupta',   'neha.gupta@gmail.com',        '8899776655',     'IT',        'Indore',     91000.00, 'Java,SQL,Docker',       '2018-11-20'),
    (7,  'Vikram',   'Rao',     'vikram.rao@hotmail.com',      '99001-12233',    'Finance',   'Bengaluru',  67000.00, 'Tally,Excel,SQL',       '2020-02-28'),
    (8,  'Anjali',   NULL,      'anjali.m@gmail.com',          '6299887766',     'Marketing', 'Surat',      45000.00, 'Canva,SEO',             '2024-01-08'),
    (9,  'Karan',    'Joshi',   'karan.joshi@wscubetech.com',  '9988776655',     'IT',        'Jodhpur',    83000.00, 'Python,Power BI,SQL',   '2021-09-17'),
    (10, 'Pooja',    'Nair',    'pooja.nair@company.co.in',    '9123456780',     'Finance',   'Kochi',      59000.00, 'Tally,GST',             '2022-12-01'),
    (11, 'RAHUL',    'DAS',     'rahul.das@yahoo.in',          '91234 56789',    'Sales',     'KOLKATA',    47000.00, 'CRM,Excel',             '2023-08-21'),
    (12, 'Simran',   'Kaur',    'simran.kaur@gmail.com',       '9812345679',     'HR',        'Amritsar',   52000.00, 'Recruiting,Payroll',    '2021-05-30'),
    (13, 'Arjun',    'Reddy',   'arjun.reddy@gmail.com',       '9000011111',     'IT',        'Hyderabad',  99000.00, 'SQL,Python,Tableau',    '2017-10-11'),
    (14, 'Meera',    'Iyer',    'meera.iyer@company.co.in',    '8123456789',     'Marketing', 'Chennai',    58000.00, 'SEO,Google Ads',        '2022-04-18'),
    (15, 'Deepak',   'Yadav  ', 'deepak.yadav@gmail.com',      '70123-45679',    'Finance',   'Lucknow',    61000.00, 'Excel,Tally,SQL',       '2020-10-05');

-- -----------------------------------------------------
-- 2) products : codes with structure (CAT-BRAND-NUMBER)
-- -----------------------------------------------------
CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_code  VARCHAR(20),     -- e.g. ELE-SAM-1023
    product_name  VARCHAR(60),
    category      VARCHAR(30),
    price         DECIMAL(10,2),
    description   VARCHAR(150)
);

INSERT INTO products VALUES
    (1,  'ELE-SAM-1023', 'Samsung Galaxy M14',        'Electronics', 13999.00, 'Smartphone with 6000 mAh battery and 50MP camera'),
    (2,  'ELE-APL-2045', 'Apple iPhone 15',           'Electronics', 79900.00, 'Smartphone with A16 chip and 48MP camera'),
    (3,  'FAS-NIK-3001', '  Nike Running Shoes  ',    'Fashion',      4599.00, 'Lightweight running shoes for daily training'),
    (4,  'FAS-ADI-3002', 'Adidas Track Pants',        'Fashion',      1899.00, 'Comfort fit track pants, cotton blend'),
    (5,  'HOM-PRE-4010', 'Prestige Pressure Cooker',  'Home',         2199.00, '5 litre aluminium pressure cooker'),
    (6,  'HOM-MIL-4011', 'Milton Water Bottle',       'Home',          499.00, '1 litre steel water bottle, leak proof'),
    (7,  'BOO-PEN-5100', 'Atomic Habits',             'Books',         399.00, 'Best selling book on building good habits'),
    (8,  'BOO-HAR-5101', 'The Psychology of Money',   'Books',         349.00, 'Timeless lessons on wealth and happiness'),
    (9,  'ELE-BOA-1050', 'boAt Airdopes 141',         'Electronics',  1299.00, 'Wireless earbuds with 42 hours playback'),
    (10, 'FAS-PUM-3010', 'PUMA T-Shirt',              'Fashion',       799.00, 'Regular fit cotton t-shirt');

-- -----------------------------------------------------
-- 3) orders : order ids with prefixes, status in mixed case
-- -----------------------------------------------------
CREATE TABLE orders (
    order_id      VARCHAR(15) PRIMARY KEY,   -- e.g. ORD-2024-0001
    emp_id        INT,
    product_id    INT,
    customer_name VARCHAR(50),
    status        VARCHAR(20),
    coupon_code   VARCHAR(20),
    FOREIGN KEY (emp_id)     REFERENCES employees(emp_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO orders VALUES
    ('ORD-2024-0001', 1,  1,  'Ravi Mishra',     'Delivered', 'DIWALI10'),
    ('ORD-2024-0002', 5,  3,  'Kavya Singh',     'shipped',   NULL),
    ('ORD-2024-0003', 11, 2,  'Mohit Jain',      'DELIVERED', 'NEWUSER50'),
    ('ORD-2024-0004', 1,  7,  'Ananya Roy',      'Cancelled', NULL),
    ('ORD-2024-0005', 5,  9,  'Sahil Khan',      'Pending',   'DIWALI10'),
    ('ORD-2024-0006', 11, 5,  'Ishita Bose',     'delivered', NULL),
    ('ORD-2024-0007', 1,  4,  'Nikhil Arora',    'Shipped',   'FLAT200'),
    ('ORD-2024-0008', 5,  8,  'Tanya Kapoor',    'pending',   NULL),
    ('ORD-2024-0009', 11, 6,  'Varun Malhotra',  'Delivered', 'NEWUSER50'),
    ('ORD-2024-0010', 1,  10, 'Riya Chatterjee', 'CANCELLED', NULL);

-- Quick check
SELECT * FROM employees;
SELECT * FROM products;
SELECT * FROM orders;
