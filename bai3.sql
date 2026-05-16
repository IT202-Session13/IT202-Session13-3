CREATE TABLE price_changes_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    price_difference DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DROP TRIGGER IF EXISTS trg_monitor_medicine_price;

DELIMITER //

CREATE TRIGGER trg_monitor_medicine_price
BEFORE UPDATE ON medicines
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_diff DECIMAL(18,2);

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    IF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN
            SET v_status = 'TĂNG GIÁ';
            SET v_diff = NEW.price - OLD.price;
        ELSE
            SET v_status = 'GIẢM GIÁ';
            SET v_diff = OLD.price - NEW.price;
        END IF;

        INSERT INTO price_changes_log (medicine_id, old_price, new_price, status, price_difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, v_status, v_diff);
    END IF;
END //

DELIMITER ;