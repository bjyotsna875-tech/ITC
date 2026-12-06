--q1 Using a CTE, list customers whose **total revenue is above the average customer revenue**.


WITH jv_customer_revenue AS (
    SELECT
        c.customer_id,
        c.company_name,
        SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY c.customer_id, c.company_name
)
SELECT
    customer_id,
    company_name,
    ROUND(total_revenue::numeric, 2) AS total_revenue
FROM jv_customer_revenue
WHERE total_revenue > (
    SELECT AVG(total_revenue)
    FROM jv_customer_revenue
)
ORDER BY total_revenue DESC;
--ROW COUNT IS 30

--q2 

-- Q2 Using a **recursive CTE**, list everyone who reports to **Andrew Fuller (employee_id 2)** directly or indirectly, with their level (1 = direct).

WITH RECURSIVE j_employee_hierarchy AS (
    -- Direct reports to Andrew Fuller
    SELECT
        employee_id,
        first_name,
        last_name,
        reports_to,
        1 AS level
    FROM employees
    WHERE reports_to = 2

    UNION ALL

    -- Indirect reports
    SELECT
        e.employee_id,
        e.first_name,
        e.last_name,
        e.reports_to,
        h.level + 1
    FROM employees e
    JOIN j_employee_hierarchy h
        ON e.reports_to = h.employee_id
)
SELECT
    employee_id,
    first_name,
    last_name,
    reports_to,
    level
FROM j_employee_hierarchy
ORDER BY level, employee_id;
ROW COUNT IS 8

q3. For every product show its price, the **category average**, and the **% difference** from that average.


SELECT
    product_id,
    product_name,
    unit_price AS price,
    ROUND(
        AVG(unit_price) OVER (PARTITION BY category_id)::numeric,
        2
    ) AS category_average,
    ROUND(
        (
            (unit_price - AVG(unit_price) OVER (PARTITION BY category_id))
            / AVG(unit_price) OVER (PARTITION BY category_id)
        )::numeric * 100,
        2
    ) AS percentage_difference
FROM products
ORDER BY category_id, product_id;
ROW COUNT IS 77

--q4.Show **1997 revenue by month** with a **running total**.


WITH j_monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        SUM(od.unit_price * od.quantity * (1 - od.discount)) AS monthly_revenue
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    WHERE o.order_date >= '1997-01-01'
      AND o.order_date < '1998-01-01'
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT
    TO_CHAR(month, 'YYYY-MM') AS month,
    ROUND(monthly_revenue::numeric, 2) AS monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (ORDER BY month)::numeric,
        2
    ) AS running_total
FROM j_monthly_revenue
ORDER BY month;
ROW COUNT IS 12

--q5 Rank employees by **number of orders** using both `RANK()` and `DENSE_RANK()`.


WITH j_employee_orders AS (
    SELECT
        e.employee_id,
        e.first_name,
        e.last_name,
        COUNT(o.order_id) AS order_count
    FROM employees e
    LEFT JOIN orders o
        ON e.employee_id = o.employee_id
    GROUP BY e.employee_id, e.first_name, e.last_name
)
SELECT
    employee_id,
    first_name,
    last_name,
    order_count,
    RANK() OVER (ORDER BY order_count DESC) AS rank,
    DENSE_RANK() OVER (ORDER BY order_count DESC) AS dense_rank
FROM j_employee_orders
ORDER BY DESC, employee_id;
ROW COUNT IS 9

--q6 Show the **top 3 best-selling products (by quantity) in each category**.


WITH j_product_sales AS (
    SELECT
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name,
        SUM(od.quantity) AS total_quantity
    FROM categories c
    JOIN products p
        ON c.category_id = p.category_id
    JOIN order_details od
        ON p.product_id = od.product_id
    GROUP BY
        c.category_id,
        c.category_name,
        p.product_id,
        p.product_name
),
j_ranked_products AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY total_quantity DESC
        ) AS product_rank
    FROM j_product_sales
)
SELECT
    category_name,
    product_name,
    total_quantity,
    product_rank
FROM j_ranked_products
WHERE product_rank <= 3
ORDER BY category_id, product_rank;
ROW COUNT IS 24

-- Q7 For each customer, compute the **days since their previous order**; show only gaps **greater than 90 days**, largest first.


