-- ================================================
-- STORED PROCEDURE: LẤY CÂU HỎI THI THEO YÊU CẦU
-- File: 06_SP_LAY_CAU_HOI_THI.sql
-- Mục đích: Lấy câu hỏi thi với tỷ lệ 70% cơ sở, 30% cơ sở khác
-- Chạy trên: Server 3 (Tra cứu) - Database: TN_CSDLPT_TRACUU
-- ================================================

USE TN_CSDLPT_TRACUU;
GO

CREATE OR ALTER PROCEDURE SP_LAY_CAU_HOI_THI
    @MALOP NCHAR(15),
    @MAMH NCHAR(5),
    @TRINHDO NCHAR(1),
    @SOCAU INT,
    @LAN SMALLINT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Biến lưu kết quả
    DECLARE @MACS NCHAR(3);
    DECLARE @SOCAU_COSO INT;
    DECLARE @SOCAU_KHAC INT;
    
    -- Xác định cơ sở của lớp
    SELECT @MACS = k.MACS
    FROM V_LOP_ALL l
    JOIN V_KHOA_ALL k ON l.MAKH = k.MAKH
    WHERE l.MALOP = @MALOP;
    
    -- Kiểm tra lớp có tồn tại không
    IF @MACS IS NULL
    BEGIN
        RAISERROR('Lớp không tồn tại', 16, 1);
        RETURN;
    END
    
    -- Tính số câu hỏi từ cơ sở và cơ sở khác
    SET @SOCAU_COSO = CEILING(@SOCAU * 0.7);  -- 70% từ cơ sở của sinh viên
    SET @SOCAU_KHAC = @SOCAU - @SOCAU_COSO;   -- 30% còn lại
    
    -- Bảng tạm lưu câu hỏi
    DECLARE @CauHoiThi TABLE (
        CAUHOI INT,
        MAMH NCHAR(5),
        TRINHDO NCHAR(1),
        NOIDUNG NTEXT,
        A NTEXT,
        B NTEXT,
        C NTEXT,
        D NTEXT,
        DAP_AN NCHAR(1),
        MAGV NCHAR(8),
        NGUON NVARCHAR(10)
    );
    
    -- Lấy câu hỏi từ cơ sở của sinh viên (70%)
    INSERT INTO @CauHoiThi
    SELECT TOP (@SOCAU_COSO)
        bd.CAUHOI,
        bd.MAMH,
        bd.TRINHDO,
        bd.NOIDUNG,
        bd.A,
        bd.B,
        bd.C,
        bd.D,
        bd.DAP_AN,
        bd.MAGV,
        'Cơ sở ' + @MACS AS NGUON
    FROM V_BODE_ALL bd
    JOIN V_GIAOVIEN_ALL gv ON bd.MAGV = gv.MAGV
    JOIN V_KHOA_ALL k ON gv.MAKH = k.MAKH
    WHERE bd.MAMH = @MAMH
      AND bd.TRINHDO = @TRINHDO
      AND k.MACS = @MACS
    ORDER BY NEWID();  -- Random
    
    -- Đếm số câu đã lấy được từ cơ sở
    DECLARE @SoLuongDaLay INT;
    SELECT @SoLuongDaLay = COUNT(*) FROM @CauHoiThi;
    
    -- Nếu không đủ 70% từ cơ sở, bổ sung từ cơ sở khác
    IF @SoLuongDaLay < @SOCAU_COSO
    BEGIN
        SET @SOCAU_KHAC = @SOCAU - @SoLuongDaLay;
    END
    
    -- Lấy câu hỏi từ cơ sở khác (30% hoặc phần còn thiếu)
    INSERT INTO @CauHoiThi
    SELECT TOP (@SOCAU_KHAC)
        bd.CAUHOI,
        bd.MAMH,
        bd.TRINHDO,
        bd.NOIDUNG,
        bd.A,
        bd.B,
        bd.C,
        bd.D,
        bd.DAP_AN,
        bd.MAGV,
        'Cơ sở khác' AS NGUON
    FROM V_BODE_ALL bd
    JOIN V_GIAOVIEN_ALL gv ON bd.MAGV = gv.MAGV
    JOIN V_KHOA_ALL k ON gv.MAKH = k.MAKH
    WHERE bd.MAMH = @MAMH
      AND bd.TRINHDO = @TRINHDO
      AND k.MACS <> @MACS
      AND bd.CAUHOI NOT IN (SELECT CAUHOI FROM @CauHoiThi)
    ORDER BY NEWID();  -- Random
    
    -- Kiểm tra đủ số lượng câu hỏi chưa
    DECLARE @TongSoCau INT;
    SELECT @TongSoCau = COUNT(*) FROM @CauHoiThi;
    
    IF @TongSoCau < @SOCAU
    BEGIN
        DECLARE @Message NVARCHAR(200);
        SET @Message = N'Không đủ câu hỏi! Chỉ có ' + CAST(@TongSoCau AS NVARCHAR(10)) 
                     + N' câu, yêu cầu ' + CAST(@SOCAU AS NVARCHAR(10)) + N' câu.';
        RAISERROR(@Message, 16, 1);
        RETURN;
    END
    
    -- Trả về kết quả
    SELECT 
        ROW_NUMBER() OVER (ORDER BY NEWID()) AS STT,
        CAUHOI,
        MAMH,
        TRINHDO,
        CAST(NOIDUNG AS NVARCHAR(MAX)) AS NOIDUNG,
        CAST(A AS NVARCHAR(MAX)) AS A,
        CAST(B AS NVARCHAR(MAX)) AS B,
        CAST(C AS NVARCHAR(MAX)) AS C,
        CAST(D AS NVARCHAR(MAX)) AS D,
        NGUON
    FROM @CauHoiThi
    ORDER BY STT;
    
