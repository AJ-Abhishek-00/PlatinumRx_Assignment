-- 04_Clinic_Queries.sql
-- Solutions for Clinic Management System questions

-- Assume :year_param is the target year (replace with 2021 or a parameter in your environment)

-- 1. Find the revenue we got from each sales channel in a given year
SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021  -- replace 2021 with your target year
GROUP BY sales_channel;

-- 2. Find top 10 the most valuable customers for a given year
SELECT
    cs.uid,
    c.name,
    SUM(cs.amount) AS total_revenue
FROM clinic_sales cs
JOIN customer c
    ON c.uid = cs.uid
WHERE YEAR(cs.datetime) = 2021  -- replace 2021 with your target year
GROUP BY cs.uid, c.name
ORDER BY total_revenue DESC
LIMIT 10;

-- 3. Find month wise revenue, expense, profit , status (profitable / not-profitable) for a given year
WITH revenue AS (
    SELECT
        DATE_FORMAT(datetime, '%Y-%m') AS year_month,
        SUM(amount) AS total_revenue
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021  -- replace with desired year
    GROUP BY DATE_FORMAT(datetime, '%Y-%m')
),
expense AS (
    SELECT
        DATE_FORMAT(datetime, '%Y-%m') AS year_month,
        SUM(amount) AS total_expense
    FROM expenses
    WHERE YEAR(datetime) = 2021  -- replace with desired year
    GROUP BY DATE_FORMAT(datetime, '%Y-%m')
),
combined AS (
    SELECT
        COALESCE(r.year_month, e.year_month) AS year_month,
        COALESCE(r.total_revenue, 0) AS total_revenue,
        COALESCE(e.total_expense, 0) AS total_expense
    FROM revenue r
    FULL JOIN expense e
        ON r.year_month = e.year_month
)
SELECT
    year_month,
    total_revenue,
    total_expense,
    (total_revenue - total_expense) AS profit,
    CASE 
        WHEN (total_revenue - total_expense) >= 0 THEN 'profitable'
        ELSE 'not-profitable'
    END AS status
FROM combined
ORDER BY year_month;

-- 4. For each city find the most profitable clinic for a given month
-- Profit = revenue - expense for that clinic in that month
WITH clinic_rev AS (
    SELECT
        c.cid,
        c.city,
        DATE_FORMAT(cs.datetime, '%Y-%m') AS year_month,
        SUM(cs.amount) AS total_revenue
    FROM clinic_sales cs
    JOIN clinics c
        ON c.cid = cs.cid
    WHERE DATE_FORMAT(cs.datetime, '%Y-%m') = '2021-09'  -- replace with desired year-month
    GROUP BY c.cid, c.city, DATE_FORMAT(cs.datetime, '%Y-%m')
),
clinic_exp AS (
    SELECT
        c.cid,
        c.city,
        DATE_FORMAT(e.datetime, '%Y-%m') AS year_month,
        SUM(e.amount) AS total_expense
    FROM expenses e
    JOIN clinics c
        ON c.cid = e.cid
    WHERE DATE_FORMAT(e.datetime, '%Y-%m') = '2021-09'  -- replace with desired year-month
    GROUP BY c.cid, c.city, DATE_FORMAT(e.datetime, '%Y-%m')
),
clinic_profit AS (
    SELECT
        COALESCE(r.cid, x.cid) AS cid,
        COALESCE(r.city, x.city) AS city,
        COALESCE(r.year_month, x.year_month) AS year_month,
        COALESCE(r.total_revenue, 0) AS total_revenue,
        COALESCE(x.total_expense, 0) AS total_expense,
        COALESCE(r.total_revenue, 0) - COALESCE(x.total_expense, 0) AS profit
    FROM clinic_rev r
    FULL JOIN clinic_exp x
        ON r.cid = x.cid AND r.year_month = x.year_month
),
ranked_city AS (
    SELECT
        city,
        cid,
        year_month,
        profit,
        RANK() OVER (PARTITION BY city, year_month ORDER BY profit DESC) AS profit_rank
    FROM clinic_profit
)
SELECT
    city,
    cid AS clinic_id,
    year_month,
    profit
FROM ranked_city
WHERE profit_rank = 1
ORDER BY city;

-- 5. For each state find the second least profitable clinic for a given month
WITH clinic_rev2 AS (
    SELECT
        c.cid,
        c.state,
        DATE_FORMAT(cs.datetime, '%Y-%m') AS year_month,
        SUM(cs.amount) AS total_revenue
    FROM clinic_sales cs
    JOIN clinics c
        ON c.cid = cs.cid
    WHERE DATE_FORMAT(cs.datetime, '%Y-%m') = '2021-09'  -- replace with desired year-month
    GROUP BY c.cid, c.state, DATE_FORMAT(cs.datetime, '%Y-%m')
),
clinic_exp2 AS (
    SELECT
        c.cid,
        c.state,
        DATE_FORMAT(e.datetime, '%Y-%m') AS year_month,
        SUM(e.amount) AS total_expense
    FROM expenses e
    JOIN clinics c
        ON c.cid = e.cid
    WHERE DATE_FORMAT(e.datetime, '%Y-%m') = '2021-09'  -- replace with desired year-month
    GROUP BY c.cid, c.state, DATE_FORMAT(e.datetime, '%Y-%m')
),
clinic_profit2 AS (
    SELECT
        COALESCE(r.cid, x.cid) AS cid,
        COALESCE(r.state, x.state) AS state,
        COALESCE(r.year_month, x.year_month) AS year_month,
        COALESCE(r.total_revenue, 0) AS total_revenue,
        COALESCE(x.total_expense, 0) AS total_expense,
        COALESCE(r.total_revenue, 0) - COALESCE(x.total_expense, 0) AS profit
    FROM clinic_rev2 r
    FULL JOIN clinic_exp2 x
        ON r.cid = x.cid AND r.year_month = x.year_month
),
ranked_state AS (
    SELECT
        state,
        cid,
        year_month,
        profit,
        DENSE_RANK() OVER (PARTITION BY state, year_month ORDER BY profit ASC) AS profit_rank
    FROM clinic_profit2
)
SELECT
    state,
    cid AS clinic_id,
    year_month,
    profit
FROM ranked_state
WHERE profit_rank = 2
ORDER BY state;
