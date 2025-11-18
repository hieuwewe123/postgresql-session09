CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    credit_limit NUMERIC(12,2)
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    order_amount NUMERIC(12,2)
);

CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
DECLARE
    total_orders NUMERIC(12,2);
BEGIN
    SELECT COALESCE(SUM(order_amount), 0)
    INTO total_orders
    FROM orders
    WHERE customer_id = NEW.customer_id;

    IF total_orders + NEW.order_amount > 
       (SELECT credit_limit FROM customers WHERE id = NEW.customer_id)
    THEN
        RAISE EXCEPTION 'Credit limit exceeded for customer %', NEW.customer_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_credit
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (name, credit_limit) VALUES
('Alice', 5000),
('Bob', 10000),
('Charlie', 3000);

INSERT INTO orders (customer_id, order_amount) VALUES
(1, 2000),
(1, 1500),
(2, 6000);

INSERT INTO orders (customer_id, order_amount) VALUES
(1, 3000);

SELECT * FROM customers;
SELECT * FROM orders;