END;
GO

-- ================================================
-- STORED PROCEDURE: LƯU BÀI THI VÀ CHẤM ĐIỂM
-- ================================================

CREATE OR ALTER PROCEDURE SP_NOP_BAI_THI
    @MASV NCHAR(8),
    @MAMH NCHAR(5),
    @LAN SMALLINT,
    @DapAnSinhVien NVARCHAR(MAX)  -- Chuỗi dạng: "1:A,2:B,3:C,..."
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Biến
        DECLARE @NGAYTHI DATETIME = GETDATE();
        DECLARE @SoCauDung INT = 0;
        DECLARE @TongSoCau INT = 0;
        DECLARE @Diem FLOAT;
        DECLARE @MALOP NCHAR(15);
        DECLARE @MACS NCHAR(3);
        
        -- Lấy thông tin sinh viên
        SELECT @MALOP = MALOP
        FROM V_SINHVIEN_ALL
        WHERE MASV = @MASV;
        
        IF @MALOP IS NULL
        BEGIN
            RAISERROR('Sinh viên không tồn tại', 16, 1);
            RETURN;
        END
        
        -- Xác định cơ sở
        SELECT @MACS = k.MACS
        FROM V_LOP_ALL l
        JOIN V_KHOA_ALL k ON l.MAKH = k.MAKH
        WHERE l.MALOP = @MALOP;
        
        -- Phân tích đáp án sinh viên
        DECLARE @DapAnTable TABLE (
            CAUHOI INT,
            DAP_AN_SV NCHAR(1)
        );
        
        -- Parse chuỗi đáp án (format: "1:A,2:B,3:C,...")
        DECLARE @Pos INT = 1;
        DECLARE @Pair NVARCHAR(50);
        DECLARE @CauHoi INT;
        DECLARE @DapAn NCHAR(1);
        
        WHILE @Pos <= LEN(@DapAnSinhVien)
        BEGIN
            DECLARE @CommaPos INT = CHARINDEX(',', @DapAnSinhVien, @Pos);
            IF @CommaPos = 0 
                SET @CommaPos = LEN(@DapAnSinhVien) + 1;
            
            SET @Pair = SUBSTRING(@DapAnSinhVien, @Pos, @CommaPos - @Pos);
            
            IF LEN(@Pair) > 0
            BEGIN
                DECLARE @ColonPos INT = CHARINDEX(':', @Pair);
                IF @ColonPos > 0
                BEGIN
                    SET @CauHoi = CAST(SUBSTRING(@Pair, 1, @ColonPos - 1) AS INT);
                    SET @DapAn = RTRIM(SUBSTRING(@Pair, @ColonPos + 1, 1));
                    
                    INSERT INTO @DapAnTable (CAUHOI, DAP_AN_SV)
                    VALUES (@CauHoi, @DapAn);
                END
            END
            
            SET @Pos = @CommaPos + 1;
        END
        
        -- Chấm điểm
        SELECT @TongSoCau = COUNT(*)
        FROM @DapAnTable;
        
        SELECT @SoCauDung = COUNT(*)
        FROM @DapAnTable da
        JOIN V_BODE_ALL bd ON da.CAUHOI = bd.CAUHOI
        WHERE da.DAP_AN_SV = bd.DAP_AN;
        
        -- Tính điểm (thang 10)
        IF @TongSoCau > 0
            SET @Diem = CAST(@SoCauDung AS FLOAT) / @TongSoCau * 10;
        ELSE
            SET @Diem = 0;
        
        -- Làm tròn 1 chữ số thập phân
        SET @Diem = ROUND(@Diem, 1);
        
        -- Lưu điểm vào server tương ứng
        IF @MACS = 'CS1'
        BEGIN
            -- Lưu vào CS1
            EXEC ('INSERT INTO TN_CSDLPT_CS1.dbo.BANGDIEM (MASV, MAMH, LAN, NGAYTHI, DIEM) 
                   VALUES (''' + @MASV + ''', ''' + @MAMH + ''', ' + @LAN + ', ''' + @NGAYTHI + ''', ' + @Diem + ')')
                AT LINK_CS1;
        END
        ELSE IF @MACS = 'CS2'
        BEGIN
            -- Lưu vào CS2
            EXEC ('INSERT INTO TN_CSDLPT_CS2.dbo.BANGDIEM (MASV, MAMH, LAN, NGAYTHI, DIEM) 
                   VALUES (''' + @MASV + ''', ''' + @MAMH + ''', ' + @LAN + ', ''' + @NGAYTHI + ''', ' + @Diem + ')')
                AT LINK_CS2;
        END
        
        COMMIT TRANSACTION;
        
        -- Trả về kết quả
        SELECT 
            @MASV AS MASV,
            @MAMH AS MAMH,
            @LAN AS LAN,
            @TongSoCau AS TONGSO_CAU,
            @SoCauDung AS SOCAU_DUNG,
            @Diem AS DIEM,
            @NGAYTHI AS NGAYTHI;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- ================================================
-- STORED PROCEDURE: XEM KÊT QUẢ THI
-- ================================================

CREATE OR ALTER PROCEDURE SP_XEM_KETQUA_THI
    @MASV NCHAR(8) = NULL,
    @MALOP NCHAR(15) = NULL,
    @MAMH NCHAR(5) = NULL,
    @LAN SMALLINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        kq.MASV,
        kq.TENSV,
        kq.MALOP,
        kq.TENLOP,
        kq.MAMH,
        kq.TENMH,
        kq.LAN,
        kq.NGAYTHI,
        kq.DIEM,
        CASE 
            WHEN kq.DIEM >= 9 THEN N'Xuất sắc'
            WHEN kq.DIEM >= 8 THEN N'Giỏi'
            WHEN kq.DIEM >= 6.5 THEN N'Khá'
            WHEN kq.DIEM >= 5 THEN N'Trung bình'
            ELSE N'Yếu'
        END AS XEPLOAI
    FROM V_KETQUA_THI kq
    WHERE (@MASV IS NULL OR kq.MASV = @MASV)
      AND (@MALOP IS NULL OR kq.MALOP = @MALOP)
      AND (@MAMH IS NULL OR kq.MAMH = @MAMH)
      AND (@LAN IS NULL OR kq.LAN = @LAN)
    ORDER BY kq.NGAYTHI DESC;
END;
GO

-- ================================================
-- KIỂM TRA STORED PROCEDURES
-- ================================================

PRINT 'Testing SP_LAY_CAU_HOI_THI:';
EXEC SP_LAY_CAU_HOI_THI 
    @MALOP = 'K24DTCN',
    @MAMH = 'MMTCB',
    @TRINHDO = 'A',
    @SOCAU = 10,
    @LAN = 1;
GO

PRINT 'Testing SP_XEM_KETQUA_THI:';
EXEC SP_XEM_KETQUA_THI 
    @MAMH = 'MMTCB';
GO

-- Liệt kê các stored procedures
SELECT name, type_desc, create_date, modify_date
FROM sys.procedures
WHERE name LIKE 'SP_%'
ORDER BY name;
GO

PRINT 'Stored procedures created successfully!';
GO
