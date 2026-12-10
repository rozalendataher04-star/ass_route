/*
  Assumed schema (adjust names to match your files):
  company(company_id, company_name)  -- company.csv
  items(item_id, item_name, price, company_id)  -- items.csv
  employees_new(emp_id, emp_fname, emp_lname, emp_dept)  -- employees.csv
  departments_new(dept_code, dept_name, dept_budget)  -- departments.csv
*/

-- ======================= PART 1: SUBQUERIES =======================

-- 1. Average price of each company's products
SELECT c.company_name, AVG(i.price) AS average_price
FROM company c
JOIN items i ON i.company_id = c.company_id
GROUP BY c.company_id, c.company_name;

-- 2. Companies whose average price > overall average price
SELECT c.company_name, AVG(i.price) AS average_price
FROM company c
JOIN items i ON i.company_id = c.company_id
GROUP BY c.company_id, c.company_name
HAVING AVG(i.price) > (SELECT AVG(price) FROM items);

-- 3. Items with price > average price of all items
SELECT item_id, item_name, price, company_id
FROM items
WHERE price > (SELECT AVG(price) FROM items);

-- 4. Employees in departments with budget > average budget
SELECT emp_id, emp_fname, emp_lname, emp_dept AS dept_code
FROM employees_new
WHERE emp_dept IN (
    SELECT dept_code
    FROM departments_new
    WHERE dept_budget > (SELECT AVG(dept_budget) FROM departments_new)
);

-- 5. Departments with more employees than the average per department
SELECT d.dept_code, d.dept_name
FROM departments_new d
JOIN employees_new e ON e.emp_dept = d.dept_code
GROUP BY d.dept_code, d.dept_name
HAVING COUNT(e.emp_id) > (
    SELECT AVG(emp_count)
    FROM (SELECT COUNT(*) AS emp_count
          FROM employees_new
          GROUP BY emp_dept) t
);

-- 6. Items cheaper than the average price of the same company
SELECT i.item_id, i.item_name, i.price, i.company_id
FROM items i
WHERE i.price < (
    SELECT AVG(i2.price)
    FROM items i2
    WHERE i2.company_id = i.company_id
);

-- 7. Departments with exactly one employee
SELECT d.dept_code, d.dept_name, COUNT(e.emp_id) AS employee_count
FROM departments_new d
JOIN employees_new e ON e.emp_dept = d.dept_code
GROUP BY d.dept_code, d.dept_name
HAVING COUNT(e.emp_id) = 1;

-- 8. Companies whose average price = the minimum average price
SELECT c.company_name, AVG(i.price) AS average_price
FROM company c
JOIN items i ON i.company_id = c.company_id
GROUP BY c.company_id, c.company_name
HAVING AVG(i.price) = (
    SELECT MIN(avg_price)
    FROM (SELECT AVG(price) AS avg_price
          FROM items
          GROUP BY company_id) t
);

-- 9. Employees whose department budget < average budget
SELECT emp_id, emp_fname, emp_lname, emp_dept AS dept_code
FROM employees_new
WHERE emp_dept IN (
    SELECT dept_code
    FROM departments_new
    WHERE dept_budget < (SELECT AVG(dept_budget) FROM departments_new)
);


-- ============================ PART 2: CTEs ============================

-- Q1. Items with price > average price
WITH avg_price AS (
    SELECT AVG(price) AS avg_item_price
    FROM items
)
SELECT i.*
FROM items i
CROSS JOIN avg_price a
WHERE i.price > a.avg_item_price;

-- Q2. Number of items per company
WITH item_count AS (
    SELECT company_id, COUNT(*) AS item_count
    FROM items
    GROUP BY company_id
)
SELECT c.company_name, ic.item_count
FROM item_count ic
JOIN company c ON c.company_id = ic.company_id;

-- Q3. Companies with average price > 2000
WITH company_avg AS (
    SELECT company_id, AVG(price) AS avg_price
    FROM items
    GROUP BY company_id
)
SELECT c.company_name, ca.avg_price
FROM company_avg ca
JOIN company c ON c.company_id = ca.company_id
WHERE ca.avg_price > 2000;

-- Q4. Employee full name with department name
WITH emp_dept AS (
    SELECT CONCAT(e.emp_fname, ' ', e.emp_lname) AS full_name,
           d.dept_name
    FROM employees_new e
    JOIN departments_new d ON d.dept_code = e.emp_dept
)
SELECT full_name, dept_name
FROM emp_dept;

-- Q5. Departments with budget > average budget
WITH avg_budget AS (
    SELECT AVG(dept_budget) AS avg_dept_budget
    FROM departments_new
)
SELECT d.*
FROM departments_new d
CROSS JOIN avg_budget a
WHERE d.dept_budget > a.avg_dept_budget;

-- Q6. Departments with more than one employee
WITH dept_emp_count AS (
    SELECT emp_dept AS dept_code, COUNT(*) AS emp_count
    FROM employees_new
    GROUP BY emp_dept
)
SELECT d.dept_code, d.dept_name, dc.emp_count
FROM dept_emp_count dc
JOIN departments_new d ON d.dept_code = dc.dept_code
WHERE dc.emp_count > 1;

-- Q7. Companies whose average price < overall average price
WITH overall AS (
    SELECT AVG(price) AS overall_avg
    FROM items
),
company_avg AS (
    SELECT company_id, AVG(price) AS avg_price
    FROM items
    GROUP BY company_id
)
SELECT c.company_name, ca.avg_price
FROM company_avg ca
JOIN company c ON c.company_id = ca.company_id
CROSS JOIN overall o
WHERE ca.avg_price < o.overall_avg;
