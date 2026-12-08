DELETE FROM orders
WHERE status = 'отменён'
  AND order_id NOT IN (SELECT DISTINCT order_id FROM order_items);
