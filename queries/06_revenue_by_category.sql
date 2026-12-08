SELECT c.name AS category,
       COALESCE(SUM(oi.quantity), 0) AS total_qty,
       COALESCE(SUM(oi.quantity * d.price), 0) AS revenue
FROM categories c
LEFT JOIN dishes d ON d.category_id = c.category_id
LEFT JOIN order_items oi ON oi.dish_id = d.dish_id
LEFT JOIN orders o ON o.order_id = oi.order_id AND o.status <> 'отменён'
GROUP BY c.category_id, c.name
ORDER BY revenue DESC;
