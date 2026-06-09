CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    credit_limit DECIMAL(10, 2) NOT NULL
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(id),
    order_amount DECIMAL(10, 2) NOT NULL
);

CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
DECLARE
    v_credit_limit DECIMAL(10, 2);
    v_current_total_amount DECIMAL(10, 2);
BEGIN
    SELECT credit_limit INTO v_credit_limit
    FROM customers
    WHERE id = NEW.customer_id;

    SELECT SUM(order_amount) INTO v_current_total_amount
    FROM orders
    WHERE customer_id = NEW.customer_id;

    IF (v_current_total_amount + NEW.order_amount) > v_credit_limit THEN
        RAISE EXCEPTION 'Không thể thêm đơn hàng! Tổng giá trị đơn hàng (%) vượt quá hạn mức tín dụng của khách hàng (%).', 
            (v_current_total_amount + NEW.order_amount), v_credit_limit;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_credit
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (name, credit_limit) VALUES 
('Nguyễn Văn A', 5000000.00), 
('Trần Thị B', 15000000.00);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 3000000.00);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 2000000.00);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 500000.00);

