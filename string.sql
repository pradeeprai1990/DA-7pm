CREATE DATABASE IF NOT EXISTS string_practice;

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