WITH j_order_gaps AS (
    SELECT
        customer_id,
        order_id,
        order_date,
        LAG(order_date) OVER (
            PARTITION BY customer_id
            ORDER BY order_date
        ) AS previous_order_date
    FROM orders
)
SELECT
    customer_id,
    order_id,
    order_date,
    previous_order_date,
    order_date - previous_order_date AS days_since_previous_order
FROM j_order_gaps
WHERE order_date - previous_order_date > 90
ORDER BY days_since_previous_order DESC;
ROW COUNT IS 152

--Q8 Show **revenue per quarter** and the **change vs the previous quarter**.

WITH j_quarterly_revenue AS (
    SELECT
        DATE_TRUNC('quarter', o.order_date) AS quarter,
        SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY DATE_TRUNC('quarter', o.order_date)
)
SELECT
    TO_CHAR(quarter, 'YYYY-Q') ||
        EXTRACT(QUARTER FROM quarter) AS quarter,
    ROUND(revenue::numeric, 2) AS revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY quarter))::numeric,
        2
    ) AS change_from_previous_quarter
FROM j_quarterly_revenue
ORDER BY quarter;
ROW COUNT IS 8

--Q9 Pivot: number of orders for `USA, Germany, Brazil, France, UK` (rows) by **year 1996 / 1997 / 1998** (columns).

SELECT
    c.country,
    COUNT(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 1996 THEN 1 END) AS "1996",
    COUNT(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 1997 THEN 1 END) AS "1997",
    COUNT(CASE WHEN EXTRACT(YEAR FROM o.order_date) = 1998 THEN 1 END) AS "1998"
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE c.country IN ('USA', 'Germany', 'Brazil', 'France', 'UK')
GROUP BY c.country
ORDER BY c.country;
ROW COUNT IS 5
    
--Q10 	Unpivot: turn each employee's `home_phone`, `extension` and `city` columns into rows of `(employee_id, attribute, value)`.


SELECT
    e.employee_id,
    v.attribute,
    v.value
FROM employees e
CROSS JOIN LATERAL (
    VALUES
        ('home_phone', e.home_phone),
        ('extension', e.extension),
        ('city', e.city)
) AS v(attribute, value)
ORDER BY e.employee_id, v.attribute;
ROW COUNT IS 27

--Q11 Create view `training.v_product_sales` (product, category, units sold, revenue). Query the top 10 by revenue.


CREATE SCHEMA IF NOT EXISTS training;

CREATE OR REPLACE VIEW training.j_v_product_sales AS
SELECT
    p.product_name AS product,
    c.category_name AS category,
    SUM(od.quantity) AS units_sold,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS revenue
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
JOIN order_details od
    ON p.product_id = od.product_id
GROUP BY
    p.product_id,
    p.product_name,
    c.category_name;

SELECT
    product,
    category,
    units_sold,
    ROUND(revenue::numeric, 2) AS revenue
FROM training.j_v_product_sales
ORDER BY revenue DESC
LIMIT 10;
ROW COUNT IS 10

--Q12 Create materialized view `training.mv_country_year` (ship country, year, revenue). Add the index required to run `REFRESH MATERIALIZED VIEW CONCURRENTLY` and run it.

CREATE SCHEMA IF NOT EXISTS training;

DROP MATERIALIZED VIEW IF EXISTS training.j_mv_country_year;

CREATE MATERIALIZED VIEW training.j_mv_country_year AS
SELECT
    o.ship_country,
    EXTRACT(YEAR FROM o.order_date)::integer AS order_year,
    SUM(
        od.unit_price * od.quantity * (1 - od.discount)
    ) AS revenue
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY
    o.ship_country,
    EXTRACT(YEAR FROM o.order_date)::integer;

CREATE UNIQUE INDEX j_ux_mv_country_year
ON training.j_mv_country_year (ship_country, order_year);

REFRESH MATERIALIZED VIEW CONCURRENTLY
    training.j_mv_country_year;

SELECT
    ship_country,
    order_year,
    ROUND(revenue::numeric, 2) AS revenue
FROM training.j_mv_country_year
ORDER BY ship_country, order_year;
ROW COUNT IS 62

--Q13 Create a **temp table** of discontinued products with their **last order date**. Prove (in a 2nd psql session) that it is not visible elsewhere.


