CREATE DATABASE btthsession11;
USE btthsession11;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(10,2)
);

INSERT INTO Medicines VALUES
(1, 'Paracetamol', 10000, 50),
(2, 'Amoxicillin', 20000, 10);

INSERT INTO Patient_Invoices VALUES
(1, 0),
(2, 100000);

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(10,2);

    START TRANSACTION;

    SELECT price, stock INTO v_price, v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF v_stock IS NULL OR v_stock < p_quantity THEN
        SET p_message = 'Thất bại: Kho không đủ thuốc';
        ROLLBACK;

    ELSE
        SET v_total = p_quantity * v_price;

        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_total = v_total * 0.5;
        END IF;

        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;

        SET p_message = 'Thành công: Đã xử lý đơn thuốc';
        COMMIT;
    END IF;

END //

DELIMITER ;

CALL ProcessPrescription(1, 1, 5, NULL, @mai);
SELECT @mai;

CALL ProcessPrescription(1, 1, 5, 'NV-RIKKEI', @mai);
SELECT @mai;

CALL ProcessPrescription(1, 2, 50, NULL, @mai);
SELECT @mai;

-- dùng IN cho dữ liệu đầu vào và OUT để trả thông báo trạng thái cho hệ thống
-- dùng biến cục bộ để lưu giá thuốc, tồn kho và tổng tiền trước khi cập nhật
-- kiểm tra tồn kho trước, nếu không đủ thì rollback để không làm thay đổi dữ liệu
-- mã giảm giá sai hoặc null thì tự động tính giá gốc, không gây lỗi