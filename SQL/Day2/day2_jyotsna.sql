--Q.1 1) With INNER and LEFT JOIN, list every merchant with its transaction count and fraud count (is_fraud = true), including merchants with no transactions. Then find merchants with no transactions at all (anti-join: LEFT JOIN ... WHERE t.transaction_id IS NULL)
--INNER only merchants that have transactions
SELECT m.merchant_id,m.merchant_name,
       COUNT(t.transaction_id) AS transaction_count,
       COUNT(t.transaction_id)
           FILTER (WHERE t.is_fraud = true) AS fraud_count
FROM merchants m
INNER JOIN transactions t
    ON m.merchant_id = t.merchant_id
GROUP BY m.merchant_id;
--ROW COUNT 500


---LEFT JOIN every merchant, including merchants with zero transactions.
SELECT m.merchant_id,m.merchant_name,
       COUNT(t.transaction_id) AS transaction_count,
       COUNT(t.transaction_id)
       FILTER (WHERE t.is_fraud = true) AS fraud_count
FROM merchants m
LEFT JOIN transactions t
ON m.merchant_id = t.merchant_id
GROUP BY m.merchant_id;
---ROW COUNT 500


---ANTI JOIN only merchants with no transactions.
SELECT m.merchant_id, m.merchant_name
FROM merchants m
LEFT JOIN transactions t
    ON m.merchant_id = t.merchant_id
WHERE t.transaction_id IS NULL;
-- ROW COUNT IS ZERO
--Q2 2) Join transactions to a derived table of average amount per merchant category, and return transactions more than 2x their category average, highest first.


SELECT t.transaction_id, m.merchant_name,m.category,
       t.amount,
       a.avg_amount
FROM transactions t
JOIN merchants m
ON t.merchant_id = m.merchant_id
JOIN (
    SELECT m2.category,
           AVG(t2.amount) AS avg_amount
    FROM transactions t2
    JOIN merchants m2
    ON t2.merchant_id = m2.merchant_id
    GROUP BY m2.category
) a
ON m.category = a.category
WHERE t.amount > 2 * a.avg_amount


ORDER BY t.amount DESC;
--row count 15


--q.3  Write three subqueries: a scalar subquery in SELECT (each category's share of total fraud amount), an IN subquery in WHERE (transactions at the 10 merchants with the most fraud), and a correlated EXISTS (merchants with at least one fraud above 1,000).


SELECT m.category,
       SUM(t.amount) AS category_fraud_amount,
ROUND(
       100.0 * SUM(t.amount) /
           NULLIF(
               (SELECT SUM(amount)
                FROM transactions
                WHERE is_fraud = true),
               0
           ),
           2
       ) AS fraud_share_percentage
FROM merchants m
JOIN transactions t
ON m.merchant_id = t.merchant_id
WHERE t.is_fraud = true
GROUP BY m.category
ORDER BY category_fraud_amount DESC;
--ROW COUNT IS 10


-- IN subquery in WHERE


SELECT t.transaction_id, t.merchant_id, m.merchant_name,
       t.amount,
       t.is_fraud
FROM transactions t
JOIN merchants m
ON t.merchant_id = m.merchant_id
WHERE t.merchant_id IN (
    SELECT merchant_id
    FROM transactions
    WHERE is_fraud = true
    GROUP BY merchant_id
    ORDER BY COUNT(*) DESC
    LIMIT 10
)
ORDER BY t.amount DESC;
---ROW COUNT 119


--. Correlated EXISTS subquery
SELECT m.merchant_id,m.merchant_name,
       m.category
FROM merchants m
WHERE EXISTS (
    SELECT 1
    FROM transactions t
    WHERE t.merchant_id = m.merchant_id
      AND t.is_fraud = true
      AND t.amount > 1000
);
---ROW COUNT IS 39


--Q.4  Rewrite one of your subqueries as a CTE (WITH ...) and explain in two sentences which version is easier to read and why.
WITH top_10_merchants AS (
    SELECT merchant_id FROM transactions
       WHERE is_fraud = true
          GROUP BY merchant_id
    ORDER BY COUNT(*) DESC
    LIMIT 10
)
SELECT t.transaction_id,t.merchant_id, m.merchant_name,
       t.amount,
       t.is_fraud
FROM transactions t
JOIN merchants m
ON t.merchant_id = m.merchant_id


WHERE t.merchant_id IN (
    SELECT merchant_id
    FROM top_10_merchants
)
ORDER BY t.amount DESC;
--ROW COUNT IS 119
--- CTE version is easier to read because it separates finding the top 10 merchants from the main query.