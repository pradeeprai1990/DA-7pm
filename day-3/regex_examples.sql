-- =====================================================
-- MySQL Day 3: Regular Expressions - all examples
-- Run regex_dataset.sql first
-- =====================================================

USE regex_practice;


-- -----------------------------------------------------
-- PART 1: REGEX PATTERNS (REGEXP operator)
-- -----------------------------------------------------

-- Example 1: Starts with  [^]
-- ^ anchors the match to the very beginning of the text.
SELECT full_name, city
FROM customers
WHERE full_name REGEXP '^A';
-- Expected: 4 row(s)

-- Example 2: Ends with  [$]
-- $ anchors the match to the very end of the text.
SELECT full_name, email
FROM customers
WHERE email REGEXP 'gmail\\.com$';
-- Expected: 7 row(s)

-- Example 3: Contains  [abc]
-- With no anchors, the pattern can match anywhere in the text.
SELECT full_name, city
FROM customers
WHERE city REGEXP 'pur';
-- Expected: 2 row(s)

-- Example 4: Any single character  [.]
-- A dot matches exactly one character of any kind.
SELECT city
FROM customers
WHERE city REGEXP '^.u';
-- Expected: 4 row(s)

-- Example 5: OR: one of several  [|]
-- The pipe means either the pattern on the left or the one on the right.
SELECT full_name, city
FROM customers
WHERE city REGEXP 'Delhi|Mumbai|Pune';
-- Expected: 3 row(s)

-- Example 6: Character set  [[ ]]
-- Square brackets match any ONE character from the list inside.
SELECT city
FROM customers
WHERE city REGEXP '^[AEIOU]';
-- Expected: 3 row(s)

-- Example 7: NOT in the set  [[^ ]]
-- A ^ just inside the brackets flips the set: any character EXCEPT these.
SELECT city
FROM customers
WHERE city REGEXP '^[^AEIOU]';
-- Expected: 12 row(s)

-- Example 8: Range of characters  [[a-z]]
-- A hyphen inside brackets gives a range: [A-E], [0-9], [a-z].
SELECT product_code, product_name
FROM products
WHERE product_code REGEXP '^[A-E]';
-- Expected: 6 row(s)

-- Example 9: Zero or more  [*]
-- * lets the item before it repeat any number of times, including zero.
SELECT full_name, phone
FROM customers
WHERE phone REGEXP '^[0-9]*$';
-- Expected: 10 row(s)

-- Example 10: One or more  [+]
-- + needs the item before it at least once, then allows repeats.
SELECT full_name, email
FROM customers
WHERE email REGEXP '[0-9]+@';
-- Expected: 2 row(s)

-- Example 11: Optional character  [?]
-- ? makes the item before it optional: it appears once or not at all.
SELECT product_name, description
FROM products
WHERE description REGEXP 'colou?r';
-- Expected: 3 row(s)

-- Example 12: Exact count  [{n}]
-- {n} means the item before it repeats exactly n times.
SELECT full_name, pincode
FROM customers
WHERE pincode REGEXP '^[0-9]{6}$';
-- Expected: 14 row(s)

-- Example 13: Between m and n times  [{m,n}]
-- {m,n} repeats the item at least m and at most n times. {m,} means m or more.
SELECT product_name
FROM products
WHERE product_name REGEXP '^[A-Za-z]{2,4} ';
-- Expected: 4 row(s)

-- Example 14: Grouping  [( )]
-- Parentheses group part of a pattern, so | or a quantifier applies to the whole group.
SELECT product_code, product_name
FROM products
WHERE product_code REGEXP '^(ELEC|BOOK)-';
-- Expected: 5 row(s)

-- Example 15: POSIX character classes  [[[:class:]]]
-- Named classes: [[:digit:]], [[:alpha:]], [[:alnum:]], [[:space:]], [[:punct:]].
SELECT full_name, phone
FROM customers
WHERE phone REGEXP '[[:space:]]';
-- Expected: 3 row(s)

-- Example 16: Escaping special characters  [\\]
-- To search for a symbol that has a regex meaning ( . + ? * ( ) [ ] ), put \\ in front of it.
SELECT full_name, phone
FROM customers
WHERE phone REGEXP '\\+';
-- Expected: 2 row(s)

-- Example 17: NOT REGEXP  [NOT]
-- NOT REGEXP returns the rows that do NOT match. Here: badly formatted emails.
SELECT full_name, email
FROM customers
WHERE email NOT REGEXP
  '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$';
-- Expected: 3 row(s)

-- Example 18: Case-sensitive matching  ['c']
-- REGEXP ignores case by default. Pass the 'c' flag to REGEXP_LIKE to make it case-sensitive.
SELECT product_code,
  product_code REGEXP '^[A-Z]{4}-[0-9]{4}$' AS default_match,
  REGEXP_LIKE(product_code,
    '^[A-Z]{4}-[0-9]{4}$', 'c') AS case_sensitive
FROM products
WHERE product_id IN (1, 9, 11, 12);
-- Expected: 4 row(s)


-- -----------------------------------------------------
-- PART 2: REGEX FUNCTIONS (MySQL 8.0+)
-- -----------------------------------------------------

-- Example 19: REGEXP_LIKE()  [fn]
-- REGEXP_LIKE(text, pattern, flags) returns 1 or 0, like REGEXP, but accepts match flags.
SELECT customer_id, full_name
FROM customers
WHERE REGEXP_LIKE(full_name, '^[a-z]', 'c');
-- Expected: 1 row(s)

