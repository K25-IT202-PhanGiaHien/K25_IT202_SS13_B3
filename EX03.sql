DELIMITER //

CREATE TRIGGER LogMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    -- Chặn giá mới không hợp lệ
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- Nếu giá không đổi thì bỏ qua
    IF NEW.price = OLD.price THEN
        LEAVE LogMedicinePriceChanges;
    END IF;

    -- Nếu tăng giá
    IF NEW.price > OLD.price THEN
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
    END IF;

    -- Nếu giảm giá
    IF NEW.price < OLD.price THEN
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, difference)
        VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
    END IF;
END //

DELIMITER ;

/* TĂNG GIÁ HỢP LỆ */
UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;
-- Sinh log 'TĂNG GIÁ' với chênh lệch = 5000.

/* GIẢM GIÁ HỢP LỆ */
UPDATE Medicines
SET price = 10000
WHERE medicine_id = 1;
-- Sinh log 'GIẢM GIÁ' với chênh lệch = 5000.

/* CẬP NHẬT TỒN KHO*/
UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;
-- Không sinh log.

/* GIÁ MỚI ÂM */
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;
-- Bị chặn, báo lỗi: "Lỗi: Giá thuốc mới không hợp lệ".