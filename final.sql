DROP DATABASE IF EXISTS exam_db;
CREATE DATABASE exam_db;
USE exam_db;

-- Bảng 1 (Customers): Mã khách hàng, Họ tên, Số điện thoại (Unique), Email, Ngày tham gia (Mặc định ngày hiện tại)
CREATE TABLE Customers (
    Customer_ID VARCHAR(10),
    Full_Name VARCHAR(100),
    Phone_Number VARCHAR(15),
    Email VARCHAR(100),
    Join_Date DATE DEFAULT (CURRENT_DATE)
);

-- Bảng 2 (Insurance_Packages): Mã gói bảo hiểm, Tên gói (Ví dụ: 'Sức khỏe', 'Ô tô', 'Nhân thọ'), Hạn mức chi trả tối đa (Phải > 0), Phí bảo hiểm cơ bản
CREATE TABLE Insurance_Packages (
    Package_ID VARCHAR(10),
    Package_Name VARCHAR(100),
    Max_Limit BIGINT,
    Base_Premium BIGINT
);

-- Bảng 3 (Policies): Mã hợp đồng, Mã khách hàng, Mã gói bảo hiểm, Ngày bắt đầu, Ngày kết thúc, Trạng thái (Ví dụ: 'Active', 'Expired', 'Cancelled')
CREATE TABLE Policies (
    Policy_ID VARCHAR(10),
    Customer_ID VARCHAR(10),
    Package_ID VARCHAR(10),
    Start_Date DATE,
    End_Date DATE,
    Status VARCHAR(20)
);

-- Bảng 4 (Claims): Mã yêu cầu bồi thường, Mã hợp đồng, Ngày yêu cầu, Số tiền yêu cầu (Phải > 0), Trạng thái duyệt ('Pending', 'Approved', 'Rejected')
CREATE TABLE Claims (
    Claim_ID VARCHAR(10),
    Policy_ID VARCHAR(10),
    Claim_Date DATE,
    Claim_Amount BIGINT,
    Status VARCHAR(20)
);

-- Bảng 5 (Claim_Processing_Log): Mã nhật ký, Mã yêu cầu, Nội dung xử lý, Thời điểm ghi nhận, Người xử lý
CREATE TABLE Claim_Processing_Log (
    Log_ID VARCHAR(50),
    Claim_ID VARCHAR(10),
    Action_Detail VARCHAR(255),
    Recorded_At DATETIME,
    Processor VARCHAR(50)
);

-- insert dữ liệu mẫu 
INSERT INTO Customers VALUES
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

INSERT INTO Insurance_Packages VALUES
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);

INSERT INTO Policies VALUES
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

INSERT INTO Claims VALUES
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');

INSERT INTO Claim_Processing_Log VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');

-- Viết câu lệnh tăng phí bảo hiểm cơ bản thêm 15% cho các gói bảo hiểm có hạn mức chi trả trên 500.000.000 VNĐ
UPDATE Insurance_Packages
SET Base_Premium = Base_Premium * 1.15
WHERE Max_Limit > 500000000;

-- Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày 20/6/2025
DELETE FROM Claim_Processing_Log
WHERE Recorded_At < '2025-06-20';

-- Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026
SELECT * FROM Policies
WHERE Status = 'Active' AND YEAR(End_Date) = 2026;

-- Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây
SELECT Full_Name, Email
FROM Customers
WHERE Full_Name LIKE '%Hoàng%' AND YEAR(Join_Date) >= 2025;

-- Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất, bỏ qua yêu cầu cao nhất (lấy từ vị trí số 2 đến số 4)
SELECT * FROM Claims
ORDER BY Claim_Amount DESC
LIMIT 3 OFFSET 1;

-- Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có)
SELECT c.Full_Name, ip.Package_Name, p.Start_Date, cl.Claim_Amount
FROM Customers c
JOIN Policies p ON c.Customer_ID = p.Customer_ID
JOIN Insurance_Packages ip ON p.Package_ID = ip.Package_ID
LEFT JOIN Claims cl ON p.Policy_ID = cl.Policy_ID;

-- Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng. Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ
SELECT c.Full_Name, SUM(cl.Claim_Amount) AS Total_Paid
FROM Customers c
JOIN Policies p ON c.Customer_ID = p.Customer_ID
JOIN Claims cl ON p.Policy_ID = cl.Policy_ID
WHERE cl.Status = 'Approved'
GROUP BY c.Full_Name
HAVING SUM(cl.Claim_Amount) > 50000000;

-- Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất
SELECT ip.Package_Name, COUNT(p.Policy_ID) AS Total_Customers
FROM Insurance_Packages ip
JOIN Policies p ON ip.Package_ID = p.Package_ID
GROUP BY ip.Package_Name
ORDER BY Total_Customers DESC
LIMIT 1;

-- Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date
CREATE INDEX idx_policy_status_date
ON Policies (Status, Start_Date);

-- Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, và Tổng phí bảo hiểm định kỳ họ phải trả
CREATE VIEW vw_customer_summary AS
SELECT c.Full_Name,
       COUNT(p.Policy_ID) AS Total_Policies,
       SUM(ip.Base_Premium) AS Total_Premium
FROM Customers c
LEFT JOIN Policies p ON c.Customer_ID = p.Customer_ID
LEFT JOIN Insurance_Packages ip ON p.Package_ID = ip.Package_ID
GROUP BY c.Full_Name;

-- Trigger & Stored Procedure
DELIMITER $$
-- Viết Trigger trg_after_claim_approved. Khi một yêu cầu bồi thường chuyển trạng thái sang 'Approved', tự động thêm một dòng vào Claim_Processing_Log với nội dung 'Payment processed to customer'
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Approved' AND OLD.Status <> 'Approved' THEN
        INSERT INTO Claim_Processing_Log
        VALUES (UUID(), NEW.Claim_ID, 'Payment processed to customer', NOW(), 'System');
    END IF;
END$$

-- Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'
CREATE TRIGGER trg_prevent_delete_active_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
    IF OLD.Status = 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot delete active policy';
    END IF;
END$$

/* 	Viết Procedure sp_check_claim_limit nhận vào Mã yêu cầu bồi thường. Trả về tham số OUT message:
    - 'Exceeded' nếu Số tiền yêu cầu > Hạn mức chi trả của gói bảo hiểm tương ứng.
    - 'Valid' nếu Số tiền yêu cầu <= Hạn mức chi trả.
*/
CREATE PROCEDURE sp_check_claim_limit(
    IN p_claim_id VARCHAR(10),
    OUT message VARCHAR(20)
)
BEGIN
    DECLARE claim_amt BIGINT;
    DECLARE max_limit BIGINT;

    SELECT cl.Claim_Amount, ip.Max_Limit
    INTO claim_amt, max_limit
    FROM Claims cl
    JOIN Policies p ON cl.Policy_ID = p.Policy_ID
    JOIN Insurance_Packages ip ON p.Package_ID = ip.Package_ID
    WHERE cl.Claim_ID = p_claim_id;

    IF claim_amt > max_limit THEN
        SET message = 'Exceeded';
    ELSE
        SET message = 'Valid';
    END IF;
END$$

/*	Viết Procedure sp_cancel_policy để hủy một hợp đồng:
    - Bắt đầu giao dịch (Transaction).
    - Cập nhật trạng thái hợp đồng thành 'Cancelled'.
    - Ghi log vào Claim_Processing_Log lý do 'Customer requested cancellation'.
    - COMMIT nếu thành công, ROLLBACK nếu có lỗi xảy ra.
*/
DELIMITER ;
