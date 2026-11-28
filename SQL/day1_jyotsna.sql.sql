--QN1  List every table in Northwind that has a **composite primary key**. *(Hint: `pg_constraint`,`conkey`)*
--my notes of understaing regarding the question1
--composite key uses two or more columns together
--to find table whose  PRIMARY KEY contains more than one column.
--pg_constraint is a builtin postgresystem catalog ,stores info about keys
--conrelid is objectid ,internalid. ::rregclss is typecast that converts internal table objectid into readable tablename
-- conkey contains columns that are part of the constraint.
SELECT
    conrelid ::regclass AS table_name
FROM pg_constraint
WHERE contype = 'p'
  AND array_length(conkey, 1) > 1;
-- ROW COUNT IS 16


--QN2 Which tables hold a **foreign key that references `products`**?
SELECT conrelid::regclass AS table_name
FROM pg_constraint
WHERE contype = 'f'
  AND confrelid = 'products'::regclass;
-- ROW COUNT IS 1
  
--Q3  In your own words (as a SQL comment), name the relationship type between:
 customers- orders: one-to-many relationship
 orders - products: many-to-many relationship
 employees - employees: self referencing relationship
 
--Q4  List the **distinct cities** in Germany where customers are located, alphabetically.  
SELECT DISTINCT city
FROM customers
WHERE country = 'Germany'
ORDER BY city;
--ROW COUNT IS 11

--Q5  Show the **top 5 most expensive** products that are **not discontinued**.
SELECT product_id, unit_price 
FROM products 
WHERE discontinued = 0
ORDER BY unit_price DESC
LIMIT 5;
-- ROW COUNT IS 5

--Q6 Find products priced **between 15 and 25** whose name contains **"ch"** in any case.
SELECT product_id,unit_price,product_name
FROM products
WHERE unit_price BETWEEN 15 AND 25
AND product_name LIKE '%ch%';
--ROW COUNT IS 1

--Q7 List customers with **no fax number**, showing the text `No Fax` instead of NULL.
SELECT customer_id,company_name,
COALESCE(fax,'NO FAX') AS Fax
FROM customers
WHERE fax IS NULL;
--ROW COUNT IS 22

--Q8 Classify every product as `Out of stock` (stock = 0), `Reorder` (stock ≤ reorder level) or `Ok'
SELECT product_name,units_in_stock,reorder_level,
    CASE
    WHEN units_in_stock =0 THEN 'Out of stock'
    WHEN units_in_stock <= reorder_level THEN 'Reorder'
	ELSE 'OK'
 END AS stock_status
FROM products;
--ROW COUNT IS 77	
	

--Q10 Show each employee as `First LASTNAME` and their **years of service as of 1998‑12‑31**, longest first.
SELECT 
first_name ||''|| UPPER(last_name) AS employee_name,
EXTRACT (
       YEAR FROM AGE(DATE '1998-12-31',hire_date)) AS years_of_service	
FROM employees
ORDER BY years_of_service DESC;
--ROW COUNT IS 9

--Q11 Average **days to ship** per shipper (`ship_via`) for shipped orders only, rounded to 1 decimal.
SELECT ship_via,
  ROUND(AVG(shipped_date - order_date), 1) AS avg_days_to_ship
FROM orders
WHERE shipped_date IS NOT NULL
GROUP BY ship_via
ORDER BY ship_via;
--ROW COUNT IS 3

--Q12  Countries with **more than 5 customers**.
SELECT country, COUNT(*) AS customer_count
FROM customers
GROUP BY country
HAVING COUNT(*) > 5;
--ROW COUNT IS 5

--Q13  Total **freight per ship country in 1998**, only where total freight > 1000, highest first.
SELECT ship_country,
       SUM(freight) AS total_freight
FROM orders
WHERE order_date >= '1998-01-01'
AND order_date < '1999-01-01'
GROUP BY ship_country
HAVING SUM(freight) > 1000
ORDER BY total_freight DESC;
--ROW COUNT IS 8

--Q14 All orders **shipped late** with the number of days late, worst first
SELECT order_id,required_date,shipped_date,
    shipped_date - required_date AS days_late
FROM orders
WHERE shipped_date > required_date
ORDER BY days_late DESC;
--ROW COUNT IS 37

--Q15 Product count and average price **per category**, only categories whose average price > 25.
SELECT category_id,
  COUNT(*) AS product_count,
 AVG(unit_price) AS average_price
FROM products
GROUP BY category_id
HAVING AVG(unit_price) > 25;
--ROW COUNT IS 5

--Q16  Why does this query fail? Explain, then fix it.
--we need to use 'HAVING' to filter the result of count()
--WHERE filters rows before GROUP BY
SELECT ship_country, COUNT(*) AS n
FROM orders
GROUP BY ship_country
HAVING COUNT(*) > 20;
--ROW COUNT IS 13

--Q17  Using PostgreSQL's `DISTINCT ON`, show the **most expensive product in each category**.
SELECT DISTINCT ON (category_id)
category_id,
   product_name,
   unit_price      
FROM products
ORDER BY category_id, unit_price DESC;
-- 8 rows




  