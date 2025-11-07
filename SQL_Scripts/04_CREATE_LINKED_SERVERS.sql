-- ================================================
-- SCRIPT TẠO LINKED SERVER
-- File: 04_CREATE_LINKED_SERVERS.sql
-- Mục đích: Thiết lập kết nối giữa các server
-- Chạy trên: Server 3 (Tra cứu) - Database: TN_CSDLPT_TRACUU
-- ================================================

USE master;
GO

-- ================================================
-- TẠO LINKED SERVER ĐẾN CS1
-- Thay đổi IP_CS1 thành IP thực tế của Server 1
-- ================================================
EXEC sp_addlinkedserver   
    @server='LINK_CS1',  
    @srvproduct='',  
    @provider='SQLNCLI',  
    @datasrc='IP_CS1\SQLEXPRESS';  -- Hoặc 'IP_CS1' nếu dùng default instance
GO

-- Cấu hình login cho linked server
EXEC sp_addlinkedsrvlogin  
    @rmtsrvname='LINK_CS1',  
    @useself='False',  
    @locallogin=NULL,  
    @rmtuser='sa',  
    @rmtpassword='YOUR_SA_PASSWORD';
GO

-- Cấu hình tùy chọn cho linked server
EXEC sp_serveroption 'LINK_CS1', 'collation compatible', 'true';
EXEC sp_serveroption 'LINK_CS1', 'data access', 'true';
EXEC sp_serveroption 'LINK_CS1', 'rpc', 'true';
EXEC sp_serveroption 'LINK_CS1', 'rpc out', 'true';
EXEC sp_serveroption 'LINK_CS1', 'connect timeout', '0';
EXEC sp_serveroption 'LINK_CS1', 'query timeout', '0';
GO

-- ================================================
-- TẠO LINKED SERVER ĐẾN CS2
-- Thay đổi IP_CS2 thành IP thực tế của Server 2
-- ================================================
EXEC sp_addlinkedserver   
    @server='LINK_CS2',  
    @srvproduct='',  
    @provider='SQLNCLI',  
    @datasrc='IP_CS2\SQLEXPRESS';  -- Hoặc 'IP_CS2' nếu dùng default instance
GO

-- Cấu hình login cho linked server
EXEC sp_addlinkedsrvlogin  
    @rmtsrvname='LINK_CS2',  
    @useself='False',  
    @locallogin=NULL,  
    @rmtuser='sa',  
    @rmtpassword='YOUR_SA_PASSWORD';
GO

-- Cấu hình tùy chọn cho linked server
EXEC sp_serveroption 'LINK_CS2', 'collation compatible', 'true';
EXEC sp_serveroption 'LINK_CS2', 'data access', 'true';
EXEC sp_serveroption 'LINK_CS2', 'rpc', 'true';
EXEC sp_serveroption 'LINK_CS2', 'rpc out', 'true';
EXEC sp_serveroption 'LINK_CS2', 'connect timeout', '0';
EXEC sp_serveroption 'LINK_CS2', 'query timeout', '0';
GO

-- ================================================
-- KIỂM TRA LINKED SERVER
-- ================================================
-- Xem danh sách linked servers
SELECT name, provider, data_source, is_remote_login_enabled
FROM sys.servers
WHERE is_linked = 1;
GO

-- Test kết nối đến CS1
SELECT * FROM OPENQUERY(LINK_CS1, 'SELECT @@SERVERNAME AS ServerName, GETDATE() AS ServerTime');
GO

-- Test kết nối đến CS2
SELECT * FROM OPENQUERY(LINK_CS2, 'SELECT @@SERVERNAME AS ServerName, GETDATE() AS ServerTime');
GO

-- Test truy vấn dữ liệu từ CS1
SELECT * FROM LINK_CS1.TN_CSDLPT_CS1.dbo.COSO;
GO

-- Test truy vấn dữ liệu từ CS2
SELECT * FROM LINK_CS2.TN_CSDLPT_CS2.dbo.COSO;
GO

-- ================================================
-- HƯỚNG DẪN SỬ DỤNG LINKED SERVER
-- ================================================

-- Cú pháp 1: Four-part name
-- SELECT * FROM [LinkedServerName].[DatabaseName].[SchemaName].[TableName]
-- Ví dụ: SELECT * FROM LINK_CS1.TN_CSDLPT_CS1.dbo.SINHVIEN

-- Cú pháp 2: OPENQUERY
-- SELECT * FROM OPENQUERY([LinkedServerName], 'SELECT query')
-- Ví dụ: SELECT * FROM OPENQUERY(LINK_CS1, 'SELECT * FROM TN_CSDLPT_CS1.dbo.SINHVIEN WHERE MALOP = ''K24DTCN''')

-- Cú pháp 3: EXECUTE AT
-- EXECUTE ('SQL query') AT [LinkedServerName]
-- Ví dụ: EXECUTE ('SELECT * FROM TN_CSDLPT_CS1.dbo.SINHVIEN') AT LINK_CS1

-- ================================================
-- TROUBLESHOOTING
-- ================================================

-- Nếu gặp lỗi "Login failed for user", kiểm tra:
-- 1. SQL Server Authentication đã bật chưa
-- 2. Tài khoản sa đã enable chưa
-- 3. Firewall đã mở port 1433 chưa
-- 4. SQL Server Browser service đã chạy chưa (nếu dùng named instance)

-- Nếu gặp lỗi timeout, tăng timeout:
-- EXEC sp_serveroption 'LINK_CS1', 'query timeout', '300';

-- Xóa linked server (nếu cần tạo lại):
-- EXEC sp_dropserver 'LINK_CS1', 'droplogins';
-- EXEC sp_dropserver 'LINK_CS2', 'droplogins';

PRINT 'Linked servers created successfully!';
PRINT 'Please update IP addresses and passwords before running.';
GO
