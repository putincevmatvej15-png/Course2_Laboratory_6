SELECT ROUND(AVG(order_sum), 2) AS avg_check
FROM (
    SELECT o.order_id, SUM(oi.quantity * d.price) AS order_sum
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN dishes d ON d.dish_id = oi.dish_id
    WHERE o.status = 'выдан'
    GROUP BY o.order_id
) sub;
