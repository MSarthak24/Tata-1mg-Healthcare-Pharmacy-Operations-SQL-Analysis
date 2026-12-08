## Tata 1mg — Healthcare & Pharmacy Operations SQL Analysis

use tata1mg_db;
SELECT 
    COUNT(order_id)
FROM
    orders
WHERE
    YEAR(order_datetime) = 2026
        AND MONTH(order_datetime) = 10;

SELECT 
    COUNT(order_id)
FROM
    orders
WHERE
    order_status = 'delivered'
        AND YEAR(order_datetime) = 2026
        AND MONTH(order_datetime) = 10;

SELECT 
    SUM(order_value) revenue
FROM
    orders
WHERE
    order_status = 'delivered'
        AND YEAR(order_datetime) = 2026
        AND MONTH(order_datetime) = 10;

SELECT 
    ROUND(SUM(order_value) / COUNT(order_id), 2) AOV
FROM
    orders
WHERE
    YEAR(order_datetime) = 2026
        AND MONTH(order_datetime) = 10;


SELECT 
    *
FROM
    customers;
SELECT 
    *
FROM
    cities;
SELECT 
    *
FROM
    orders;

SELECT 
    cities.city_name,
    COUNT(orders.order_id) total_orders,
    CONCAT(ROUND((COUNT(orders.order_id) / (SELECT 
                            COUNT(order_id)
                        FROM
                            orders)) * 100,
                    2),
            '%')
FROM
    cities
        JOIN
    customers ON cities.city_id = customers.city_id
        JOIN
    orders ON customers.customer_id = orders.customer_id
GROUP BY cities.city_name
ORDER BY total_orders DESC
LIMIT 10;

#3 for each express city , find the % of express orders deleivered after 60 minutes .

with cte1 as (select cities.city_name, timestampdiff(minute, orders.order_datetime, orders.delivered_datetime) minutes_taken
from cities join customers 
using (city_id)
join orders 
using ( customer_id ) 
where orders.delivery_type = "Express")

select city_name, 
count(minutes_taken) express_orders, 
round((sum(minutes_taken > 60)/count(minutes_taken)) * 100, 2) percent_of_late_express_orders 
from cte1 
group by city_name
order by percent_of_late_express_orders desc ;

SELECT 
    c.region,
    ROUND(SUM(CASE
                WHEN
                    o.order_datetime >= '2025-09-01'
                        AND o.order_datetime < '2025-11-01'
                THEN
                    oi.quantity * oi.unit_price
                ELSE 0
            END),
            2) AS sales_2025,
    ROUND(SUM(CASE
                WHEN
                    o.order_datetime >= '2026-09-01'
                        AND o.order_datetime < '2026-11-01'
                THEN
                    oi.quantity * oi.unit_price
                ELSE 0
            END),
            2) AS sales_2026,
    ROUND((SUM(CASE
                WHEN
                    o.order_datetime >= '2026-09-01'
                        AND o.order_datetime < '2026-11-01'
                THEN
                    oi.quantity * oi.unit_price
                ELSE 0
            END) - SUM(CASE
                WHEN
                    o.order_datetime >= '2025-09-01'
                        AND o.order_datetime < '2025-11-01'
                THEN
                    oi.quantity * oi.unit_price
                ELSE 0
            END)) * 100.0 / NULLIF(SUM(CASE
                        WHEN
                            o.order_datetime >= '2025-09-01'
                                AND o.order_datetime < '2025-11-01'
                        THEN
                            oi.quantity * oi.unit_price
                        ELSE 0
                    END),
                    0),
            2) AS yoy_growth_percentage
FROM
    orders o
        JOIN
    customers cu ON o.customer_id = cu.customer_id
        JOIN
    cities c ON cu.city_id = c.city_id
        JOIN
    order_items oi ON o.order_id = oi.order_id
        JOIN
    products p ON oi.product_id = p.product_id
WHERE
    p.category = 'Fever & Cold'
        AND oi.item_status = 'Fulfilled'
        AND o.order_status = 'Delivered'
        AND o.order_datetime >= '2025-09-01'
        AND o.order_datetime < '2026-11-01'
GROUP BY c.region
ORDER BY c.region;


## Count fever-panel test bookings per city per week since Aug 2026. Flag weeks that jumped more than 50% over the previous week.

WITH weekly AS (
    SELECT c.city_name,
           WEEK(lb.booking_datetime, 3) AS iso_week,      -- mode 3 = ISO-8601 week
           COUNT(*)                     AS bookings
    FROM lab_bookings lb
    JOIN lab_tests     lt ON lt.test_id         = lb.test_id
    JOIN phlebotomists p  ON p.phlebotomist_id  = lb.phlebotomist_id
    JOIN cities        c  ON c.city_id          = p.city_id   -- booking city = phlebotomist city
    WHERE lt.test_category = 'Fever Panel'
      AND lb.booking_datetime >= '2026-08-01'
    GROUP BY c.city_name, WEEK(lb.booking_datetime, 3)
),
with_prev AS (
    SELECT city_name, iso_week, bookings,
           LAG(bookings) OVER (PARTITION BY city_name ORDER BY iso_week) AS prev_bookings
    FROM weekly
)
SELECT city_name                                   AS City,
       iso_week                                    AS `ISO week`,
       CONCAT(prev_bookings, ' → ', bookings)      AS Bookings,
       CONCAT('+', ROUND((bookings - prev_bookings) / prev_bookings * 100, 1), '%') AS WoW
