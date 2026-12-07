-- =====================================================
-- MySQL Day 5: GROUP BY & Aggregate Functions - practice dataset
-- Run this whole file in MySQL Workbench (MySQL 8.0+)
-- Business: "ShopKart" - an Indian online + offline retail store
-- =====================================================

CREATE DATABASE IF NOT EXISTS groupby_practice;
USE groupby_practice;

DROP TABLE IF EXISTS sales;

-- -----------------------------------------------------
-- sales : one row = one order line
--   amount is NOT stored on purpose -> students calculate it:
--   amount = quantity * unit_price * (1 - discount_pct / 100)
--   channel = 'Online' orders have no salesperson (NULL)
--   payment_mode is NULL for a few orders (data not captured)
-- -----------------------------------------------------
CREATE TABLE sales (
    order_id       INT PRIMARY KEY,
    order_date     DATE,
    customer_id    VARCHAR(10),
    customer_name  VARCHAR(40),
    city           VARCHAR(30),
    region         VARCHAR(10),
    channel        VARCHAR(10),      -- Online / Store
    category       VARCHAR(20),
    product        VARCHAR(40),
    quantity       INT,
    unit_price     DECIMAL(10,2),
    discount_pct   DECIMAL(5,2),     -- 0, 5, 10, 15, 20
    payment_mode   VARCHAR(15),      -- UPI / Card / COD / NetBanking / Cash / NULL
    order_status   VARCHAR(12),      -- Delivered / Returned / Cancelled
    salesperson    VARCHAR(30)       -- NULL for Online orders
);

