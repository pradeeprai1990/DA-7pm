-- =====================================================================
--  DAY 8 : SELF JOIN & RIGHT JOIN  |  Dataset + Examples + 10 Practice Qs
--  Run this whole file in MySQL Workbench (MySQL 8.0+)
-- =====================================================================

DROP DATABASE IF EXISTS day8_joins;
CREATE DATABASE day8_joins;
USE day8_joins;

-- ---------------------------------------------------------------------
-- TABLE 1 : departments   (Finance & Marketing have NO employees)
-- ---------------------------------------------------------------------
CREATE TABLE departments (
    dept_id    INT PRIMARY KEY,
    dept_name  VARCHAR(50),
    location   VARCHAR(50)
);

INSERT INTO departments VALUES
(1, 'HR',        'Jaipur'),
(2, 'Sales',     'Mumbai'),
(3, 'IT',        'Pune'),
(4, 'Finance',   'Delhi'),
(5, 'Marketing', 'Bangalore');

-- ---------------------------------------------------------------------
-- TABLE 2 : employees
--   manager_id points to emp_id of the SAME table  -> used for SELF JOIN
--   Amit has no manager (NULL), Pooja has no department (NULL)
-- ---------------------------------------------------------------------
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    emp_name    VARCHAR(50),
    dept_id     INT,
    manager_id  INT,
    salary      INT,
    city        VARCHAR(50)
);

INSERT INTO employees VALUES
(1,  'Amit Sharma',  3,    NULL, 150000, 'Delhi'),
(2,  'Priya Verma',  1,    1,     75000, 'Jaipur'),
(3,  'Rahul Gupta',  2,    1,     80000, 'Mumbai'),
(4,  'Sneha Joshi',  3,    1,     95000, 'Pune'),
(5,  'Vikram Singh', 2,    3,     45000, 'Mumbai'),
(6,  'Neha Kapoor',  2,    3,     85000, 'Delhi'),
(7,  'Arjun Mehta',  3,    4,     60000, 'Pune'),
(8,  'Kavya Nair',   3,    4,     62000, 'Bangalore'),
(9,  'Rohan Das',    1,    2,     40000, 'Jaipur'),
(10, 'Pooja Rani',   NULL, 3,     35000, 'Delhi');

SELECT * FROM departments;
SELECT * FROM employees;


-- =====================================================================
--  PART A : SELF JOIN  (a table joined with itself using 2 aliases)
-- =====================================================================

-- A1. Every employee with their manager's name  (9 rows - Amit is skipped)
SELECT e.emp_name AS employee,
       m.emp_name AS manager
FROM employees e
JOIN employees m
  ON e.manager_id = m.emp_id;

-- A2. Include employees who have no manager (LEFT self join)  (10 rows)
SELECT e.emp_name AS employee,
       COALESCE(m.emp_name, 'No Manager') AS manager
FROM employees e
LEFT JOIN employees m
  ON e.manager_id = m.emp_id;

-- A3. Employees who earn MORE than their manager  (Neha 85000 > Rahul 80000)
SELECT e.emp_name AS employee, e.salary AS emp_salary,
       m.emp_name AS manager,  m.salary AS mgr_salary
FROM employees e
JOIN employees m
  ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;

-- A4. Pairs of employees living in the SAME city  (6 pairs)
--     e1.emp_id < e2.emp_id removes self-pairs and duplicates (A-B / B-A)
SELECT e1.emp_name AS employee_1,
       e2.emp_name AS employee_2,
       e1.city
FROM employees e1
JOIN employees e2
  ON e1.city = e2.city
 AND e1.emp_id < e2.emp_id
ORDER BY e1.city;

-- A5. How many people report to each manager
SELECT m.emp_name AS manager,
       COUNT(e.emp_id) AS team_size
FROM employees e
JOIN employees m
  ON e.manager_id = m.emp_id
GROUP BY m.emp_name
ORDER BY team_size DESC;


-- =====================================================================
--  PART B : RIGHT JOIN  (ALL rows from the RIGHT table + matches from left)
-- =====================================================================

-- B1. All departments with their employees  (11 rows)
--     Finance & Marketing appear with NULL employee
--     Pooja (no department) does NOT appear
SELECT d.dept_name, e.emp_name
FROM employees e
RIGHT JOIN departments d
  ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.emp_id;

-- B2. Departments that have NO employees  (Finance, Marketing)
SELECT d.dept_name, d.location
FROM employees e
RIGHT JOIN departments d
  ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

-- B3. Employee count per department (0 for empty departments)
--     Use COUNT(e.emp_id), NOT COUNT(*)  -> COUNT(*) would give 1 for empty depts
SELECT d.dept_name,
       COUNT(e.emp_id) AS total_employees
FROM employees e
RIGHT JOIN departments d
  ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY d.dept_id;

-- B4. Same result as B1 written as a LEFT JOIN (swap the table order)
SELECT d.dept_name, e.emp_name
FROM departments d
LEFT JOIN employees e
  ON e.dept_id = d.dept_id
ORDER BY d.dept_id, e.emp_id;

-- B5. Compare: LEFT JOIN keeps ALL employees (Pooja shows, Finance/Marketing do not)
SELECT e.emp_name, d.dept_name
FROM employees e
LEFT JOIN departments d
  ON e.dept_id = d.dept_id;


-- =====================================================================
--  PART C : 10 BASIC PRACTICE QUESTIONS  (try first, then check solutions)
-- =====================================================================
-- Q1.  Show every employee's name with their manager's name.
-- Q2.  Show all employees with their manager (show 'No Manager' if none).
-- Q3.  Find the employee(s) who have NO manager.
-- Q4.  List all employees who report to 'Rahul Gupta'.
-- Q5.  Show employee name, manager name AND manager's city.
-- Q6.  Show all departments with their employee names (use RIGHT JOIN).
-- Q7.  Find departments that have no employees (use RIGHT JOIN).
-- Q8.  Show each department with its number of employees, including 0.
-- Q9.  Show each department with its total salary (show 0 if empty).
-- Q10. Show employee name, department name and manager name together.


-- ---------------------------- SOLUTIONS ------------------------------

-- Q1  (9 rows)
SELECT e.emp_name AS employee, m.emp_name AS manager
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id;

-- Q2  (10 rows)
SELECT e.emp_name AS employee, COALESCE(m.emp_name, 'No Manager') AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Q3  (Amit Sharma)
SELECT e.emp_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id
WHERE m.emp_id IS NULL;

-- Q4  (Vikram Singh, Neha Kapoor, Pooja Rani)
SELECT e.emp_name AS employee
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id
WHERE m.emp_name = 'Rahul Gupta';

-- Q5
SELECT e.emp_name AS employee, m.emp_name AS manager, m.city AS manager_city
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id;

-- Q6  (11 rows)
SELECT d.dept_name, e.emp_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- Q7  (Finance, Marketing)
SELECT d.dept_name
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

-- Q8  (HR 2, Sales 3, IT 4, Finance 0, Marketing 0)
SELECT d.dept_name, COUNT(e.emp_id) AS total_employees
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name;

-- Q9  (HR 115000, Sales 210000, IT 367000, Finance 0, Marketing 0)
SELECT d.dept_name, COALESCE(SUM(e.salary), 0) AS total_salary
FROM employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name;

-- Q10 (self join + right join together)
SELECT e.emp_name AS employee, d.dept_name, m.emp_name AS manager
FROM employees e
LEFT JOIN employees m   ON e.manager_id = m.emp_id
RIGHT JOIN departments d ON e.dept_id = d.dept_id;