-- Example 20: REGEXP_INSTR()  [fn]
-- REGEXP_INSTR(text, pattern) returns the position where the match starts, or 0 if none.
SELECT email,
  REGEXP_INSTR(email, '@') AS at_position
FROM customers
LIMIT 6;
-- Expected: 6 row(s)

-- Example 21: REGEXP_SUBSTR(): extract text  [fn]
-- REGEXP_SUBSTR(text, pattern) returns the part of the text that matched.
SELECT email,
  REGEXP_SUBSTR(email, '[^@]+$') AS domain
FROM customers
LIMIT 6;
-- Expected: 6 row(s)

-- Example 22: REGEXP_SUBSTR(): Nth match  [fn]
-- Arguments: REGEXP_SUBSTR(text, pattern, start_pos, occurrence). Returns NULL if no match.
SELECT product_name,
  REGEXP_SUBSTR(description, '[0-9]+') AS first_num,
  REGEXP_SUBSTR(description, '[0-9]+', 1, 2) AS second_num
FROM products
WHERE category = 'Electronics';
-- Expected: 4 row(s)

-- Example 23: REGEXP_REPLACE(): clean data  [fn]
-- REGEXP_REPLACE(text, pattern, replacement) replaces every match.
SELECT full_name, phone,
  REGEXP_REPLACE(phone, '[^0-9]', '') AS digits_only
FROM customers
WHERE phone REGEXP '[^0-9]';
-- Expected: 5 row(s)

-- Example 24: REGEXP_REPLACE(): fix text  [fn]
-- Use it to standardise spelling or format across a column.
SELECT product_name,
  REGEXP_REPLACE(description, 'colour', 'color') AS cleaned
FROM products
WHERE description REGEXP 'colour';
-- Expected: 2 row(s)


-- -----------------------------------------------------
-- PART 3: REAL-WORLD USE CASES
-- -----------------------------------------------------

-- Example 25: Find invalid mobile numbers  [use]
-- Clean the phone, keep the last 10 digits, then check the Indian mobile rule: starts with 6-9, 10 digits.
SELECT full_name, phone
FROM customers
WHERE RIGHT(REGEXP_REPLACE(phone, '[^0-9]', ''), 10)
      NOT REGEXP '^[6-9][0-9]{9}$';
-- Expected: 2 row(s)

-- Example 26: Data quality report  [use]
-- REGEXP returns 1 or 0, so SUM() counts the rows that pass each check.
SELECT COUNT(*) AS total,
  SUM(email REGEXP
    '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$')
    AS valid_email,
  SUM(pincode REGEXP '^[0-9]{6}$') AS valid_pincode,
  SUM(RIGHT(REGEXP_REPLACE(phone, '[^0-9]', ''), 10)
      REGEXP '^[6-9][0-9]{9}$') AS valid_mobile
FROM customers;
-- Expected: 1 row(s)

-- Example 27: Segment with CASE + REGEXP  [use]
-- Combine REGEXP with CASE to label rows, then GROUP BY the label.
SELECT CASE
    WHEN email REGEXP 'gmail' THEN 'Gmail'
    WHEN email REGEXP 'yahoo' THEN 'Yahoo'
    WHEN email REGEXP '\\.co\\.in$|wscubetech' THEN 'Company'
    ELSE 'Other'
  END AS provider,
  COUNT(*) AS customers
FROM customers
GROUP BY provider
ORDER BY customers DESC, provider;
-- Expected: 4 row(s)


-- -----------------------------------------------------
-- PRACTICE QUESTIONS: ANSWERS
-- -----------------------------------------------------

-- Q1. Customers whose name ends with the letter a
SELECT full_name FROM customers WHERE full_name REGEXP 'a$';

-- Q2. Cities that contain 'bad'
SELECT city FROM customers WHERE city REGEXP 'bad';

-- Q3. Products whose name contains a digit
SELECT product_name FROM products WHERE product_name REGEXP '[0-9]';

-- Q4. Yahoo customers (.com or .in)
SELECT full_name, email FROM customers WHERE email REGEXP 'yahoo\\.(com|in)$';

-- Q5. Phones that are exactly 10 digits and nothing else
SELECT full_name, phone FROM customers WHERE phone REGEXP '^[0-9]{10}$';

-- Q6. Product codes that break the AAAA-9999 rule (case-sensitive)
SELECT product_code FROM products WHERE NOT REGEXP_LIKE(product_code, '^[A-Z]{4}-[0-9]{4}$', 'c');

-- Q7. Username part of each email (before the @)
SELECT email, REGEXP_SUBSTR(email, '^[^@]+') AS username FROM customers;

-- Q8. Remove spaces and hyphens from phone numbers
SELECT phone, REGEXP_REPLACE(phone, '[ -]', '') AS cleaned FROM customers;

-- Q9. Number of customers per email domain
SELECT REGEXP_SUBSTR(email, '[^@]+$') AS domain, COUNT(*) AS customers FROM customers GROUP BY domain ORDER BY customers DESC;

-- Q10. Names with a doubled vowel (aa, ee, ii, oo, uu)
SELECT full_name FROM customers WHERE full_name REGEXP 'aa|ee|ii|oo|uu';
