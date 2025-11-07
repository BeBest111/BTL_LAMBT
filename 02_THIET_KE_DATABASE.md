# THIẾT KẾ VÀ PHÂN MẢNH DATABASE

## I. PHÂN TÍCH PHÂN MẢNH

### 1. Chiến lược phân mảnh

**Mục tiêu**: Phân tán dữ liệu theo cơ sở (CS1, CS2)

**Loại phân mảnh**: **Phân mảnh ngang (Horizontal Fragmentation)**

**Lý do chọn phân mảnh ngang:**
- Dữ liệu tự nhiên được chia theo cơ sở
- Mỗi cơ sở quản lý sinh viên, giáo viên riêng
- Giảm thiểu truy vấn distributed
- Tăng hiệu suất local query

### 2. Bảng phân loại

#### A. Bảng KHÔNG phân mảnh (Replicated)
```
COSO       : Thông tin 2 cơ sở (ít data, thường đọc)
MONHOC     : Danh sách môn học (ít data, ổn định)
```
→ **Nhân bản đầy đủ trên cả 3 server**

#### B. Bảng phân mảnh theo CƠ SỞ

```
KHOA              : Phân mảnh theo MACS
├─ LOP            : Phân mảnh dẫn xuất theo MAKH
│  ├─ SINHVIEN    : Phân mảnh dẫn xuất theo MALOP
│  └─ GIAOVIEN_DANGKY : Phân mảnh dẫn xuất theo MALOP
└─ GIAOVIEN       : Phân mảnh dẫn xuất theo MAKH
   └─ BODE        : Phân mảnh dẫn xuất theo MAGV
      └─ BANGDIEM : Phân mảnh dẫn xuất theo MASV
```

## II. SQL SCRIPT PHÂN MẢNH

### 1. Tạo schema cơ bản trên cả 3 server

```sql
-- File: 01_CREATE_TABLES.sql
-- Chạy trên cả 3 server

USE TN_CSDLPT;
GO

-- Table COSO (không phân mảnh)
CREATE TABLE COSO (
    MACS NCHAR(3) PRIMARY KEY,
    TENCS NVARCHAR(50) UNIQUE NOT NULL,
    DIACHI NVARCHAR(100)
);

-- Table MONHOC (không phân mảnh)
CREATE TABLE MONHOC (
    MAMH NCHAR(5) PRIMARY KEY,
    TENMH NVARCHAR(50) UNIQUE NOT NULL
);

-- Table KHOA (phân mảnh theo MACS)
CREATE TABLE KHOA (
    MAKH NCHAR(8) PRIMARY KEY,
    TENKH NVARCHAR(50) UNIQUE NOT NULL,
    MACS NCHAR(3) FOREIGN KEY REFERENCES COSO(MACS)
);

-- Table LOP (phân mảnh dẫn xuất)
CREATE TABLE LOP (
    MALOP NCHAR(15) PRIMARY KEY,
    TENLOP NVARCHAR(40) UNIQUE NOT NULL,
    MAKH NCHAR(8) FOREIGN KEY REFERENCES KHOA(MAKH)
);

-- Table GIAOVIEN (phân mảnh dẫn xuất)
CREATE TABLE GIAOVIEN (
    MAGV NCHAR(8) PRIMARY KEY,
    HO NVARCHAR(40),
    TEN NVARCHAR(10),
    HOCVI NVARCHAR(40),
    MAKH NCHAR(8) FOREIGN KEY REFERENCES KHOA(MAKH)
);

-- Table SINHVIEN (phân mảnh dẫn xuất)
CREATE TABLE SINHVIEN (
    MASV NCHAR(8) PRIMARY KEY,
    HO NVARCHAR(50),
    TEN NVARCHAR(10),
    NGAYSINH DATE,
    DIACHI NVARCHAR(100),
    MALOP NCHAR(15) FOREIGN KEY REFERENCES LOP(MALOP),
    PASSWORD NVARCHAR(30) NOT NULL
);

-- Table BODE (phân mảnh dẫn xuất)
CREATE TABLE BODE (
    CAUHOI INT IDENTITY(1,1) PRIMARY KEY,
    MAMH NCHAR(5) FOREIGN KEY REFERENCES MONHOC(MAMH),
    TRINHDO NCHAR(1) CHECK (TRINHDO IN ('A', 'B', 'C')),
    NOIDUNG NTEXT,
    A NTEXT,
    B NTEXT,
    C NTEXT,
    D NTEXT,
    DAP_AN NCHAR(1) CHECK (DAP_AN IN ('A', 'B', 'C', 'D')),
    MAGV NCHAR(8) FOREIGN KEY REFERENCES GIAOVIEN(MAGV)
);

-- Table GIAOVIEN_DANGKY (phân mảnh dẫn xuất)
CREATE TABLE GIAOVIEN_DANGKY (
    MAGV NCHAR(8) FOREIGN KEY REFERENCES GIAOVIEN(MAGV),
    MALOP NCHAR(15) FOREIGN KEY REFERENCES LOP(MALOP),
    MAMH NCHAR(5) FOREIGN KEY REFERENCES MONHOC(MAMH),
    TRINHDO NCHAR(1) CHECK (TRINHDO IN ('A', 'B', 'C')),
    NGAYTHI DATETIME DEFAULT GETDATE(),
    LAN SMALLINT CHECK (LAN >= 1 AND LAN <= 2),
    SOCAUTHI SMALLINT CHECK (SOCAUTHI >= 10 AND SOCAUTHI <= 100),
    THOIGIAN SMALLINT CHECK (THOIGIAN >= 15 AND THOIGIAN <= 60),
    CONSTRAINT PK_GIAOVIEN_DANGKY PRIMARY KEY (MALOP, MAMH, LAN)
);

-- Table BANGDIEM (phân mảnh dẫn xuất)
CREATE TABLE BANGDIEM (
    MASV NCHAR(8) FOREIGN KEY REFERENCES SINHVIEN(MASV),
    MAMH NCHAR(5) FOREIGN KEY REFERENCES MONHOC(MAMH),
    LAN SMALLINT CHECK (LAN >= 1 AND LAN <= 2),
    NGAYTHI DATETIME,
    DIEM FLOAT CHECK (DIEM >= 0 AND DIEM <= 10),
    CONSTRAINT PK_BANGDIEM PRIMARY KEY (MASV, MAMH, LAN)
);
GO
```

