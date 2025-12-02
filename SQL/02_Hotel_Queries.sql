-- 02_Hotel_Queries.sql
-- Solutions for Hotel Management System questions

-- 1. For every user in the system, get the user_id and last booked room_no
SELECT 
    u.user_id,
    u.name,
    (
        SELECT b.room_no
        FROM bookings b
        WHERE b.user_id = u.user_id
        ORDER BY b.booking_date DESC
        LIMIT 1
    ) AS last_booked_room_no,
    (
        SELECT b.booking_date
        FROM bookings b
        WHERE b.user_id = u.user_id
        ORDER BY b.booking_date DESC
        LIMIT 1
    ) AS last_booking_date
FROM users u;

-- 2. Get booking_id and total billing amount of every booking created in November, 2021
SELECT
    b.booking_id,
    DATE(b.booking_date) AS booking_date,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc
    ON bc.booking_id = b.booking_id
JOIN items i
    ON i.item_id = bc.item_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date < '2021-12-01'
GROUP BY b.booking_id, DATE(b.booking_date);

-- 3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount > 1000
SELECT
    bc.bill_id,
    DATE(bc.bill_date) AS bill_date,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
    ON i.item_id = bc.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id, DATE(bc.bill_date)
HAVING bill_amount > 1000;

-- 4. Determine the most ordered and least ordered item of each month of year 2021
WITH monthly_item_qty AS (
    SELECT
        DATE_FORMAT(bc.bill_date, '%Y-%m') AS year_month,
        bc.item_id,
        i.item_name,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i
        ON i.item_id = bc.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY DATE_FORMAT(bc.bill_date, '%Y-%m'), bc.item_id, i.item_name
),
ranked AS (
    SELECT
        year_month,
        item_id,
        item_name,
        total_qty,
        RANK() OVER (PARTITION BY year_month ORDER BY total_qty DESC) AS rnk_desc,
        RANK() OVER (PARTITION BY year_month ORDER BY total_qty ASC) AS rnk_asc
    FROM monthly_item_qty
)
SELECT
    year_month,
    'MOST_ORDERED' AS order_type,
    item_id,
    item_name,
    total_qty
FROM ranked
WHERE rnk_desc = 1

UNION ALL

SELECT
    year_month,
    'LEAST_ORDERED' AS order_type,
    item_id,
    item_name,
    total_qty
FROM ranked
WHERE rnk_asc = 1
ORDER BY year_month, order_type;

-- 5. Find the customers with the second highest bill value of each month of year 2021
WITH bill_amounts AS (
    SELECT
        bc.bill_id,
        DATE_FORMAT(bc.bill_date, '%Y-%m') AS year_month,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i
        ON i.item_id = bc.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY bc.bill_id, DATE_FORMAT(bc.bill_date, '%Y-%m')
),
bill_with_user AS (
    SELECT
        ba.year_month,
        ba.bill_id,
        ba.bill_amount,
        b.user_id
    FROM bill_amounts ba
    JOIN bookings b
        ON b.booking_id = (
            SELECT bc2.booking_id
            FROM booking_commercials bc2
            WHERE bc2.bill_id = ba.bill_id
            LIMIT 1
        )
),
ranked_bills AS (
    SELECT
        year_month,
        bill_id,
        user_id,
        bill_amount,
        DENSE_RANK() OVER (PARTITION BY year_month ORDER BY bill_amount DESC) AS bill_rank
    FROM bill_with_user
)
SELECT
    rb.year_month,
    rb.bill_id,
    rb.bill_amount,
    u.user_id,
    u.name
FROM ranked_bills rb
JOIN users u
    ON u.user_id = rb.user_id
WHERE rb.bill_rank = 2
ORDER BY rb.year_month, rb.bill_amount DESC;
