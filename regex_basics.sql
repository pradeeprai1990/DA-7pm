-- =====================================================
--   MySQL REGEX BASICS  (REGEXP / RLIKE)
-- =====================================================

-- ---------- 1. DATASET ----------
CREATE DATABASE IF NOT EXISTS regex_demo;
USE regex_demo;

DROP TABLE IF EXISTS students;
CREATE TABLE students (
    id     INT PRIMARY KEY,
    name   VARCHAR(50),
    city   VARCHAR(50),
    phone  VARCHAR(20),
    email  VARCHAR(100)
);

INSERT INTO students VALUES
(1,  'Rahul',  'Jaipur', '9876543210', 'rahul123@gmail.com'),
(2,  'Riya',   'Delhi',  '98765',      'riya@yahoo.com'),
(3,  'Aman',   'Agra',   '9123456789', 'aman_01@gmail.com'),
(4,  'Sneha',  'Surat',  '8899776655', 'sneha@outlook.com'),
(5,  'Rakesh', 'Pune',   '7766554433', 'rakesh99@gmail.com'),
(6,  'Priya',  'Patna',  '12345abc',   'priya@gmail.com'),
(7,  'Ankit',  'Ajmer',  '9988776655', 'ankit@yahoo.com'),
(8,  'Neha',   'Noida',  '9090909090', 'neha2024@gmail.com'),
(9,  'Mohit',  'Mumbai', '8080808080', 'mohit@gmail.com'),
(10, 'Sita',   'Shimla', '70707',      'sita@rediff.com');

SELECT * FROM students;

-- ---------- CHEAT SHEET ----------
--  ^        start of text           '^R'      -> starts with R
--  $        end of text             'a$'      -> ends with a
--  .        any one character       '^R..'    -> R + any 2 chars
--  [abc]    any one of a, b, c      '^[AS]'   -> starts with A or S
--  [0-9]    any digit
--  [A-Za-z] any letter
--  +        1 or more               '[0-9]+'
--  *        0 or more
--  {n}      exactly n times         '[0-9]{10}'
--  |        OR                      'gmail|yahoo'
--  NOT REGEXP  -> opposite result
-- Note: REGEXP is case-insensitive by default ('^r' = '^R').
-- Note: to match a real dot write '\\.' (double backslash in MySQL).


-- ---------- 2. START (^) ----------

-- Q1. Names starting with 'R'
SELECT name FROM students WHERE name REGEXP '^R';
-- Rahul, Riya, Rakesh

-- Q2. Names starting with 'A' or 'S'
SELECT name FROM students WHERE name REGEXP '^[AS]';
-- Aman, Sneha, Ankit, Sita


-- ---------- 3. END ($) ----------

-- Q3. Names ending with 'a'
SELECT name FROM students WHERE name REGEXP 'a$';
-- Riya, Sneha, Priya, Neha, Sita

-- Q4. Emails ending with 'gmail.com'
SELECT name, email FROM students WHERE email REGEXP 'gmail\\.com$';
-- Rahul, Aman, Rakesh, Priya, Neha, Mohit

-- Q5. City starts with 'A' AND ends with 'a'
SELECT city FROM students WHERE city REGEXP '^A.*a$';
-- Agra


-- ---------- 4. START WITH 2 LETTERS ----------

-- Q6. Names starting with 'Ra'
SELECT name FROM students WHERE name REGEXP '^Ra';
-- Rahul, Rakesh

-- Q7. Cities starting with 'Pa'
SELECT city FROM students WHERE city REGEXP '^Pa';
-- Patna

-- Q8. Names starting with 'Ri' OR 'Ne'
SELECT name FROM students WHERE name REGEXP '^(Ri|Ne)';
-- Riya, Neha

-- Q9. Names of exactly 4 letters
SELECT name FROM students WHERE name REGEXP '^[A-Za-z]{4}$';
-- Riya, Aman, Neha, Sita


-- ---------- 5. NUMBERS ----------

-- Q10. Emails that contain any number
SELECT email FROM students WHERE email REGEXP '[0-9]';
-- rahul123, aman_01, rakesh99, neha2024

-- Q11. Phone numbers starting with 9
SELECT name, phone FROM students WHERE phone REGEXP '^9';
-- Rahul, Riya, Aman, Ankit, Neha

-- Q12. Phone has ONLY digits
SELECT name, phone FROM students WHERE phone REGEXP '^[0-9]+$';
-- everyone except Priya (12345abc)

-- Q13. VALID phone = exactly 10 digits
SELECT name, phone FROM students WHERE phone REGEXP '^[0-9]{10}$';
-- Rahul, Aman, Sneha, Rakesh, Ankit, Neha, Mohit

-- Q14. INVALID phone (use NOT REGEXP)
SELECT name, phone FROM students WHERE phone NOT REGEXP '^[0-9]{10}$';
-- Riya, Priya, Sita


-- ---------- 6. MORE SIMPLE EXAMPLES ----------

-- Q15. Gmail OR Yahoo users (| = OR)
SELECT name, email FROM students WHERE email REGEXP 'gmail|yahoo';

-- Q16. Names that contain 'it' anywhere
SELECT name FROM students WHERE name REGEXP 'it';
-- Ankit, Mohit, Sita

-- Q17. City starting with M or N
SELECT city FROM students WHERE city REGEXP '^[MN]';
-- Noida, Mumbai

-- Q18. Name: R + any 3 chars + 'l'   (. = any one char)
SELECT name FROM students WHERE name REGEXP '^R...l$';
-- Rahul

-- Q19. Case-sensitive match (only capital 'R')
SELECT name FROM students WHERE REGEXP_LIKE(name, '^r', 'c');
-- no rows  (because names start with capital R)

-- Q20. Bonus (MySQL 8+): replace all digits in email with '#'
SELECT email, REGEXP_REPLACE(email, '[0-9]', '#') AS masked FROM students;