### 2. Insert dữ liệu cơ bản (không phân mảnh)

```sql
-- File: 02_INSERT_MASTER_DATA.sql
-- Chạy trên cả 3 server

USE TN_CSDLPT;
GO

-- Insert COSO
INSERT INTO COSO (MACS, TENCS, DIACHI) VALUES
('CS1', N'Cơ sở 1', N'11 Nguyễn Đình Chiểu, Phường Đakao, Quận 1, TP.HCM'),
('CS2', N'Cơ sở 2', N'Số 9 Man Thiện, Quận 9, TP.HCM');

-- Insert MONHOC
INSERT INTO MONHOC (MAMH, TENMH) VALUES
('AVCB ', N'ANH VĂN CĂN BẢN'),
('CTDL ', N'CẤU TRÚC DỮ LIỆU'),
('CSDL ', N'CƠ SỞ DỮ LIỆU'),
('MMTCB', N'MẠNG MÁY TÍNH CĂN BẢN');
GO
```

### 3. Phân mảnh dữ liệu cho Server 1 (CS1)

```sql
-- File: 03_INSERT_DATA_CS1.sql
-- Chỉ chạy trên SERVER 1

USE TN_CSDLPT_CS1;
GO

-- Insert KHOA của CS1
INSERT INTO KHOA (MAKH, TENKH, MACS) VALUES
('CNTT    ', N'Công nghệ thông tin', 'CS1'),
('KTPM    ', N'Kỹ thuật phần mềm', 'CS1');

-- Insert LOP của CS1
INSERT INTO LOP (MALOP, TENLOP, MAKH) VALUES
('TH04           ', N'TIN HỌC 2004', 'CNTT    '),
('TH05           ', N'TIN HỌC 2005', 'CNTT    '),
('KTPM01         ', N'KỸ THUẬT PM 2024', 'KTPM    ');

-- Insert GIAOVIEN của CS1
INSERT INTO GIAOVIEN (MAGV, HO, TEN, HOCVI, MAKH) VALUES
('TH101   ', N'KIEU DAC', N'THIEN', N'Thạc sĩ', 'CNTT    '),
('TH123   ', N'PHAN VAN ', N'HAI', N'Tiến sĩ', 'CNTT    '),
('TH234   ', N'DAO VAN ', N'TUYET', N'Thạc sĩ', 'CNTT    ');

-- Insert SINHVIEN của CS1
INSERT INTO SINHVIEN (MASV, HO, TEN, NGAYSINH, DIACHI, MALOP, PASSWORD) VALUES
('001     ', N'LÊ VĂN ', N'THÀNH', '1985-03-06', N'23/5 PHUNG KHAC KHOAN F3 Q3', 'TH04           ', '123456'),
('002     ', N'DAO TRONG', N'KHAI', '1979-08-19', N'15/72 LE VAN THO F8 GOVAP', 'TH04           ', '123456'),
('003     ', N'CAO TUAN', N'KHA', '1985-12-06', N'12/5 LE QUANG DINH F5 GO VAP', 'TH04           ', '123456'),
('004     ', N'HA THANH ', N'BINH', '1984-03-24', N'23/4 HOANG HOA THAM', 'TH04           ', '123456'),
('005     ', N'NGUYEN THÚY ', N'VÂN', '1987-11-06', N'7 HUYNH THUC KHANG', 'TH05           ', '123456');

-- Insert BODE của CS1 (một số câu hỏi)
-- (Copy từ TN_CSDLPT.sql, chỉ lấy câu hỏi của giáo viên CS1)
GO
```

