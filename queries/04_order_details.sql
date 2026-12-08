SELECT o.order_id, cu.full_name, d.name AS dish, oi.quantity,
       (oi.quantity * d.price) AS line_total, o.status
FROM orders o
JOIN customers cu ON cu.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN dishes d ON d.dish_id = oi.dish_id
ORDER BY o.order_id, d.name;
