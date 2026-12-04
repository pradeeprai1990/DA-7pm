-- =====================================================
-- MySQL Day 4: String (pre-defined) Functions - examples
-- Run string_functions_dataset.sql first
-- =====================================================
USE string_practice;

-- -----------------------------------------------------
-- 1. LENGTH vs CHAR_LENGTH
--    LENGTH = bytes, CHAR_LENGTH = characters
-- -----------------------------------------------------
SELECT LENGTH('SQL'), CHAR_LENGTH('SQL');          -- 3, 3
SELECT LENGTH('नमस्ते'), CHAR_LENGTH('नमस्ते');      -- 18, 6  (Hindi uses 3 bytes per char)

SELECT first_name, CHAR_LENGTH(first_name) AS name_len
FROM employees;                                     -- '  Priya' shows 7 because of spaces

-- -----------------------------------------------------
-- 2. UPPER / LOWER  (aliases UCASE / LCASE)
-- -----------------------------------------------------
SELECT UPPER('wscube'), LOWER('WsCube');            -- WSCUBE, wscube

SELECT city, UPPER(city) AS city_upper, LOWER(email) AS email_clean
FROM employees;

-- Count orders by status even though status is typed in mixed case
SELECT UPPER(status) AS status, COUNT(*) AS total
FROM orders
GROUP BY UPPER(status);

-- -----------------------------------------------------
-- 3. CONCAT / CONCAT_WS
--    CONCAT returns NULL if any value is NULL
--    CONCAT_WS skips NULL values
-- -----------------------------------------------------
SELECT CONCAT('Data', ' ', 'Analyst');              -- Data Analyst
SELECT CONCAT('Anjali', ' ', NULL);                 -- NULL
SELECT CONCAT_WS(' ', 'Anjali', NULL);              -- Anjali
SELECT CONCAT_WS('-', '2024', '12', '04');          -- 2024-12-04

SELECT emp_id,
       CONCAT(first_name, ' ', last_name)    AS full_name_concat,
       CONCAT_WS(' ', first_name, last_name) AS full_name_ws
FROM employees;

-- -----------------------------------------------------
-- 4. SUBSTRING / SUBSTR / MID, LEFT, RIGHT
--    SUBSTRING(str, start, length)   positions start at 1
-- -----------------------------------------------------
SELECT SUBSTRING('WsCubeTech', 1, 6);               -- WsCube
SELECT SUBSTRING('WsCubeTech', 7);                  -- Tech
SELECT SUBSTRING('WsCubeTech', -4);                 -- Tech (negative = from the end)
SELECT LEFT('ORD-2024-0001', 3);                    -- ORD
SELECT RIGHT('ORD-2024-0001', 4);                   -- 0001

SELECT product_code,
       LEFT(product_code, 3)         AS category_code,
       SUBSTRING(product_code, 5, 3) AS brand_code,
       RIGHT(product_code, 4)        AS item_no
FROM products;

-- Order year from order id
SELECT order_id, MID(order_id, 5, 4) AS order_year
FROM orders;

-- Masked phone number: show only last 4 digits
SELECT first_name, CONCAT('XXXXXX', RIGHT(phone, 4)) AS masked_phone
FROM employees;

-- -----------------------------------------------------
-- 5. SUBSTRING_INDEX(str, delimiter, count)
--    count > 0 : everything BEFORE the nth delimiter
--    count < 0 : everything AFTER the nth delimiter from the right
-- -----------------------------------------------------
SELECT SUBSTRING_INDEX('aarav.sharma@gmail.com', '@', 1);    -- aarav.sharma
SELECT SUBSTRING_INDEX('aarav.sharma@gmail.com', '@', -1);   -- gmail.com

SELECT email,
       SUBSTRING_INDEX(email, '@', 1)  AS username,
       SUBSTRING_INDEX(email, '@', -1) AS domain
FROM employees;

-- Which email domains do employees use?
SELECT LOWER(SUBSTRING_INDEX(email, '@', -1)) AS domain, COUNT(*) AS total
FROM employees
GROUP BY domain
ORDER BY total DESC;

-- First skill from the comma list
SELECT first_name, SUBSTRING_INDEX(skills, ',', 1) AS primary_skill
FROM employees;

