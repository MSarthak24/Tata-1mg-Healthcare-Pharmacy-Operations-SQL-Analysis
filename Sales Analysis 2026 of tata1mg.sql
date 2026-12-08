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

























