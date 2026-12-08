SELECT cu.full_name,
       COUNT(DISTINCT o.order_id) AS orders_count,
       SUM(oi.quantity * d.price) AS total_spent
FROM customers cu
JOIN orders o ON o.customer_id = cu.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN dishes d ON d.dish_id = oi.dish_id
WHERE o.status <> 'отменён'
GROUP BY cu.customer_id, cu.full_name
HAVING SUM(oi.quantity * d.price) > 700;
