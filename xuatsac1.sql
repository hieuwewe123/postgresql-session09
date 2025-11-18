CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(200)
);

CREATE TABLE customers_log (
    id SERIAL PRIMARY KEY,
    customer_id INT,
    operation VARCHAR(10),
    old_data JSONB,
    new_data JSONB,
    changed_by VARCHAR(100),
    change_time TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_customer_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO customers_log(customer_id, operation, old_data, new_data, changed_by, change_time)
        VALUES (NEW.id, 'INSERT', NULL, row_to_json(NEW), current_user, NOW());
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO customers_log(customer_id, operation, old_data, new_data, changed_by, change_time)
        VALUES (NEW.id, 'UPDATE', row_to_json(OLD), row_to_json(NEW), current_user, NOW());
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO customers_log(customer_id, operation, old_data, new_data, changed_by, change_time)
        VALUES (OLD.id, 'DELETE', row_to_json(OLD), NULL, current_user, NOW());
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_customer_changes
AFTER INSERT OR UPDATE OR DELETE ON customers
FOR EACH ROW
EXECUTE FUNCTION log_customer_changes();

INSERT INTO customers(name, email, phone, address) VALUES
('Alice', 'alice@example.com', '0123456789', 'Hanoi'),
('Bob', 'bob@example.com', '0987654321', 'Saigon');

UPDATE customers
SET phone = '0999999999'
WHERE name = 'Alice';

DELETE FROM customers
WHERE name = 'Bob';

SELECT * FROM customers;
SELECT * FROM customers_log;