### 4. Phân mảnh dữ liệu cho Server 2 (CS2)

```sql
-- File: 04_INSERT_DATA_CS2.sql
-- Chỉ chạy trên SERVER 2

USE TN_CSDLPT_CS2;
GO

-- Insert KHOA của CS2
INSERT INTO KHOA (MAKH, TENKH, MACS) VALUES
('VT      ', N'Viễn thông', 'CS2'),
('DT      ', N'Điện tử', 'CS2');

-- Insert LOP của CS2
INSERT INTO LOP (MALOP, TENLOP, MAKH) VALUES
('VT04           ', N'VIỄN THÔNG 2004', 'VT      '),
('D18CQCN01      ', N'Ngành CNTT Khóa 2018 -1', 'VT      ');

-- Insert GIAOVIEN của CS2
INSERT INTO GIAOVIEN (MAGV, HO, TEN, HOCVI, MAKH) VALUES
('TH657   ', N'PHAN HONG', N'NGOC', N'Tiến sĩ', 'VT      ');

-- Insert SINHVIEN của CS2
INSERT INTO SINHVIEN (MASV, HO, TEN, NGAYSINH, DIACHI, MALOP, PASSWORD) VALUES
('006     ', N'NGUYEN NGOC ', N'YEN', '1980-11-23', N'3/5 AN DUONG VUONG', 'VT04           ', '123456'),
('007     ', N'NGUYEN THUY ', N'DUNG', '1988-05-23', N'8 HUYNH VAN BANH f1 q binh thanh', 'VT04           ', '123456'),
('008     ', N'TRINH', N'PHONG', '1985-12-10', N'', 'D18CQCN01      ', '123456');
GO
```

### 5. Tạo View phân mảnh trên Server 3 (Tra cứu)

```sql
-- File: 05_CREATE_VIEWS_SERVER3.sql
-- Chỉ chạy trên SERVER 3 (Ubuntu)

USE TN_CSDLPT_TRACUU;
GO

-- View tổng hợp LOP từ cả 2 cơ sở
CREATE VIEW V_LOP_ALL AS
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.LOP
UNION ALL
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.LOP;
GO

-- View tổng hợp SINHVIEN
CREATE VIEW V_SINHVIEN_ALL AS
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.SINHVIEN
UNION ALL
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.SINHVIEN;
GO

-- View tổng hợp GIAOVIEN
CREATE VIEW V_GIAOVIEN_ALL AS
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.GIAOVIEN
UNION ALL
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.GIAOVIEN;
GO

-- View tổng hợp KHOA
CREATE VIEW V_KHOA_ALL AS
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.KHOA
UNION ALL
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.KHOA;
GO

-- View tổng hợp BODE
CREATE VIEW V_BODE_ALL AS
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.BODE
UNION ALL
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.BODE;
GO

-- View tổng hợp BANGDIEM
CREATE VIEW V_BANGDIEM_ALL AS
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.BANGDIEM
UNION ALL
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.BANGDIEM;
GO
```