-- Middle part of a code: brand from ELE-SAM-1023
SELECT product_code,
       SUBSTRING_INDEX(SUBSTRING_INDEX(product_code, '-', 2), '-', -1) AS brand_code
FROM products;

-- -----------------------------------------------------
-- 6. TRIM / LTRIM / RTRIM
-- -----------------------------------------------------
SELECT CONCAT('[', TRIM('   Delhi   '),  ']');      -- [Delhi]
SELECT CONCAT('[', LTRIM('   Delhi   '), ']');      -- [Delhi   ]
SELECT CONCAT('[', RTRIM('   Delhi   '), ']');      -- [   Delhi]
SELECT TRIM(LEADING  '0' FROM '000123');            -- 123
SELECT TRIM(TRAILING '.' FROM 'Hello...');          -- Hello
SELECT TRIM(BOTH '#' FROM '##SQL##');               -- SQL

SELECT emp_id,
       CHAR_LENGTH(first_name)       AS before_len,
       CHAR_LENGTH(TRIM(first_name)) AS after_len
FROM employees;

-- -----------------------------------------------------
-- 7. REPLACE(str, find, replace_with)   (case-sensitive)
-- -----------------------------------------------------
SELECT REPLACE('98123-45678', '-', '');             -- 9812345678

-- Clean phone numbers: remove dashes and spaces
SELECT phone,
       REPLACE(REPLACE(phone, '-', ''), ' ', '') AS phone_clean
FROM employees;

SELECT product_name, REPLACE(product_name, 'Smartphone', 'Mobile') AS renamed
FROM products;

-- -----------------------------------------------------
-- 8. INSTR / LOCATE / POSITION  (return 0 if not found)
-- -----------------------------------------------------
SELECT INSTR('aarav.sharma@gmail.com', '@');        -- 13
SELECT LOCATE('@', 'aarav.sharma@gmail.com');       -- 13  (note: argument order is reversed)
SELECT LOCATE('a', 'banana', 3);                    -- 4   (start searching from position 3)
SELECT POSITION('@' IN 'aarav.sharma@gmail.com');   -- 13

-- Username using INSTR + LEFT
SELECT email, LEFT(email, INSTR(email, '@') - 1) AS username
FROM employees;

-- Products whose description mentions "camera"
SELECT product_name
FROM products
WHERE INSTR(LOWER(description), 'camera') > 0;

-- -----------------------------------------------------
-- 9. LPAD / RPAD / REPEAT / REVERSE / SPACE
-- -----------------------------------------------------
SELECT LPAD('7', 4, '0');                           -- 0007
SELECT RPAD('SQL', 6, '*');                         -- SQL***
SELECT REPEAT('ab', 3);                             -- ababab
SELECT REVERSE('MySQL');                            -- LQSyM
SELECT CONCAT('A', SPACE(3), 'B');                  -- A   B

-- Employee code like EMP0001
SELECT emp_id, CONCAT('EMP', LPAD(emp_id, 4, '0')) AS emp_code
FROM employees;

-- Simple text bar chart of salary (1 star = 10,000)
SELECT first_name, salary, REPEAT('*', FLOOR(salary / 10000)) AS salary_bar
FROM employees;

-- -----------------------------------------------------
-- 10. FORMAT(number, decimals [, locale])
-- -----------------------------------------------------
SELECT FORMAT(1234567.891, 2);                      -- 1,234,567.89
SELECT FORMAT(1234567.891, 0);                      -- 1,234,568 (rounds)
SELECT FORMAT(1234567.891, 2, 'de_DE');             -- 1.234.567,89 (German locale)

SELECT product_name, CONCAT('Rs. ', FORMAT(price, 2)) AS display_price
FROM products;

-- -----------------------------------------------------
-- 11. STRCMP, FIELD, FIND_IN_SET, ELT
-- -----------------------------------------------------
SELECT STRCMP('apple', 'banana');                   -- -1  (first is smaller)
SELECT STRCMP('mysql', 'MySQL');                    --  0  (default collation ignores case)
SELECT STRCMP('zebra', 'apple');                    --  1

SELECT FIELD('IT', 'HR', 'Sales', 'IT');            -- 3   (position in the list)
SELECT FIND_IN_SET('SQL', 'Excel,SQL,Power BI');    -- 2   (position in comma list)
SELECT ELT(2, 'Low', 'Medium', 'High');             -- Medium

