CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT,
    order_status VARCHAR(20)
);

CREATE OR REPLACE FUNCTION manage_stock()
RETURNS TRIGGER AS $$
DECLARE
    current_stock INT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        SELECT stock INTO current_stock FROM products WHERE id = NEW.product_id;
        IF current_stock < NEW.quantity THEN
            RAISE EXCEPTION 'Not enough stock for product %', NEW.product_id;
        END IF;

        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        SELECT stock INTO current_stock FROM products WHERE id = NEW.product_id;
        IF current_stock + OLD.quantity < NEW.quantity THEN
            RAISE EXCEPTION 'Not enough stock for product %', NEW.product_id;
        END IF;

        UPDATE products
        SET stock = stock + OLD.quantity - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_manage_stock
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION manage_stock();

INSERT INTO products(name, stock) VALUES
('iPhone 16', 100),
('MacBook Pro', 50),
('AirPods Pro', 200);

INSERT INTO orders(product_id, quantity, order_status) VALUES
(1, 5, 'Pending'),
(2, 3, 'Pending');

UPDATE orders SET quantity = 10 WHERE id = 1;

DELETE FROM orders WHERE id = 2;

SELECT * FROM products;
SELECT * FROM orders;
