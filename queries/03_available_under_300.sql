SELECT d.name, c.name AS category, d.price
FROM dishes d
JOIN categories c ON c.category_id = d.category_id
WHERE d.is_available = TRUE AND d.price <= 300
ORDER BY d.price DESC;
