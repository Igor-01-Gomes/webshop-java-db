USE webshop;

DROP PROCEDURE IF EXISTS AddToCart;

DELIMITER $$

CREATE PROCEDURE AddToCart(
  IN  p_customer_id INT,
  IN  p_order_id    INT,
  IN  p_product_id  INT,
  OUT o_order_id    INT
)
BEGIN
  DECLARE v_order_id INT;
  DECLARE v_price DECIMAL(10,2);
  DECLARE v_stock INT;
  DECLARE v_found INT DEFAULT 0;

  -- Kontrollera produkt och lager
  SELECT COUNT(*), MAX(price), MAX(stock_qty)
    INTO v_found, v_price, v_stock
  FROM product
  WHERE product_id = p_product_id;

  IF v_found = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found';
  END IF;

  IF v_stock <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Out of stock';
  END IF;

  -- Välj AKTIV beställning eller skapa ny
  IF p_order_id IS NULL THEN

    SELECT order_id
      INTO v_order_id
    FROM order_header
    WHERE customer_id = p_customer_id
      AND status = 'AKTIV'
    ORDER BY order_date DESC
    LIMIT 1;

    IF v_order_id IS NULL THEN
      INSERT INTO order_header(customer_id, order_date, status)
      VALUES (p_customer_id, CURDATE(), 'AKTIV');
      SET v_order_id = LAST_INSERT_ID();
    END IF;

  ELSE

    -- Använd endast angiven beställning om den är kundens och AKTIV
    SELECT order_id
      INTO v_order_id
    FROM order_header
    WHERE order_id = p_order_id
      AND customer_id = p_customer_id
      AND status = 'AKTIV';

    IF v_order_id IS NULL THEN
      SELECT order_id
        INTO v_order_id
      FROM order_header
      WHERE customer_id = p_customer_id
        AND status = 'AKTIV'
      ORDER BY order_date DESC
      LIMIT 1;

      IF v_order_id IS NULL THEN
        INSERT INTO order_header(customer_id, order_date, status)
        VALUES (p_customer_id, CURDATE(), 'AKTIV');
        SET v_order_id = LAST_INSERT_ID();
      END IF;
    END IF;

  END IF;

  -- Lägg till produkt eller öka antal
  IF EXISTS (
    SELECT 1
    FROM order_item
    WHERE order_id = v_order_id
      AND product_id = p_product_id
  ) THEN
    UPDATE order_item
    SET quantity = quantity + 1
    WHERE order_id = v_order_id
      AND product_id = p_product_id;
  ELSE
    INSERT INTO order_item(order_id, product_id, quantity, unit_price)
    VALUES (v_order_id, p_product_id, 1, v_price);
  END IF;

  -- Minska lagersaldo
  UPDATE product
  SET stock_qty = stock_qty - 1
  WHERE product_id = p_product_id;

  SET o_order_id = v_order_id;
END $$

DELIMITER ;
