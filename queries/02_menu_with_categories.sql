SELECT d.dish_id, c.name AS category, d.name, d.price
FROM dishes d
INNER JOIN categories c ON c.category_id = d.category_id
ORDER BY d.dish_id;
