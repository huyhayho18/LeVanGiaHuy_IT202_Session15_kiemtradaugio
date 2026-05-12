CREATE DATABASE studentManager;
USE studentManager;

CREATE TABLE students (
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10, 2) DEFAULT 0
);

CREATE TABLE subjects (
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK(credits > 0)
);

CREATE TABLE grades (
	student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4, 2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY(student_id) REFERENCES students(student_id),
	FOREIGN KEY(subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4, 2),
    new_score DECIMAL(4, 2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(student_id) REFERENCES students(student_id)
);

INSERT INTO students(student_id, full_name, total_debt)
VALUES
	('SV001', 'NGUYỄN VĂN A', 1000000),
    ('SV002', 'NGUYỄN VĂN B', 2000000),
    ('SV003', 'NGUYỄN VĂN C', 3000000),
    ('SV004', 'NGUYỄN VĂN D', 4000000),
    ('SV005', 'NGUYỄN VĂN E', 5000000);

INSERT INTO subjects(subject_id, subject_name, credits)
VALUES
	('SJ001', 'TOÁN', 4),
    ('SJ002', 'NGỮ VĂN', 3),
    ('SJ003', 'TIẾNG ANH', 3),
    ('SJ004', 'HÓA HỌC', 1),
    ('SJ005', 'SINH HỌC', 2);

INSERT INTO grades(student_id, subject_id, score)
VALUES
	('SV001', 'SJ001', 9),
    ('SV002', 'SJ002', 8),
    ('SV003', 'SJ003', 8.5),
    ('SV004', 'SJ004', 7),
    ('SV005', 'SJ005', 9);
    
-- CAU 1
DELIMITER //

CREATE TRIGGER tg_check_score 
BEFORE INSERT ON grades FOR EACH ROW
BEGIN
	IF NEW.score < 0 THEN SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN SET NEW.score = 10;
    END IF;
END //

DELIMITER ;

-- CAU 2
START TRANSACTION ;
INSERT INTO students(student_id ,full_name)
VALUES
	('SV02','Ha Bich Ngoc');
UPDATE students 
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT;

-- CAU 3
DELIMITER //
CREATE TRIGGER tg_log_grade_update 
AFTER UPDATE ON grades FOR EACH ROW
BEGIN
	INSERT INTO grade_log (student_id,old_score,new_score)
    VALUES
		(student_id, OLD.score, NEW.score);
END //

DELIMITER ;

-- CAU 4
DELIMITER //
CREATE PROCEDURE sp_pay_tuition  (
	IN p_student_id VARCHAR(5)
)
BEGIN
	DECLARE p_total_debt DECIMAL(10, 2);
    SELECT total_debt INTO p_total_debt FROM students
    WHERE student_id = p_student_id;
	START TRANSACTION;
    UPDATE students 
    SET p_total_debt = 2000000
    WHERE p_student_id = 'SV01';
    
    IF total_debt < 0 THEN ROLLBACK ;
    ELSE COMMIT;
    END IF;
END //

DELIMITER ;

DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades FOR EACH ROW
BEGIN

END // 
DELIMITER ;


