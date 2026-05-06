SET SQL_SAFE_UPDATES = false;
DROP DATABASE test;
CREATE DATABASE test;

USE test;

CREATE TABLE patient(
	id int primary key,
    name varchar(255),
    discharged_status varchar(100) check(discharged_status IN("PENDING","COMPLETED","DENY")) DEFAULT "DENY"
);

CREATE TABLE dept(
	id int primary key,
    name varchar(255)
);

CREATE TABLE beds(
	id int primary key,
    dept_id int,
    patient_id int,
    FOREIGN KEY(dept_id) REFERENCES dept(id),
    FOREIGN KEY(patient_id) REFERENCES patient(id)
);

-- Patient
INSERT INTO patient (id, name, discharged_status) VALUES
(1, 'Nguyen Van A',"DENY"),
(2, 'Tran Thi B',"DENY"),
(3, 'Le Van C',"COMPLETED"),
(4, 'Pham Thi D',"DENY");

-- Dept
INSERT INTO dept (id, name) VALUES
(1, 'Noi Tong Hop'),
(2, 'Ngoai Chan Thuong'),
(3, 'Cap Cuu');

-- Beds
INSERT INTO beds (id, dept_id, patient_id) VALUES
(1, 1, 1),
(2, 1, 2),
(3, 2, 3),
(4, 3, NULL);  -- giường trống

CREATE INDEX dept_bed ON beds(dept_id,id);

DELIMITER //
CREATE PROCEDURE find_emty_bed(OUT dept_id_out int, OUT bed_id_out int)
BEGIN
	SELECT bed.id,dep.id
    INTO bed_id_out,dept_id_out
    FROM beds bed
    JOIN dept dep ON dep.id = bed.dept_id
    WHERE patient_id IS NULL
    LIMIT 1;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE claim_bed(IN patient_id_in_claim_bed int,IN dept_id_in int, IN bed_id_in int, OUT result_msg varchar(255))
BEGIN
	UPDATE beds
    SET patient_id = patient_id_in_claim_bed
    WHERE dept_id = dept_id_in AND id = bed_id_in;
    
    IF row_count() > 0 THEN
		SET result_msg = "Đã claim thành công";
	ELSE
		SET result_msg = "Claim thất bị, có thể có người claim trước";
	END IF;
    
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE auto_claim_bed(IN patient_id_in int,OUT result_msg_auto_claim_bed varchar(255))
BEGIN
	CALL find_emty_bed(@bed_dept,@bed_empty);
    IF @bed_empty IS NULL THEN
		SET result_msg_auto_claim_bed = "Không còn giường trống";
	ELSE
		CALL claim_bed(patient_id_in,@bed_dept,@bed_empty,@claim_result_msg);
        SET result_msg_auto_claim_bed = @claim_result_msg;
	END IF;
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE discharge_hospital_process()
BEGIN
	UPDATE beds bed
    JOIN patient pat ON bed.patient_id = pat.id
    SET bed.patient_id = NULL
    WHERE pat.discharged_status = "COMPLETED";
END //
DELIMITER ;

CALL discharge_hospital_process();
CALL auto_claim_bed(4,@result_auto_claim);
SELECT @result_auto_claim AS "Trạng thái";

-- Vì đề bài đã gắn "sáng tạo". Vậy nên em có hướng khác, tại sao y tá phải ấn vào từng khoa để hệ thống check xem còn giường không? Thay vào đó ta có thể để AUTO hoàn toàn, đương nhiên hoàn toàm có thể mở rộng để vào các khoa có tên cụ thể