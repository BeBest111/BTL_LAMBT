-- ================================================
-- SCRIPT TẠO VIEWS PHÂN TÁN
-- File: 05_CREATE_DISTRIBUTED_VIEWS.sql
-- Mục đích: Tạo views hợp nhất dữ liệu từ nhiều server
-- Chạy trên: Server 3 (Tra cứu) - Database: TN_CSDLPT_TRACUU
-- Yêu cầu: Linked servers đã được tạo (LINK_CS1, LINK_CS2)
-- ================================================

USE TN_CSDLPT_TRACUU;
GO

-- ================================================
-- VIEW: V_KHOA_ALL
-- Mục đích: Hợp nhất tất cả khoa từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_KHOA_ALL AS
SELECT MAKH, TENKH, MACS
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.KHOA
UNION ALL
SELECT MAKH, TENKH, MACS
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.KHOA;
GO

-- ================================================
-- VIEW: V_LOP_ALL
-- Mục đích: Hợp nhất tất cả lớp từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_LOP_ALL AS
SELECT MALOP, TENLOP, MAKH
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.LOP
UNION ALL
SELECT MALOP, TENLOP, MAKH
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.LOP;
GO

-- ================================================
-- VIEW: V_GIAOVIEN_ALL
-- Mục đích: Hợp nhất tất cả giảng viên từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_GIAOVIEN_ALL AS
SELECT MAGV, HO, TEN, HOCVI, MAKH
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.GIAOVIEN
UNION ALL
SELECT MAGV, HO, TEN, HOCVI, MAKH
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.GIAOVIEN;
GO

-- ================================================
-- VIEW: V_SINHVIEN_ALL
-- Mục đích: Hợp nhất tất cả sinh viên từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_SINHVIEN_ALL AS
SELECT MASV, HO, TEN, NGAYSINH, DIACHI, MALOP, PASSWORD
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.SINHVIEN
UNION ALL
SELECT MASV, HO, TEN, NGAYSINH, DIACHI, MALOP, PASSWORD
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.SINHVIEN;
GO

-- ================================================
-- VIEW: V_BODE_ALL
-- Mục đích: Hợp nhất tất cả câu hỏi từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_BODE_ALL AS
SELECT CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN, MAGV
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.BODE
UNION ALL
SELECT CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN, MAGV
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.BODE;
GO

-- ================================================
-- VIEW: V_GIAOVIEN_DANGKY_ALL
-- Mục đích: Hợp nhất tất cả đăng ký thi từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_GIAOVIEN_DANGKY_ALL AS
SELECT MAGV, MALOP, MAMH, TRINHDO, NGAYTHI, LAN, SOCAUTHI, THOIGIAN
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.GIAOVIEN_DANGKY
UNION ALL
SELECT MAGV, MALOP, MAMH, TRINHDO, NGAYTHI, LAN, SOCAUTHI, THOIGIAN
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.GIAOVIEN_DANGKY;
GO

-- ================================================
-- VIEW: V_BANGDIEM_ALL
-- Mục đích: Hợp nhất tất cả bảng điểm từ cả 2 cơ sở
-- ================================================
CREATE OR ALTER VIEW V_BANGDIEM_ALL AS
SELECT MASV, MAMH, LAN, NGAYTHI, DIEM
FROM LINK_CS1.TN_CSDLPT_CS1.dbo.BANGDIEM
UNION ALL
SELECT MASV, MAMH, LAN, NGAYTHI, DIEM
FROM LINK_CS2.TN_CSDLPT_CS2.dbo.BANGDIEM;
GO

-- ================================================
-- VIEW: V_THONGTIN_THI
-- Mục đích: View chi tiết thông tin thi (JOIN nhiều bảng)
-- ================================================
CREATE OR ALTER VIEW V_THONGTIN_THI AS
SELECT 
    gvdk.MALOP,
    l.TENLOP,
    gvdk.MAMH,
    mh.TENMH,
    gvdk.TRINHDO,
    gvdk.NGAYTHI,
    gvdk.LAN,
    gvdk.SOCAUTHI,
    gvdk.THOIGIAN,
    gv.MAGV,
    gv.HO + ' ' + gv.TEN AS TENGV,
    k.MACS
FROM V_GIAOVIEN_DANGKY_ALL gvdk
JOIN V_LOP_ALL l ON gvdk.MALOP = l.MALOP
JOIN MONHOC mh ON gvdk.MAMH = mh.MAMH
JOIN V_GIAOVIEN_ALL gv ON gvdk.MAGV = gv.MAGV
JOIN V_KHOA_ALL k ON l.MAKH = k.MAKH;
GO