## III. STORED PROCEDURES PHÂN TÁN

### 1. Stored Procedure: Lấy câu hỏi thi

```sql
-- File: 06_SP_LAY_CAU_HOI_THI.sql
-- Chạy trên cả 3 server

USE TN_CSDLPT;
GO

CREATE PROCEDURE SP_LAY_CAU_HOI_THI
    @MALOP NCHAR(15),
    @MAMH NCHAR(5),
    @TRINHDO NCHAR(1),
    @SOCAUTHI INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Xác định cơ sở của lớp
    DECLARE @MACS NCHAR(3);
    SELECT @MACS = K.MACS 
    FROM LOP L 
    JOIN KHOA K ON L.MAKH = K.MAKH 
    WHERE L.MALOP = @MALOP;
    
    -- Tính số câu cần lấy từ mỗi nguồn
    DECLARE @SoCauCoSo INT = @SOCAUTHI * 0.7;  -- 70% từ cơ sở của lớp
    DECLARE @SoCauKhac INT = @SOCAUTHI - @SoCauCoSo;  -- 30% từ cơ sở khác
    
    -- Tạo temp table để lưu câu hỏi
    CREATE TABLE #CauHoiThi (
        CAUHOI INT,
        MAMH NCHAR(5),
        TRINHDO NCHAR(1),
        NOIDUNG NTEXT,
        A NTEXT,
        B NTEXT,
        C NTEXT,
        D NTEXT,
        DAP_AN NCHAR(1)
    );
    
    -- Lấy câu hỏi từ cơ sở của lớp (70%)
    INSERT INTO #CauHoiThi
    SELECT TOP (@SoCauCoSo) 
        CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN
    FROM BODE B
    WHERE B.MAMH = @MAMH 
        AND B.TRINHDO = @TRINHDO
        AND B.MAGV IN (
            SELECT MAGV FROM GIAOVIEN G
            JOIN KHOA K ON G.MAKH = K.MAKH
            WHERE K.MACS = @MACS
        )
    ORDER BY NEWID();  -- Random
    
    -- Nếu không đủ 70%, lấy thêm từ trình độ thấp hơn
    DECLARE @SoCauDaLay INT = (SELECT COUNT(*) FROM #CauHoiThi);
    
    IF @SoCauDaLay < @SoCauCoSo AND @TRINHDO IN ('B', 'C')
    BEGIN
        DECLARE @TrinhDoThap NCHAR(1);
        SET @TrinhDoThap = CASE 
            WHEN @TRINHDO = 'C' THEN 'B'
            WHEN @TRINHDO = 'B' THEN 'A'
        END;
        
        INSERT INTO #CauHoiThi
        SELECT TOP (@SoCauCoSo - @SoCauDaLay)
            CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN
        FROM BODE B
        WHERE B.MAMH = @MAMH 
            AND B.TRINHDO = @TrinhDoThap
            AND B.CAUHOI NOT IN (SELECT CAUHOI FROM #CauHoiThi)
            AND B.MAGV IN (
                SELECT MAGV FROM GIAOVIEN G
                JOIN KHOA K ON G.MAKH = K.MAKH
                WHERE K.MACS = @MACS
            )
        ORDER BY NEWID();
    END
    
    -- Lấy thêm 30% từ cơ sở khác (nếu cần)
    SET @SoCauDaLay = (SELECT COUNT(*) FROM #CauHoiThi);
    
    IF @SoCauDaLay < @SOCAUTHI
    BEGIN
        -- TODO: Lấy từ linked server (cơ sở khác)
        -- Phần này cần triển khai với Linked Server
        INSERT INTO #CauHoiThi
        SELECT TOP (@SOCAUTHI - @SoCauDaLay)
            CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN
        FROM BODE B
        WHERE B.MAMH = @MAMH 
            AND B.TRINHDO <= @TRINHDO
            AND B.CAUHOI NOT IN (SELECT CAUHOI FROM #CauHoiThi)
        ORDER BY NEWID();
    END
    
    -- Trả về kết quả
    SELECT * FROM #CauHoiThi;
    
    DROP TABLE #CauHoiThi;
END
GO
```

### 2. Stored Procedure: Chấm điểm thi

