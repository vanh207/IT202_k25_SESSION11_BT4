-- PHẦN A: PHÂN TÍCH VÀ ĐỀ XUẤT GIẢI PHÁP

-- CÁC LOẠI THAM SỐ
-- IN 
-- ID VÀ PHONE
-- OUT
 -- TỔNG NỢ
 -- THÔNG BÁO TRẠNG THÁI
 
 -- CÁCH GIẢI QUYẾT
 
 -- CÁCH 01: DÙNG IF ELSE
 -- NẾU CÓ ID THÌ TÌM THEO ID
 -- NẾU KHÔNG ID THÌ SẼ TÌM THEO PHONE
 -- NẾU CÓ CẢ 2 THÌ TA SẼ TÌM THEO ID VÌ ID SẼ QUAN TRỌNG HƠN
 -- NẾU KHÔNG CÓ CẢ 2 THÌ KHÔNG CHO TÌM
 
 -- CÁCH 2: DÙNG WHERE ĐỂ CÓ THỂ LỌC ĐƯỢC NULL RA
 -- NẾU THAM SỐ LÀ NULL THÌ SẼ BỎ QUA ĐIỀU KIỆN ĐÓ
 -- KHÔNG CẦN CÓ IF NHIỀU
 
 -- SO SÁNH: NẾU DÙNG THÌ TA SẼ SỬ DỤNG IF ELSE VÌ SẼ DỄ DÙNG VÀ SẼ DỂ BẢO TRÌ
 -- CŨNG NHƯ CÓ SỰ CẬP NHẬT LẠI ĐƯỢC KHÔNG GIỐNG NHƯ WHERE VÌ NÓ KHÓ HIỂU CŨNG NHƯ
 -- KHÓ CÓ THỂ SỬ DỤNG NHIỀU TRONG DỰ ẮN THỰC TẾ
 
 -- PHẦN B: TRIỂN KHAI
 -- LUỒNG SỬ LÝ
 -- RESET OUTPUT
 -- NẾU CẢ ID VÀ PHONE ĐỀU NULL -> BÁO LỖI CHO NGƯỜI DÙNG
 -- NẾU CÓ ID THÌ TÌM THEO ID
 -- NẾU KHÔNG CÓ ID THÌ SẼ TÌM THEO PHONE
 -- NẾU KHÔNG TÌM THẤY THÌ NỢ SẼ = 0 + THÔNG BÁO
 -- NẾU CÓ THÌ SẼ TRẢ VỀ TỔNG NỢ
 -- OK THÌ SẼ BÁO THÀNH CÔNG
 
 -- CODE
 
 DELIMITER //
 
 CREATE PROCEDURE Get_PatientDebt(IN `p_PatientID` INT,
								  IN `p_Phone` VARCHAR(15),
                                  OUT `p_TotalDebt` DECIMAL(12,2),
                                  OUT `p_Message` VARCHAR(255))
BEGIN 
	DECLARE `v_Count` INT DEFAULT 0;
    SET `p_TotalDebt` = 0;
    SET `p_Message` = NULL;
    
    IF `p_PatientID` IS NULL AND `p_Phone` IS NULL THEN
		SET `p_Message` = 'Lỗi: Vui lòng nhập ID Hoặc Phone vào';
	ELSE
		IF `p_PatientID` IS NOT NULL THEN 
			SELECT COUNT(*), IFNULL(SUM(`total_due`), 0)
            INTO `v_Count`, `p_TotalDebt`
            FROM `patient_invoices`
            WHERE `patient_id` = `p_PatientID`;
		ELSE 
			SELECT COUNT(*), IFNULL(SUM(`total_due`), 0)
            INTO `v_Count`, `p_TotalDebt`
            FROM `patient_invoices` PI 
            JOIN `patients` P ON P.`patient_id` = PI.`patient_id`
            WHERE P.`phone` = `p_Phone`;
		END IF;
        
        
        IF `v_Count` = 0 THEN
			SET `p_TotalDebt` = 0;
            SET `p_Message` = 'Không tìm thấy bệnh nhân';
		ELSE
			SET `p_Message` = 'Tra cứu thành công';
		END IF;
	END IF;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS Get_PatientDebt;
-- CHỈ ID

CALL Get_PatientDebt(1, NULL, @debt, @msg);
SELECT @debt, @msg;
 
 -- CHỈ SỐ ĐIỆN THOẠI
 CALL Get_PatientDebt(NULL, '0912222333', @debt, @msg);
SELECT @debt, @msg;

 -- 2 LẦN NULL
 CALL Get_PatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt, @msg;

 -- KHÔNG TỒN TẠI CẢ 2
 CALL Get_PatientDebt(9999, 99999999999, @debt, @msg);
SELECT @debt, @msg;