-- Employees who know SQL
SELECT first_name, skills
FROM employees
WHERE FIND_IN_SET('SQL', skills) > 0;

-- Custom sort order of departments
SELECT first_name, department
FROM employees
ORDER BY FIELD(department, 'IT', 'Finance', 'Sales', 'Marketing', 'HR');

-- -----------------------------------------------------
-- 12. INSERT(str, pos, len, new_str)  /  ASCII / CHAR
-- -----------------------------------------------------
SELECT INSERT('9876543210', 3, 5, 'XXXXX');         -- 98XXXXX210
SELECT ASCII('A');                                  -- 65
SELECT CHAR(72, 105);                               -- Hi

-- -----------------------------------------------------
-- 13. Putting it together: one clean employee report
-- -----------------------------------------------------
SELECT
    CONCAT('EMP', LPAD(emp_id, 4, '0'))                                      AS emp_code,
    CONCAT_WS(' ',
        CONCAT(UPPER(LEFT(TRIM(first_name), 1)), LOWER(SUBSTRING(TRIM(first_name), 2))),
        CONCAT(UPPER(LEFT(TRIM(last_name), 1)),  LOWER(SUBSTRING(TRIM(last_name), 2)))
    )                                                                        AS full_name,
    LOWER(email)                                                             AS email,
    SUBSTRING_INDEX(LOWER(email), '@', -1)                                   AS email_domain,
    CONCAT('XXXXXX', RIGHT(REPLACE(REPLACE(phone, '-', ''), ' ', ''), 4))    AS phone_masked,
    CONCAT(UPPER(LEFT(city, 1)), LOWER(SUBSTRING(city, 2)))                  AS city,
    CONCAT('Rs. ', FORMAT(salary, 0))                               AS salary
FROM employees
ORDER BY emp_id;

-- =====================================================
-- PRACTICE QUESTIONS (try before looking at the answers)
-- =====================================================
-- Q1. Show every employee's full name in UPPER case.
-- Q2. Show the first 3 letters of each city as a city code (in capitals).
-- Q3. List employees whose email domain is 'gmail.com'.
-- Q4. Clean the phone column (remove '-' and spaces) and show its length.
-- Q5. Show product names with their category code and item number from product_code.
-- Q6. Count orders per status after fixing the mixed case.
-- Q7. Find employees whose first name has more than 5 characters (after TRIM).
-- Q8. Show how many skills each employee has (hint: count commas).
-- Q9. Build an order label like 'ORD-0001 | Ravi Mishra | DELIVERED'.
-- Q10. Show products whose name contains the word 'Shoes' or 'Pants'.

-- ---------------- ANSWERS ----------------
-- A1
SELECT UPPER(CONCAT_WS(' ', TRIM(first_name), TRIM(last_name))) AS full_name FROM employees;
-- A2
SELECT city, UPPER(LEFT(city, 3)) AS city_code FROM employees;
-- A3
SELECT first_name, email FROM employees WHERE LOWER(SUBSTRING_INDEX(email, '@', -1)) = 'gmail.com';
-- A4
SELECT phone,
       REPLACE(REPLACE(phone, '-', ''), ' ', '')              AS phone_clean,
       CHAR_LENGTH(REPLACE(REPLACE(phone, '-', ''), ' ', '')) AS digits
FROM employees;
-- A5
SELECT TRIM(product_name) AS product_name, LEFT(product_code, 3) AS category_code, RIGHT(product_code, 4) AS item_no
FROM products;
-- A6
SELECT UPPER(status) AS status, COUNT(*) AS total FROM orders GROUP BY UPPER(status);
-- A7
SELECT TRIM(first_name) AS first_name FROM employees WHERE CHAR_LENGTH(TRIM(first_name)) > 5;
-- A8
SELECT first_name, skills,
       CHAR_LENGTH(skills) - CHAR_LENGTH(REPLACE(skills, ',', '')) + 1 AS skill_count
FROM employees;
-- A9
SELECT CONCAT_WS(' | ', CONCAT(LEFT(order_id, 4), RIGHT(order_id, 4)), customer_name, UPPER(status)) AS order_label
FROM orders;
-- A10
SELECT TRIM(product_name) AS product_name FROM products
WHERE product_name LIKE '%Shoes%' OR product_name LIKE '%Pants%';