-- ================================================
-- VIEW: V_KETQUA_THI
-- Mục đích: View kết quả thi của sinh viên
-- ================================================
CREATE OR ALTER VIEW V_KETQUA_THI AS
SELECT 
    sv.MASV,
    sv.HO + ' ' + sv.TEN AS TENSV,
    sv.MALOP,
    l.TENLOP,
    bd.MAMH,
    mh.TENMH,
    bd.LAN,
    bd.NGAYTHI,
    bd.DIEM,
    k.MACS
FROM V_BANGDIEM_ALL bd
JOIN V_SINHVIEN_ALL sv ON bd.MASV = sv.MASV
JOIN V_LOP_ALL l ON sv.MALOP = l.MALOP
JOIN MONHOC mh ON bd.MAMH = mh.MAMH
JOIN V_KHOA_ALL k ON l.MAKH = k.MAKH;
GO

-- ================================================
-- VIEW: V_THONGKE_DIEM_MONHOC
-- Mục đích: Thống kê điểm theo môn học
-- ================================================
CREATE OR ALTER VIEW V_THONGKE_DIEM_MONHOC AS
SELECT 
    mh.MAMH,
    mh.TENMH,
    bd.LAN,
    COUNT(*) AS SOLUONGTHI,
    AVG(bd.DIEM) AS DIEMTRUNGBINH,
    MAX(bd.DIEM) AS DIEMCAONHAT,
    MIN(bd.DIEM) AS DIEMTHAPNHAT,
    SUM(CASE WHEN bd.DIEM >= 5 THEN 1 ELSE 0 END) AS SOLUONGDAT,
    SUM(CASE WHEN bd.DIEM < 5 THEN 1 ELSE 0 END) AS SOLUONGTRUOT
FROM V_BANGDIEM_ALL bd
JOIN MONHOC mh ON bd.MAMH = mh.MAMH
GROUP BY mh.MAMH, mh.TENMH, bd.LAN;
GO

-- ================================================
-- VIEW: V_THONGKE_DIEM_LOP
-- Mục đích: Thống kê điểm theo lớp
-- ================================================
CREATE OR ALTER VIEW V_THONGKE_DIEM_LOP AS
SELECT 
    l.MALOP,
    l.TENLOP,
    bd.MAMH,
    mh.TENMH,
    bd.LAN,
    COUNT(*) AS SOLUONGTHI,
    AVG(bd.DIEM) AS DIEMTRUNGBINH,
    MAX(bd.DIEM) AS DIEMCAONHAT,
    MIN(bd.DIEM) AS DIEMTHAPNHAT
FROM V_BANGDIEM_ALL bd
JOIN V_SINHVIEN_ALL sv ON bd.MASV = sv.MASV
JOIN V_LOP_ALL l ON sv.MALOP = l.MALOP
JOIN MONHOC mh ON bd.MAMH = mh.MAMH
GROUP BY l.MALOP, l.TENLOP, bd.MAMH, mh.TENMH, bd.LAN;
GO

-- ================================================
-- KIỂM TRA VIEWS
-- ================================================

-- Kiểm tra tất cả views đã tạo
SELECT name, type_desc, create_date, modify_date
FROM sys.views
WHERE name LIKE 'V_%'
ORDER BY name;
GO

-- Test query một số views
PRINT 'Testing V_KHOA_ALL:';
SELECT * FROM V_KHOA_ALL;
GO

PRINT 'Testing V_SINHVIEN_ALL:';
SELECT TOP 10 * FROM V_SINHVIEN_ALL;
GO

PRINT 'Testing V_THONGTIN_THI:';
SELECT * FROM V_THONGTIN_THI;
GO

PRINT 'Testing V_THONGKE_DIEM_MONHOC:';
SELECT * FROM V_THONGKE_DIEM_MONHOC;
GO

PRINT 'Distributed views created successfully!';
GO

-- ================================================
-- HƯỚNG DẪN SỬ DỤNG
-- ================================================

-- Sử dụng views như bảng thường:
-- SELECT * FROM V_SINHVIEN_ALL WHERE MALOP = 'K24DTCN';
-- SELECT * FROM V_KETQUA_THI WHERE MAMH = 'MMTCB';
-- SELECT * FROM V_THONGKE_DIEM_MONHOC WHERE MAMH = 'CSDL';

-- Views này giúp:
-- 1. Truy vấn dữ liệu từ nhiều server như một database duy nhất
-- 2. Ẩn đi độ phức tạp của distributed query
-- 3. Dễ dàng tạo báo cáo tổng hợp
-- 4. Tăng tính bảo mật bằng cách giới hạn quyền truy cập