FROM with_prev
WHERE bookings >= 15                    -- ignore tiny weeks
  AND bookings > 1.5 * prev_bookings    -- jumped more than 50% WoW
ORDER BY city_name, iso_week;

## For Sep–Oct 2026, list Fever & Cold products marked Out of Stock, with orders affected and units lost, by city.
SELECT ci.city_name                  AS City,
       p.product_name                AS Product,
       COUNT(DISTINCT o.order_id)    AS Orders,        -- orders affected
       SUM(oi.quantity)              AS Units_lost
FROM order_items oi
JOIN orders    o  ON o.order_id    = oi.order_id
JOIN products  p  ON p.product_id  = oi.product_id
JOIN customers c  ON c.customer_id = o.customer_id
JOIN cities    ci ON ci.city_id    = c.city_id       -- order city = customer city
WHERE p.category        = 'Fever & Cold'
  AND oi.item_status    = 'Out of Stock'
  AND o.order_datetime >= '2026-09-01'
  AND o.order_datetime <  '2026-11-01'               -- Sep-Oct 2026
GROUP BY ci.city_name, p.product_name
HAVING COUNT(DISTINCT o.order_id) >= 5
ORDER BY Orders DESC, Units_lost DESC
LIMIT 5;   


## Rank phlebotomists within each city by completed collections. Return ranks 1 to 3, including ties.

WITH collected AS (
    SELECT ci.city_name,
           p.phlebotomist_id,
           p.phlebotomist_name,
           COUNT(*) AS collected
    FROM lab_bookings lb
    JOIN phlebotomists p  ON p.phlebotomist_id = lb.phlebotomist_id
    JOIN cities        ci ON ci.city_id        = p.city_id
    WHERE lb.collection_status = 'Collected'
    GROUP BY ci.city_name, p.phlebotomist_id, p.phlebotomist_name
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY city_name ORDER BY collected DESC) AS rnk
    FROM collected
)
SELECT rnk               AS `Rank`,
       phlebotomist_name AS Phlebotomist,
       collected         AS Collected
FROM ranked
WHERE rnk <= 3
  AND city_name = 'Delhi'      -- remove this line for all cities (add city_name to SELECT)
ORDER BY rnk, phlebotomist_name;


## By category, find items switched to a cheaper generic, the % switched, and total customer savings.

SELECT 
    p.category AS Category,
    CONCAT(ROUND(100 * SUM(oi.substituted_from_product_id IS NOT NULL) / COUNT(*),
                    2),
            '%') AS Switched,
    CONCAT('₹',
            FORMAT(SUM((orig.selling_price - oi.unit_price) * oi.quantity),
                0)) AS Savings
FROM
    order_items oi
        JOIN
    products p ON p.product_id = oi.product_id
        LEFT JOIN
    products orig ON orig.product_id = oi.substituted_from_product_id
WHERE
    oi.item_status = 'Fulfilled'
GROUP BY p.category
ORDER BY SUM((orig.selling_price - oi.unit_price) * oi.quantity) DESC
LIMIT 5;  

# Pune's express problem: which hour of the day has the highest average delivery time?
SELECT HOUR(o.order_datetime)                                                     AS order_hour,
       COUNT(*)                                                                   AS orders,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, o.order_datetime, o.delivered_datetime)), 1) AS avg_delivery_min
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN cities    ci ON ci.city_id   = c.city_id          -- order city = customer city
WHERE ci.city_name     = 'Pune'
  AND o.delivery_type  = 'Express'
  AND o.delivered_datetime IS NOT NULL
GROUP BY HOUR(o.order_datetime)
ORDER BY avg_delivery_min DESC;  


# Which acquisition channel brings customers with the highest average order value?

SELECT c.acquisition_channel,
       COUNT(*)                     AS orders,
       ROUND(AVG(o.order_value), 2) AS avg_order_value
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'Delivered'          -- revenue orders only
GROUP BY c.acquisition_channel
ORDER BY avg_order_value DESC;   

# Which lab tests have the highest share of Missed or Rescheduled collections?

SELECT 
    lt.test_name,
    COUNT(*) AS bookings,
    SUM(lb.collection_status IN ('Missed' , 'Rescheduled')) AS missed_or_rescheduled,
    ROUND(100 * SUM(lb.collection_status IN ('Missed' , 'Rescheduled')) / COUNT(*),
            2) AS pct_missed_or_rescheduled
FROM
    lab_bookings lb
        JOIN
    lab_tests lt ON lt.test_id = lb.test_id
GROUP BY lt.test_id , lt.test_name
ORDER BY pct_missed_or_rescheduled DESC;

#Which customers bought Diabetes medicines 3+ times but ordered nothing in October 2026?

WITH diabetes_buyers AS (
    SELECT
        c.customer_id,
        c.customer_name,
        COUNT(DISTINCT o.order_id) AS diabetes_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE p.category = 'Diabetes'
      AND oi.item_status = 'Fulfilled'
      AND o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
    HAVING COUNT(DISTINCT o.order_id) >= 3
)

SELECT *
FROM diabetes_buyers db
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = db.customer_id
      AND o.order_datetime >= '2026-10-01'
      AND o.order_datetime < '2026-11-01'
)
ORDER BY diabetes_orders DESC;

## Are COD orders cancelled more often than UPI or card orders?

SELECT
    payment_mode,
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_status = 'Cancelled' THEN 1
            ELSE 0
        END
    ) AS cancelled_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Cancelled' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS cancellation_rate

FROM orders
GROUP BY payment_mode
ORDER BY cancellation_rate DESC;






