CREATE DATABASE ER_System;
USE ER_System;
-- 1. TẠO BẢNG PATIENTS
CREATE TABLE Patients (
    Patient_ID VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. TẠO BẢNG VITALS_LOGS
CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID VARCHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- Khóa ngoại
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

-- 3. TẠO COMPOSITE INDEX
CREATE INDEX idx_patient_time
ON Vitals_Logs (Patient_ID, Record_Time);

-- 4. TẠO VIEW DASHBOARD
CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,

    -- Nếu chưa có dữ liệu thì hiển thị Pending
    COALESCE(v.Heart_Rate, 'Pending') AS Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure,
    v.Record_Time,

    -- Phân loại mức độ nguy cấp
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        WHEN v.Heart_Rate IS NULL THEN 'PENDING'
        ELSE 'STABLE'
    END AS Urgency_Level

FROM Patients p

-- LEFT JOIN để vẫn hiện bệnh nhân chưa có dữ liệu
LEFT JOIN Vitals_Logs v 
    ON p.Patient_ID = v.Patient_ID

-- Lấy bản ghi MỚI NHẤT
AND v.Record_Time = (
    SELECT MAX(v2.Record_Time)
    FROM Vitals_Logs v2
    WHERE v2.Patient_ID = p.Patient_ID
);

-- 5. TEST BẢO MẬT VIEW

-- Thử INSERT (thường sẽ bị lỗi hoặc không cho phép)
INSERT INTO ER_Dashboard_View (Patient_ID, Full_Name)
VALUES ('BN999', 'Test Patient');

-- Thử UPDATE (cũng sẽ bị chặn)
UPDATE ER_Dashboard_View
SET Heart_Rate = 80
WHERE Patient_ID = 'BN001';