CREATE TEMP TABLE j_discontinued_products AS
SELECT
    p.product_id,
    p.product_name,
    MAX(o.order_date) AS last_order_date
FROM products p
LEFT JOIN order_details od
    ON p.product_id = od.product_id
LEFT JOIN orders o
    ON od.order_id = o.order_id
WHERE p.discontinued = 1
GROUP BY
    p.product_id,
    p.product_name;

SELECT *
FROM j_discontinued_products
ORDER BY last_order_date DESC;
ROW COUNT IS 10

--Q14  Write function `training.fn_employee_sales(p_emp INT, p_year INT) RETURNS NUMERIC`. Use it to list 1997 sales for every employee.

CREATE SCHEMA IF NOT EXISTS training;

CREATE OR REPLACE FUNCTION training.j_fn_employee_sales(
    p_emp INT,
    p_year INT
)
RETURNS NUMERIC
LANGUAGE SQL
AS $$
    SELECT COALESCE(
        SUM(od.unit_price * od.quantity * (1 - od.discount)),
        0
    )::NUMERIC
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    WHERE o.employee_id = p_emp
      AND EXTRACT(YEAR FROM o.order_date) = p_year;
$$;

SELECT
    e.employee_id,
    e.first_name,
    e.last_name,
    ROUND(
        training.j_fn_employee_sales(e.employee_id, 1997),
        2
    ) AS sales_199
	ROW COUNT IS 10
	
--Q15 Write procedure `training.sp_restock(p_product INT, p_qty INT)` that:
    - raises an error if `p_qty <= 0`
    - raises an error if the product doesn't exist
    - adds stock and writes a row to `training.stock_audit`
    Test it inside `BEGIN … ROLLBACK`.

CREATE SCHEMA IF NOT EXISTS training;

CREATE TABLE IF NOT EXISTS training.j_stock_audit (
    audit_id       BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id     INT NOT NULL,
    quantity_added INT NOT NULL,
    restocked_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE PROCEDURE training.j_sp_restock(
    p_product INT,
    p_qty INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Check that the quantity is positive
    IF p_qty <= 0 THEN
        RAISE EXCEPTION 'Restock quantity must be greater than 0';
    END IF;

    -- Add the quantity to stock
    UPDATE products
    SET units_in_stock = units_in_stock + p_qty
    WHERE product_id = p_product;

    -- Check whether the product exists
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Product ID % does not exist', p_product;
    END IF;

    -- Record the change in the audit table
    INSERT INTO training.j_stock_audit (
        product_id,
        quantity_added
    )
    VALUES (
        p_product,
        p_qty
    );
END;
$$;
#NOTICE:  schema "training" already exists, skipping
NOTICE:  relation "j_stock_audit" already exists, skipping
CREATE PROCEDURE

Query returned successfully in 57 msec.

Q16 Create `training.od_copy` from `order_details` (orders < 10260), then insert orders < 10255 again to create duplicates. **Find** the duplicate keys, **delete** the extras keeping one, and confirm the final count.



CREATE SCHEMA IF NOT EXISTS training;

DROP TABLE IF EXISTS training.j_od_copy;

-- Create the copy
CREATE TABLE training.j_od_copy AS
SELECT *
FROM order_details
WHERE order_id < 10260;

-- Insert some rows again to deliberately create duplicates
INSERT INTO training.j_od_copy
SELECT *
FROM order_details
WHERE order_id < 10255;

-- Find duplicate keys
SELECT
    order_id,
    product_id,
    COUNT(*) AS duplicate_count
FROM training.j_od_copy
GROUP BY order_id, product_id
HAVING COUNT(*) > 1
ORDER BY order_id, product_id;

-- Delete duplicate rows, keeping one copy
DELETE FROM training.j_od_copy
WHERE ctid IN (
    SELECT ctid
    FROM (
        SELECT
            ctid,
            ROW_NUMBER() OVER (
                PARTITION BY order_id, product_id
                ORDER BY ctid
            ) AS rn
        FROM training.j_od_copy
    ) x
    WHERE rn > 1
);

-- Confirm that no duplicates remain
SELECT
    order_id,
    product_id,
    COUNT(*) AS row_count
FROM training.j_od_copy
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

-  Confirm final count
SELECT COUNT(*) AS final_count
FROM training.j_od_copy;
