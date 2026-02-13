DROP DATABASE IF EXISTS webshop;
CREATE DATABASE webshop;
USE webshop;

CREATE TABLE brand (
  brand_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  CONSTRAINT uq_brand_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE product (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  brand_id INT NOT NULL,
  name VARCHAR(120) NOT NULL,
  color VARCHAR(40) NOT NULL,
  size INT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  stock_qty INT NOT NULL,
-- Säkerställer referensintegritet mellan product och brand
  CONSTRAINT fk_product_brand
    FOREIGN KEY (brand_id) REFERENCES brand(brand_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_product_size CHECK (size > 0),
  CONSTRAINT chk_product_price CHECK (price >= 0),
  CONSTRAINT chk_product_stock CHECK (stock_qty >= 0)
) ENGINE=InnoDB;

CREATE TABLE category (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  CONSTRAINT uq_category_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE product_category (
  product_id INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (product_id, category_id),
-- Tar bort kopplingar om produkt tas bort
  CONSTRAINT fk_pc_product
    FOREIGN KEY (product_id) REFERENCES product(product_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
-- Tar bort kopplingar om kategori tas bort
  CONSTRAINT fk_pc_category
    FOREIGN KEY (category_id) REFERENCES category(category_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE customer (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  email VARCHAR(140) NOT NULL,
  city VARCHAR(80) NOT NULL,
  password VARCHAR(255) NOT NULL,
  CONSTRAINT uq_customer_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE order_header (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date DATE NOT NULL,
  status ENUM('AKTIV','BETALD') NOT NULL DEFAULT 'BETALD',
  CONSTRAINT fk_order_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT -- Skyddar orderhistorik
) ENGINE=InnoDB;

CREATE TABLE order_item (
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id),
-- Tar bort orderrader när en order raderas
  CONSTRAINT fk_oi_order
    FOREIGN KEY (order_id) REFERENCES order_header(order_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
-- Förhindrar att produkter tas bort om de ingår i en order
  CONSTRAINT fk_oi_product
    FOREIGN KEY (product_id) REFERENCES product(product_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_oi_qty CHECK (quantity > 0),
  CONSTRAINT chk_oi_unit_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

-- Förbättrar prestanda vid filtrering av produkter
CREATE INDEX idx_product_filter ON product(brand_id, color, size);

-- Testdata

INSERT INTO brand (name) VALUES
  ('Ecco'),
  ('Nike'),
  ('Adidas'),
  ('Puma'),
  ('Gucci');

INSERT INTO category (name) VALUES
  ('Sandaler'),
  ('Löparskor'),
  ('Damskor'),
  ('Herrskor'),
  ('Barnskor'),
  ('Veganskor');

INSERT INTO product (brand_id, name, color, size, price, stock_qty)
SELECT b.brand_id, p.name, p.color, p.size, p.price, p.stock_qty
FROM brand b
JOIN (
  SELECT 'Ecco' AS brand_name, 'Sandal' AS name, 'svart' AS color, 38 AS size, 899.00 AS price, 10 AS stock_qty
  UNION ALL SELECT 'Ecco', 'Sandal', 'svart', 39, 899.00, 8
  UNION ALL SELECT 'Ecco', 'Sandal', 'brun',  38, 799.00, 6

  UNION ALL SELECT 'Nike', 'Runner', 'svart', 42, 1299.00, 7
  UNION ALL SELECT 'Nike', 'Runner', 'vit',   41, 1199.00, 5

  UNION ALL SELECT 'Puma', 'Walk', 'svart', 40, 999.00, 9
  UNION ALL SELECT 'Puma', 'Kids', 'blå',   34, 699.00, 12

  UNION ALL SELECT 'Gucci', 'Vegan', 'vit',  39, 1099.00, 4
) p ON p.brand_name = b.name;

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Ecco' AND pr.name='Sandal' AND pr.color='svart' AND pr.size=38
  AND ca.name IN ('Sandaler','Damskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Ecco' AND pr.name='Sandal' AND pr.color='svart' AND pr.size=39
  AND ca.name IN ('Sandaler','Herrskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Ecco' AND pr.name='Sandal' AND pr.color='brun' AND pr.size=38
  AND ca.name IN ('Sandaler','Damskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Nike' AND pr.name='Runner' AND pr.color='svart' AND pr.size=42
  AND ca.name IN ('Löparskor','Herrskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Nike' AND pr.name='Runner' AND pr.color='vit' AND pr.size=41
  AND ca.name IN ('Löparskor','Damskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Puma' AND pr.name='Walk' AND pr.color='svart' AND pr.size=40
  AND ca.name IN ('Herrskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Puma' AND pr.name='Kids' AND pr.color='blå' AND pr.size=34
  AND ca.name IN ('Barnskor');

INSERT INTO product_category (product_id, category_id)
SELECT pr.product_id, ca.category_id
FROM product pr
JOIN brand br ON br.brand_id = pr.brand_id
JOIN category ca
WHERE br.name='Gucci' AND pr.name='Vegan' AND pr.color='vit' AND pr.size=39
  AND ca.name IN ('Veganskor','Damskor');

-- Customers (>= 5)  (we use 6 for uniqueness)
INSERT INTO customer (first_name, last_name, email, city, password) VALUES
  ('Benicio', 'Bergman', 'benicio.bergman@gmail.com', 'Stockholm', 'password123'),
  ('Igor', 'Gomes', 'igor.gomes@hotmail.com', 'Göteborg', 'password123'),
  ('Maria', 'Svensson', 'maria.svensson@outlook.com', 'Linköping', 'password123'),
  ('Kiara', 'Santos', 'kiara.santos@gmail.com', 'Uppsala', 'password123'),
  ('Janine', 'Lopes', 'janine.lopes@hotmail.com', 'Västerås', 'password123'),
  ('Jolie', 'Anna', 'jolie.anna@outlook.com', 'Stockholm', 'password123');

INSERT INTO order_header (customer_id, order_date, status)
SELECT c.customer_id, x.order_date, x.status
FROM customer c
JOIN (
  SELECT 'kiara.santos@gmail.com' AS email, '2026-01-10' AS order_date, 'BETALD' AS status
  UNION ALL SELECT 'benicio.bergman@gmail.com', '2026-01-15', 'BETALD'
  UNION ALL SELECT 'maria.svensson@outlook.com', '2026-01-20', 'BETALD'
  UNION ALL SELECT 'igor.gomes@hotmail.com', '2026-02-02', 'BETALD'
  UNION ALL SELECT 'janine.lopes@hotmail.com', '2026-02-05', 'BETALD'
  UNION ALL SELECT 'kiara.santos@gmail.com', '2026-02-10', 'BETALD'
) x ON x.email = c.email;

-- Beställning 1
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='kiara.santos@gmail.com' AND oh.order_date='2026-01-10'
  AND br.name='Ecco' AND pr.name='Sandal' AND pr.color='svart' AND pr.size=38;

INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='kiara.santos@gmail.com' AND oh.order_date='2026-01-10'
  AND br.name='Nike' AND pr.name='Runner' AND pr.color='svart' AND pr.size=42;

-- Beställning 2
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='benicio.bergman@gmail.com' AND oh.order_date='2026-01-15'
  AND br.name='Ecco' AND pr.name='Sandal' AND pr.color='brun' AND pr.size=38;

INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='benicio.bergman@gmail.com' AND oh.order_date='2026-01-15'
  AND br.name='Puma' AND pr.name='Walk' AND pr.color='svart' AND pr.size=40;

-- Beställning 3
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='maria.svensson@outlook.com' AND oh.order_date='2026-01-20'
  AND br.name='Puma' AND pr.name='Kids' AND pr.color='blå' AND pr.size=34;

-- Beställning 4
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 2, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='igor.gomes@hotmail.com' AND oh.order_date='2026-02-02'
  AND br.name='Nike' AND pr.name='Runner' AND pr.color='svart' AND pr.size=42;

-- Beställning 5
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='janine.lopes@hotmail.com' AND oh.order_date='2026-02-05'
  AND br.name='Gucci' AND pr.name='Vegan' AND pr.color='vit' AND pr.size=39;

INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='janine.lopes@hotmail.com' AND oh.order_date='2026-02-05'
  AND br.name='Nike' AND pr.name='Runner' AND pr.color='vit' AND pr.size=41;

-- Beställning 6
INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 2, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='kiara.santos@gmail.com' AND oh.order_date='2026-02-10'
  AND br.name='Ecco' AND pr.name='Sandal' AND pr.color='svart' AND pr.size=38;

INSERT INTO order_item (order_id, product_id, quantity, unit_price)
SELECT oh.order_id, pr.product_id, 1, pr.price
FROM order_header oh
JOIN customer c ON c.customer_id = oh.customer_id
JOIN product pr
JOIN brand br ON br.brand_id = pr.brand_id
WHERE c.email='kiara.santos@gmail.com' AND oh.order_date='2026-02-10'
  AND br.name='Ecco' AND pr.name='Sandal' AND pr.color='svart' AND pr.size=39;


