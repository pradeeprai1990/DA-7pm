-- =====================================================
-- MySQL Day 7: JOINS - practice dataset (e-commerce)
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- Tables: users, category, product, orders
--
--   users  --(user_id)-->  orders  <--(product_id)--  product  --(category_id)-->  category
--   category.parent_id -> category.category_id   (for SELF JOIN)
-- =====================================================

CREATE DATABASE IF NOT EXISTS ecommerce_join;
USE ecommerce_join;

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS users;

-- NOTE: No FOREIGN KEY constraints on purpose.
-- Some rows are "orphans" (ids that match nothing) so that
-- INNER / LEFT / RIGHT / FULL joins give DIFFERENT results.

-- -----------------------------------------------------
-- 1) users : 10 rows
--    Karan (9) and Pooja (10) have NEVER ordered -> show up in LEFT JOIN only
-- -----------------------------------------------------
CREATE TABLE users (
    user_id     INT PRIMARY KEY,
    user_name   VARCHAR(50),
    email       VARCHAR(100),
    city        VARCHAR(40),
    signup_date DATE
);

INSERT INTO users VALUES
    (1,  'Aarav Sharma', 'aarav.sharma@gmail.com',  'Delhi',     '2023-06-10'),
    (2,  'Priya Verma',  'priya.verma@yahoo.com',   'Mumbai',    '2023-07-22'),
    (3,  'Rohit Kumar',  'rohit.kumar@outlook.com', 'Pune',      '2023-08-05'),
    (4,  'Sneha Patel',  'sneha.patel@gmail.com',   'Ahmedabad', '2023-09-14'),
    (5,  'Amit Singh',   'amit.singh@gmail.com',    'Jaipur',    '2023-10-01'),
    (6,  'Neha Gupta',   'neha.gupta@gmail.com',    'Indore',    '2023-10-18'),
    (7,  'Vikram Rao',   'vikram.rao@hotmail.com',  'Bengaluru', '2023-11-03'),
    (8,  'Anjali Mehta', 'anjali.mehta@gmail.com',  'Surat',     '2023-12-12'),
    (9,  'Karan Joshi',  'karan.joshi@gmail.com',   'Jodhpur',   '2024-01-08'),
    (10, 'Pooja Nair',   'pooja.nair@gmail.com',    'Kochi',     '2024-02-20');

-- -----------------------------------------------------
-- 2) category : 7 rows
--    parent_id = NULL -> main category, otherwise sub-category (SELF JOIN)
--    Books (7) has NO products -> shows up in RIGHT JOIN / category LEFT JOIN
-- -----------------------------------------------------
CREATE TABLE category (
    category_id   INT PRIMARY KEY,
    category_name VARCHAR(50),
    parent_id     INT
);

INSERT INTO category VALUES
    (1, 'Electronics',    NULL),
    (2, 'Mobiles',        1),
    (3, 'Laptops',        1),
    (4, 'Fashion',        NULL),
    (5, 'Footwear',       4),
    (6, 'Home & Kitchen', NULL),
    (7, 'Books',          NULL);

-- -----------------------------------------------------
-- 3) product : 12 rows
--    boAt Earbuds (11)     -> category_id is NULL (not categorised yet)
--    Philips Trimmer (12)  -> category_id 9 does NOT exist (orphan)
--    HP Pavilion (5) and Philips Trimmer (12) are NEVER ordered
-- -----------------------------------------------------
CREATE TABLE product (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(60),
    category_id  INT,
    price        DECIMAL(10,2),
    stock        INT
);

INSERT INTO product VALUES
    (1,  'iPhone 15',                2,    79999.00, 25),
    (2,  'Samsung Galaxy S24',       2,    74999.00, 30),
    (3,  'Redmi Note 13',            2,    17999.00, 80),
    (4,  'Dell Inspiron 15',         3,    55999.00, 15),
    (5,  'HP Pavilion 14',           3,    62999.00, 10),
    (6,  'Levis Jeans',              4,     2999.00, 120),
    (7,  'Nike Air Max',             5,     8999.00, 40),
    (8,  'Puma Running Shoes',       5,     4499.00, 60),
    (9,  'Prestige Pressure Cooker', 6,     2499.00, 70),
    (10, 'Milton Water Bottle',      6,      699.00, 200),
    (11, 'boAt Earbuds',             NULL,  1499.00, 150),
    (12, 'Philips Trimmer',          9,     1999.00, 50);

-- -----------------------------------------------------
-- 4) orders : 15 rows
--    order 114 -> user_id 15 does NOT exist (deleted user)
--    order 115 -> product_id 25 does NOT exist (removed product)
-- -----------------------------------------------------
CREATE TABLE orders (
    order_id   INT PRIMARY KEY,
    user_id    INT,
    product_id INT,
    quantity   INT,
    order_date DATE,
    status     VARCHAR(20)
);

INSERT INTO orders VALUES
    (101, 1,  1,  1, '2024-01-05', 'Delivered'),
    (102, 1,  7,  2, '2024-01-12', 'Delivered'),
    (103, 2,  4,  1, '2024-01-20', 'Delivered'),
    (104, 3,  3,  2, '2024-02-02', 'Delivered'),
    (105, 3,  9,  1, '2024-02-10', 'Cancelled'),
    (106, 4,  6,  3, '2024-02-14', 'Delivered'),
    (107, 5,  2,  1, '2024-03-01', 'Shipped'),
    (108, 5,  10, 4, '2024-03-03', 'Delivered'),
    (109, 6,  4,  1, '2024-03-15', 'Delivered'),
    (110, 7,  8,  2, '2024-03-22', 'Shipped'),
    (111, 7,  1,  1, '2024-04-02', 'Delivered'),
    (112, 8,  11, 2, '2024-04-10', 'Pending'),
    (113, 2,  7,  1, '2024-04-18', 'Delivered'),
    (114, 15, 3,  1, '2024-04-25', 'Delivered'),
    (115, 4,  25, 1, '2024-05-01', 'Pending');

-- =====================================================
-- QUICK CHECK : expected row counts
-- =====================================================
SELECT 'users' AS tbl, COUNT(*) AS total_rows FROM users     -- 10
UNION ALL SELECT 'category', COUNT(*) FROM category          -- 7
UNION ALL SELECT 'product',  COUNT(*) FROM product           -- 12
UNION ALL SELECT 'orders',   COUNT(*) FROM orders;           -- 15

-- -----------------------------------------------------
-- Answer key (what each join should return)
--   users    INNER JOIN orders                 -> 14 rows (order 114 dropped)
--   users    LEFT  JOIN orders                 -> 16 rows (+ Karan, Pooja with NULL order)
--   orders   LEFT  JOIN users                  -> 15 rows (order 114 has NULL user)
--   orders   INNER JOIN product                -> 14 rows (order 115 dropped)
--   product  LEFT  JOIN orders                 -> 16 rows (+ HP Pavilion, Philips Trimmer)
--   product  INNER JOIN category               -> 10 rows (Earbuds, Trimmer dropped)
--   product  LEFT  JOIN category               -> 12 rows
--   category LEFT  JOIN product                -> 12 rows (+ Electronics, Books with no product)
--   orders + users + product + category (INNER)-> 12 rows (114, 115, 112 dropped)
--   category c JOIN category p ON c.parent_id = p.category_id (SELF) -> 3 rows
-- -----------------------------------------------------
