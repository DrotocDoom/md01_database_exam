CREATE DATABASE EduSmartDB;

CREATE SCHEMA EduSmart;

CREATE TABLE EduSmart.Students(
    MaHV VARCHAR(10) PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    SDT VARCHAR(15),
    NgaySinh DATE
);

CREATE TABLE EduSmart.Courses(
    MaKH VARCHAR(10) PRIMARY KEY,
    TenKH VARCHAR(100) NOT NULL,
    TheLoai VARCHAR(50),
    HocPhi NUMERIC(12, 2) CHECK ( HocPhi > 0 ),
    SoLuongHV INT DEFAULT 0
);

CREATE TABLE EduSmart.Enrollments(
    MaDK VARCHAR(10) PRIMARY KEY,
    MaHV VARCHAR(10) NOT NULL,
    MaKH VARCHAR(10) NOT NULL,
    NgayDK DATE DEFAULT CURRENT_DATE,
    TrangThai VARCHAR(20),
    FOREIGN KEY (MaHV) REFERENCES EduSmart.Students(MaHV),
    FOREIGN KEY (MaKH) REFERENCES EduSmart.Courses(MaKH)
);

CREATE TABLE EduSmart.Payments(
    MaTT VARCHAR(10) PRIMARY KEY,
    MaDK VARCHAR(10) NOT NULL,
    PhuongThuc VARCHAR(50),
    NgayTT DATE,
    SoTien NUMERIC(12, 2) CHECK ( SoTien > 0 ),
    FOREIGN KEY (MaDK) REFERENCES EduSmart.Enrollments(MaDK)
);

INSERT INTO EduSmart.Students (MaHV, HoTen, Email, SDT, NgaySinh) VALUES
('S001', 'Nguyen Van An', 'an.n@example.com', '0981234567', '1999-10-11'),
('S002', 'Tran Thi Binh', 'binh.t@example.com', '0902345678', '1992-01-02'),
('S003', 'Le Minh Chau', 'chau.l@example.com', '0913456789', '2001-11-02'),
('S004', 'Pham Quoc Dat', 'dat.p@example.com', '0984567890', '1998-02-11'),
('S005', 'Vo Thanh Em', 'em.v@example.com', '0935678901', '1998-03-02');

INSERT INTO EduSmart.Courses (MaKH, TenKH, TheLoai, HocPhi, SoLuongHV) VALUES
('C001', 'Python Basic', 'Lập trình', 1200000),
('C002', 'Digital Mkt', 'Marketing', 850000),
('C003', 'Data Analysis', 'Phân tích dữ liệu', 1500000),
('C004', 'UI/UX Design', 'Thiết kế', 1000000),
('C005', 'Advanced Java', 'Lập trình', 1800000);

INSERT INTO EduSmart.Enrollments(MaDK, MaHV, MaKH, NgayDK, TrangThai) VALUES
('EN001', 'S001', 'C001', '2025-06-01', 'Đang học'),
('EN002', 'S002', 'C001', '2025-06-02', 'Hoàn thành'),
('EN003', 'S003', 'C001', '2025-06-03', 'Hoàn thành'),
('EN004', 'S004', 'C002', '2025-06-04', 'Đã Huỷ'),
('EN005', 'S005', 'C003', '2025-06-05', 'Đang học');

INSERT INTO EduSmart.Payments(MaTT, MaDK, PhuongThuc, NgayTT, SoTien) VALUES
('PA001', 'EN001', 'Credit Card', '2025-06-01', 1200000),
('PA002', 'EN002', 'E-Wallet', '2025-06-02', 1200000),
('PA003', 'EN003', 'Bank Transfer', '2025-06-04', 1200000),
('PA004', 'EN004', 'Credit Card', '2025-06-05', 850000);

-- Thao tác nghiệp vụ

SELECT * FROM EduSmart.Courses;
-- 1.Cập nhật học phí
UPDATE EduSmart.Courses
SET HocPhi = HocPhi * 0.8
WHERE TheLoai = 'Lập trình';

-- 2.Huỷ đăng ký học

