SELECT d.dish_id, d.name, d.price
FROM dishes d
LEFT JOIN order_items oi ON oi.dish_id = d.dish_id
WHERE oi.order_item_id IS NULL;
