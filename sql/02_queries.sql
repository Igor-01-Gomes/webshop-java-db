USE webshop;

-- 1. Kunder som köpt Ecco svarta sandaler i storlek 38
SELECT DISTINCT
  c.first_name,
  c.last_name
FROM customer c
JOIN order_header oh ON oh.customer_id = c.customer_id
JOIN order_item oi ON oi.order_id = oh.order_id
JOIN product p ON p.product_id = oi.product_id
JOIN brand b ON b.brand_id = p.brand_id
JOIN product_category pc ON pc.product_id = p.product_id
JOIN category cat ON cat.category_id = pc.category_id
WHERE b.name = 'Ecco'
  AND p.name = 'Sandal'
  AND p.color = 'svart'
  AND p.size = 38
  AND cat.name = 'Sandaler'
ORDER BY c.last_name, c.first_name;

-- 2. Antal produkter per kategori
SELECT
  cat.name AS category_name,
  COUNT(DISTINCT pc.product_id) AS product_count
FROM category cat
LEFT JOIN product_category pc ON pc.category_id = cat.category_id
GROUP BY cat.category_id, cat.name
ORDER BY product_count DESC, category_name;