-- Muốn xoá học viên có mã S001, cần xoá các bản ghi liên quan trong bảng Payments và Enrollments trước khi xoá bản ghi trong bảng Students.
-- Nếu không thực hiện theo thứ tự này, sẽ gặp lỗi vi phạm ràng buộc khóa ngoại.
-- Thứ tuợng xoá: Payments -> Enrollments -> Students
DELETE FROM EduSmart.Payments
WHERE MaDK IN (SELECT MaDK FROM EduSmart.Enrollments WHERE MaHV = 'S001');

DELETE FROM EduSmart.Enrollments
WHERE MaHV = 'S001';

DELETE FROM EduSmart.Students
WHERE MaHV = 'S001';

--3.Báo cáo danh sách đã thanh toán
SELECT p.MaDK, s.HoTen, c.TenKH, p.NgayTT, p.SoTien FROM EduSmart.Payments p
INNER JOIN EduSmart.Enrollments e ON p.MaDK = e.MaDK
INNER JOIN EduSmart.Students s ON e.MaHV = s.MaHV
INNER JOIN EduSmart.Courses c ON e.MaKH = c.MaKH
ORDER BY p.NgayTT DESC;

--4.Tìm kiếm học viên quên thông tin (số 098) và sinh năm 1998
SELECT MaHV, HoTen, SDT FROM EduSmart.Students
WHERE SDT LIKE '098%' AND EXTRACT(YEAR FROM NgaySinh) = 1998;

--5.Hiển thi danh sách lên Web
SELECT MaKH, TenKH, HocPhi FROM EduSmart.Courses
ORDER BY MaKH
OFFSET 2 ROW FETCH NEXT 2 ROWS ONLY;

-- Báo cáo & phân tính nghiệp vụ

--1. Xuất biên lai tổng hợp
SELECT s.MaHV, s.HoTen, c.TenKH, c.HocPhi FROM EduSmart.Students s
INNER JOIN EduSmart.Enrollments e ON s.MaHV = e.MaHV
INNER JOIN EduSmart.Courses c ON e.MaKH = c.MaKH
LEFT JOIN EduSmart.Payments p ON e.MaDK = p.MaDK
WHERE p.MaDK IS NULL;

--2 Tính KPI & Khoá học "Best-seller"
SELECT c.MaKH, c.TenKH, count(c.MaKH) as TongSoDK FROM EduSmart.Courses c
INNER JOIN edusmart.Enrollments e on c.MaKH = e.MaKH
GROUP BY c.MaKH
HAVING count(c.MaKH) > 2
ORDER BY TongSoDK DESC;

--3 Thanh tra học phí(Nợ Cược)
SELECT e.MaDK, s.MaHV, s.HoTen, e.NgayDK FROM EduSmart.Students s
INNER JOIN EduSmart.Enrollments e ON s.MaHV = e.MaHV
INNER JOIN EduSmart.Courses c ON e.MaKH = c.MaKH
LEFT JOIN EduSmart.Payments p ON e.MaDK = p.MaDK
WHERE p.MaDK IS NULL;

--4. Phân tích khách hàng thân thiên(VIP)

SELECT s.MaHV, s.Email, sum(p.SoTien) as TongSoTien FROM EduSmart.Payments p
INNER JOIN EduSmart.Enrollments e ON p.MaDK = e.MaDK
INNER JOIN EduSmart.Students s ON e.MaHV = s.MaHV
GROUP BY s.MaHV, s.Email
HAVING sum(p.SoTien) > 1000000
ORDER BY TongSoTien DESC;

-- View, Trigger, Function/Procedure

--1.View KHoá học mới ghi danh

CREATE VIEW vwRecentEnrollments AS
SELECT s.HoTen, c.TenKH, e.NgayDK, e.TrangThai FROM EduSmart.Enrollments e
INNER JOIN edusmart.Students S on e.MaHV = S.MaHV
INNER JOIN edusmart.Courses C on e.MaKH = C.MaKH
WHERE e.NgayDK > '2025-06-01';

SELECT * FROM vwRecentEnrollments;