INSERT INTO sales VALUES
-- ---------------- January 2024 ----------------
(1001,'2024-01-03','C001','Aarav Sharma','Delhi','North','Online','Electronics','Wireless Earbuds',2,1999.00,10,'UPI','Delivered',NULL),
(1002,'2024-01-05','C002','Priya Verma','Mumbai','West','Store','Fashion','Denim Jacket',1,2499.00,0,'Card','Delivered','Rahul Mehta'),
(1003,'2024-01-08','C003','Rohit Kumar','Pune','West','Online','Electronics','Smart Watch',1,4999.00,15,'Card','Returned',NULL),
(1004,'2024-01-12','C004','Sneha Patel','Ahmedabad','West','Store','Home & Kitchen','Mixer Grinder',1,3299.00,5,'COD','Delivered','Rahul Mehta'),
(1005,'2024-01-15','C005','Amit Singh','Jaipur','North','Online','Books','SQL for Beginners',3,499.00,0,'UPI','Delivered',NULL),
(1006,'2024-01-20','C001','Aarav Sharma','Delhi','North','Store','Fashion','Running Shoes',1,3499.00,10,'Card','Delivered','Kavita Das'),
(1007,'2024-01-25','C006','Neha Gupta','Indore','Central','Online','Beauty','Face Serum',4,599.00,5,NULL,'Delivered',NULL),
-- ---------------- February 2024 ----------------
(1008,'2024-02-02','C007','Vikram Rao','Bengaluru','South','Online','Electronics','Bluetooth Speaker',1,2999.00,10,'NetBanking','Delivered',NULL),
(1009,'2024-02-06','C008','Anjali Menon','Kochi','South','Store','Home & Kitchen','Non-stick Pan Set',2,1899.00,0,'UPI','Delivered','Arjun Nair'),
(1010,'2024-02-10','C002','Priya Verma','Mumbai','West','Online','Beauty','Lipstick Combo',2,799.00,20,'UPI','Cancelled',NULL),
(1011,'2024-02-14','C009','Karan Joshi','Jodhpur','North','Online','Fashion','Leather Wallet',2,999.00,15,'COD','Delivered',NULL),
(1012,'2024-02-18','C010','Pooja Nair','Chennai','South','Store','Electronics','Wireless Earbuds',1,1999.00,5,'Card','Delivered','Arjun Nair'),
(1013,'2024-02-22','C003','Rohit Kumar','Pune','West','Store','Books','Python Crash Course',2,699.00,0,'Cash','Delivered','Rahul Mehta'),
(1014,'2024-02-27','C011','Simran Kaur','Chandigarh','North','Online','Fashion','Kurta Set',3,1299.00,10,'UPI','Returned',NULL),
-- ---------------- March 2024 ----------------
(1015,'2024-03-02','C012','Rahul Das','Kolkata','East','Store','Electronics','Smart Watch',1,4999.00,10,'Card','Delivered','Sourav Ghosh'),
(1016,'2024-03-05','C004','Sneha Patel','Ahmedabad','West','Online','Beauty','Face Serum',2,599.00,0,'UPI','Delivered',NULL),
(1017,'2024-03-09','C013','Meera Iyer','Chennai','South','Online','Books','Data Analytics Guide',1,899.00,5,NULL,'Delivered',NULL),
(1018,'2024-03-12','C005','Amit Singh','Jaipur','North','Store','Home & Kitchen','Air Fryer',1,6499.00,15,'Card','Delivered','Kavita Das'),
(1019,'2024-03-16','C014','Farhan Ali','Lucknow','North','Online','Electronics','Power Bank',3,1299.00,0,'COD','Cancelled',NULL),
(1020,'2024-03-20','C001','Aarav Sharma','Delhi','North','Online','Books','Power BI Mastery',1,799.00,0,'UPI','Delivered',NULL),
(1021,'2024-03-28','C015','Divya Reddy','Hyderabad','South','Store','Fashion','Saree',1,4599.00,20,'Card','Delivered','Arjun Nair'),
-- ---------------- April 2024 ----------------
(1022,'2024-04-01','C016','Manish Tiwari','Bhopal','Central','Online','Electronics','Bluetooth Speaker',2,2999.00,15,'UPI','Delivered',NULL),
(1023,'2024-04-04','C006','Neha Gupta','Indore','Central','Store','Home & Kitchen','Mixer Grinder',1,3299.00,10,'Card','Delivered','Kavita Das'),
(1024,'2024-04-09','C017','Ishita Bose','Kolkata','East','Online','Beauty','Perfume',1,1499.00,5,'NetBanking','Returned',NULL),
(1025,'2024-04-13','C007','Vikram Rao','Bengaluru','South','Store','Fashion','Running Shoes',2,3499.00,10,'UPI','Delivered','Arjun Nair'),
(1026,'2024-04-18','C018','Nikhil Jain','Surat','West','Online','Electronics','Wireless Earbuds',3,1999.00,20,'UPI','Delivered',NULL),
(1027,'2024-04-22','C002','Priya Verma','Mumbai','West','Online','Fashion','Kurta Set',2,1299.00,5,'Card','Delivered',NULL),
(1028,'2024-04-28','C019','Tanvi Desai','Pune','West','Store','Books','SQL for Beginners',5,499.00,10,'Cash','Delivered','Rahul Mehta'),
-- ---------------- May 2024 ----------------
(1029,'2024-05-02','C020','Sourabh Mishra','Patna','East','Online','Electronics','Smart Watch',1,4999.00,20,'COD','Delivered',NULL),
(1030,'2024-05-06','C010','Pooja Nair','Chennai','South','Online','Beauty','Lipstick Combo',3,799.00,10,'UPI','Delivered',NULL),
(1031,'2024-05-10','C012','Rahul Das','Kolkata','East','Store','Home & Kitchen','Air Fryer',1,6499.00,10,'Card','Returned','Sourav Ghosh'),
(1032,'2024-05-14','C009','Karan Joshi','Jodhpur','North','Store','Electronics','Power Bank',2,1299.00,0,'UPI','Delivered','Kavita Das'),
(1033,'2024-05-19','C021','Ayesha Khan','Hyderabad','South','Online','Fashion','Denim Jacket',1,2499.00,15,NULL,'Delivered',NULL),
(1034,'2024-05-24','C001','Aarav Sharma','Delhi','North','Online','Electronics','Bluetooth Speaker',1,2999.00,5,'UPI','Delivered',NULL),
(1035,'2024-05-30','C022','Gaurav Saxena','Lucknow','North','Store','Fashion','Leather Wallet',3,999.00,0,'Cash','Delivered','Kavita Das'),
-- ---------------- June 2024 ----------------
(1036,'2024-06-03','C013','Meera Iyer','Chennai','South','Store','Home & Kitchen','Non-stick Pan Set',1,1899.00,5,'Card','Delivered','Arjun Nair'),
(1037,'2024-06-07','C023','Harsh Vardhan','Delhi','North','Online','Electronics','Smart Watch',2,4999.00,10,'Card','Delivered',NULL),
(1038,'2024-06-11','C004','Sneha Patel','Ahmedabad','West','Store','Fashion','Saree',2,4599.00,15,'UPI','Delivered','Rahul Mehta'),
(1039,'2024-06-15','C024','Ritika Ghosh','Kolkata','East','Online','Books','Python Crash Course',2,699.00,0,'UPI','Cancelled',NULL),
(1040,'2024-06-19','C016','Manish Tiwari','Bhopal','Central','Store','Electronics','Wireless Earbuds',2,1999.00,10,'COD','Delivered','Kavita Das'),
(1041,'2024-06-23','C007','Vikram Rao','Bengaluru','South','Online','Beauty','Perfume',2,1499.00,10,'UPI','Delivered',NULL),
(1042,'2024-06-28','C002','Priya Verma','Mumbai','West','Store','Home & Kitchen','Air Fryer',1,6499.00,20,'Card','Delivered','Rahul Mehta');

-- Quick check
SELECT COUNT(*) AS total_rows FROM sales;   -- 42
SELECT * FROM sales LIMIT 10;
