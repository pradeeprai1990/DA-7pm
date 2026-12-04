-- =====================================================
-- MySQL Day 3: Regular Expressions - practice dataset
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- =====================================================

CREATE DATABASE IF NOT EXISTS regex_practice;
USE regex_practice;

DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name   VARCHAR(50),
    email       VARCHAR(100),
    phone       VARCHAR(20),
    city        VARCHAR(40),
    pincode     VARCHAR(10)
);

-- Some rows are messy on purpose (bad emails, phone formats, a 5-digit PIN, lowercase name)
INSERT INTO customers VALUES
    (1, 'Aarav Sharma', 'aarav.sharma@gmail.com', '9876543210', 'Delhi', '110001'),
    (2, 'Priya Verma', 'priya_verma@yahoo.com', '+91-9812345678', 'Mumbai', '400001'),
    (3, 'Rohit Kumar', 'rohit.kumar@outlook.com', '98765 43211', 'Pune', '411001'),
    (4, 'Sneha Patel', 'sneha@company.co.in', '7012345678', 'Ahmedabad', '380001'),
    (5, 'Amit Singh', 'amit.singh@gmail', '98123456', 'Jaipur', '30200'),
    (6, 'Neha Gupta', 'neha.gupta@gmail.com', '8899776655', 'Indore', '452001'),
    (7, 'Vikram Rao', 'vikram123@hotmail.com', '(+91) 9900112233', 'Bengaluru', '560001'),
    (8, 'Anjali Mehta', 'anjali.mehta@@gmail.com', '6299887766', 'Surat', '395003'),
    (9, 'Karan Joshi', 'karan.joshi@wscubetech.com', '9988776655', 'Jodhpur', '342001'),
    (10, 'Pooja Nair', 'pooja nair@gmail.com', '9123456780', 'Kochi', '682001'),
    (11, 'Rahul Das', 'rahul.das@yahoo.in', '5123456789', 'Kolkata', '700001'),
    (12, 'Simran Kaur', 'simran.kaur@gmail.com', '9812-345-679', 'Amritsar', '143001'),
    (13, 'arjun reddy', 'ARJUN.REDDY@GMAIL.COM', '9000011111', 'Hyderabad', '500001'),
    (14, 'Meera Iyer', 'meera.iyer@company.co.in', '8123456789', 'Chennai', '600001'),
    (15, 'Deepak Yadav', 'deepak2024@gmail.com', '70123 45678', 'Lucknow', '226001');

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_code VARCHAR(20),
    product_name VARCHAR(60),
    category     VARCHAR(30),
    description  VARCHAR(120),
    price        INT
);

-- Expected code format: AAAA-9999. Rows 9, 11 and 12 break the rule on purpose
INSERT INTO products VALUES
    (1, 'ELEC-1001', 'Samsung Galaxy M14', 'Electronics', 'Mobile phone, 6GB RAM, 128GB storage', 13999),
    (2, 'ELEC-1002', 'Apple iPhone 15', 'Electronics', '128 GB, Black colour', 79900),
    (3, 'FASH-2001', 'Men Cotton T-Shirt', 'Fashion', 'Size: M, L, XL; colour: blue', 499),
    (4, 'FASH-2002', 'Women Kurti', 'Fashion', 'Size: S, M; color: red', 899),
    (5, 'HOME-3001', 'Prestige Pressure Cooker 5L', 'Home', 'Capacity 5 litre, steel', 2199),
    (6, 'HOME-3002', 'Milton Water Bottle 1L', 'Home', '1 litre, leak-proof', 349),
    (7, 'BOOK-4001', 'SQL for Data Analysis', 'Books', 'Paperback, 2nd edition', 650),
    (8, 'BOOK-4002', 'Python Crash Course', 'Books', 'Paperback, 3rd edition', 1299),
    (9, 'elec-1003', 'boAt Airdopes 141', 'Electronics', 'Bluetooth earbuds, 42H playback', 1299),
    (10, 'SPRT-5001', 'Cosco Cricket Bat', 'Sports', 'Kashmir willow, size 6', 1099),
    (11, 'ELEC1004', 'HP Laptop 15s', 'Electronics', 'Intel i5, 16GB RAM, 512GB SSD', 52990),
    (12, 'SPRT-50022', 'Nivia Football', 'Sports', 'Size 5, rubber', 599);

SELECT * FROM customers;
SELECT * FROM products;