--2.View Doanh thu khoá học cao
CREATE VIEW vm_HighRevenueCourses AS
SELECT c.TenKH, c.TheLoai, sum(p.SoTien) FROM EduSmart.Courses c
INNER JOIN EduSmart.Enrollments e
ON c.MaKH = e.MaKH
INNER JOIN EduSmart.Payments p
ON e.MaDK = p.MaDK
GROUP BY c.MaKH, c.TenKH, c.TheLoai
HAVING sum(p.SoTien) > 1000000;

SELECT * FROM vm_HighRevenueCourses;

--3.Trigger Kiểm tra logic ngày thanh toán
CREATE FUNCTION fn_CheckPaymentDate() RETURNS trigger
AS $$
DECLARE ngayDK DATE;
BEGIN
    SELECT NgayDK INTO ngayDK FROM EduSmart.Enrollments WHERE MaDK = NEW.MaDK;
    IF NEW.NgayTT < ngayDK THEN
        RAISE EXCEPTION 'Ngày thanh toán không được trước ngày đăng ký';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_check_payment_date
BEFORE INSERT OR UPDATE ON EduSmart.Payments
FOR EACH ROW
EXECUTE FUNCTION fn_CheckPaymentDate();

INSERT INTO EduSmart.Payments (MaTT, MaDK, PhuongThuc, NgayTT, SoTien) VALUES
('PA005', 'EN005', 'Credit Card', '2025-06-01', 1500000);

--4. Trigger: Cập nhật sĩ số lớp học

CREATE FUNCTION fn_UpdateStudentCount() RETURNS trigger
AS $$
BEGIN
    UPDATE EduSmart.Courses
    SET SoLuongHV = SoLuongHV + 1
    WHERE MaKH = NEW.MaKH;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_update_student_count
AFTER INSERT ON EduSmart.Enrollments
FOR EACH ROW
EXECUTE FUNCTION fn_UpdateStudentCount();

INSERT INTO EduSmart.Enrollments(MaDK, MaHV, MaKH, NgayDK, TrangThai) VALUES
('EN006', 'S002', 'C003', '2025-06-06', 'Đang học');

SELECT MaKH, TenKH, SoLuongHV FROM EduSmart.Courses
WHERE MaKH = 'C003';

--5. Procedure: Thêm khoá học mới
CREATE OR REPLACE PROCEDURE sp_add_course( p_MaKH VARCHAR, p_TenKH VARCHAR, p_TheLoai VARCHAR, p_HocPhi NUMERIC)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO EduSmart.Courses (MaKH, TenKH, TheLoai, HocPhi)
    VALUES (p_MaKH, p_TenKH, p_TheLoai, p_HocPhi);
END;
$$;

SELECT * FROM EduSmart.Courses;

DO
$$
BEGIN
    CALL sp_add_course('C006', 'Machine Learning', 'Phân tích dữ liệu', 2000000);
END;
$$;

-- 6.Procedure:Chuyển đổi khoá học
CREATE OR REPLACE PROCEDURE sp_switch_cource( p_MaDK VARCHAR, p_NewMaKH VARCHAR)
LANGUAGE plpgsql
AS $$
DECLARE oldMaKH VARCHAR(10);
BEGIN
    SELECT MaKH INTO oldMaKH FROM EduSmart.Enrollments WHERE MaDK = p_MaDK;

    UPDATE EduSmart.Enrollments
    SET MaKH = p_NewMaKH
    WHERE MaDK = p_MaDK;

    UPDATE EduSmart.Courses
    SET SoLuongHV = SoLuongHV - 1
    WHERE MaKH = oldMaKH;

    UPDATE EduSmart.Courses
    SET SoLuongHV = SoLuongHV + 1
    WHERE MaKH = p_NewMaKH;


END;
$$;

DO
$$
BEGIN
    CALL sp_switch_cource('EN005', 'C002');
END;
$$;

SELECT MaDK, MaHV, MaKH FROM EduSmart.Enrollments
WHERE MaDK = 'EN005';

SELECT MaKH, TenKH, SoLuongHV FROM EduSmart.Courses
WHERE MaKH IN ('C002', 'C003');