```sql
-- File: 07_SP_CHAM_DIEM.sql

CREATE PROCEDURE SP_CHAM_DIEM
    @MASV NCHAR(8),
    @MAMH NCHAR(5),
    @LAN SMALLINT,
    @DapAnSinhVien NVARCHAR(MAX)  -- Format: "1:A,2:B,3:C,..."
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TongCau INT = 0;
    DECLARE @SoCauDung INT = 0;
    DECLARE @Diem FLOAT;
    
    -- Parse đáp án sinh viên
    DECLARE @DapAnTable TABLE (
        STT INT,
        CAUHOI INT,
        DapAnChon NCHAR(1)
    );
    
    -- TODO: Parse @DapAnSinhVien vào @DapAnTable
    
    -- Đếm số câu đúng
    SELECT @SoCauDung = COUNT(*)
    FROM @DapAnTable DA
    JOIN BODE B ON DA.CAUHOI = B.CAUHOI
    WHERE DA.DapAnChon = B.DAP_AN;
    
    SELECT @TongCau = COUNT(*) FROM @DapAnTable;
    
    -- Tính điểm
    SET @Diem = CAST(@SoCauDung AS FLOAT) / @TongCau * 10;
    
    -- Lưu vào BANGDIEM
    INSERT INTO BANGDIEM (MASV, MAMH, LAN, NGAYTHI, DIEM)
    VALUES (@MASV, @MAMH, @LAN, GETDATE(), @Diem);
    
    -- Trả về điểm
    SELECT @Diem AS DIEM;
END
GO
```

## IV. KIỂM TRA PHÂN MẢNH

### Test queries

```sql
-- Trên Server 1: Chỉ thấy dữ liệu CS1
SELECT K.TENKH, COUNT(L.MALOP) AS SoLop
FROM KHOA K
LEFT JOIN LOP L ON K.MAKH = L.MAKH
GROUP BY K.TENKH;

-- Trên Server 3: Thấy dữ liệu cả 2 cơ sở
SELECT * FROM V_LOP_ALL;
SELECT * FROM V_SINHVIEN_ALL;

-- Test phân mảnh
SELECT 
    K.MACS,
    K.TENKH,
    COUNT(DISTINCT L.MALOP) AS SoLop,
    COUNT(DISTINCT SV.MASV) AS SoSinhVien
FROM V_KHOA_ALL K
LEFT JOIN V_LOP_ALL L ON K.MAKH = L.MAKH
LEFT JOIN V_SINHVIEN_ALL SV ON L.MALOP = SV.MALOP
GROUP BY K.MACS, K.TENKH;
```

## V. DIAGRAM PHÂN MẢNH

```
┌────────────────────────────────────────────────────────────┐
│                     SERVER 3 (TRA CỨU)                     │
│                                                            │
│  COSO (full)          V_LOP_ALL (union)                   │
│  MONHOC (full)        V_SINHVIEN_ALL (union)              │
│                       V_GIAOVIEN_ALL (union)              │
│                       V_BODE_ALL (union)                  │
└────────────────────────────────────────────────────────────┘
                    ▲                        ▲
        Linked      │                        │    Linked
        Server      │                        │    Server
                    │                        │
    ┌───────────────┴──────────┐   ┌────────┴───────────────┐
    │   SERVER 1 (CS1)         │   │   SERVER 2 (CS2)       │
    │                          │   │                        │
    │  COSO (full)             │   │  COSO (full)           │
    │  MONHOC (full)           │   │  MONHOC (full)         │
    │                          │   │                        │
    │  KHOA (MACS='CS1')       │   │  KHOA (MACS='CS2')     │
    │  LOP (CS1)               │   │  LOP (CS2)             │
    │  GIAOVIEN (CS1)          │   │  GIAOVIEN (CS2)        │
    │  SINHVIEN (CS1)          │   │  SINHVIEN (CS2)        │
    │  BODE (CS1)              │   │  BODE (CS2)            │
    │  GIAOVIEN_DANGKY (CS1)   │   │  GIAOVIEN_DANGKY (CS2) │
    │  BANGDIEM (CS1)          │   │  BANGDIEM (CS2)        │
    └──────────────────────────┘   └────────────────────────┘
```

---

**Lưu ý:**
- File này chứa SQL scripts cho phân mảnh
- Chạy từng file theo thứ tự
- Test kỹ trước khi triển khai production
