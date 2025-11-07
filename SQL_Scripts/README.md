# HƯỚNG DẪN CHẠY SQL SCRIPTS

## Mục lục
1. [Giới thiệu](#giới-thiệu)
2. [Chuẩn bị](#chuẩn-bị)
3. [Thứ tự thực thi](#thứ-tự-thực-thi)
4. [Chi tiết từng script](#chi-tiết-từng-script)
5. [Troubleshooting](#troubleshooting)

---

## Giới thiệu

Thư mục này chứa các SQL scripts để triển khai hệ thống cơ sở dữ liệu phân tán cho hệ thống thi trắc nghiệm online.

### Kiến trúc hệ thống
```
Server 1 (CS1)          Server 2 (CS2)          Server 3 (Tra cứu)
- TN_CSDLPT_CS1         - TN_CSDLPT_CS2         - TN_CSDLPT_TRACUU
- Dữ liệu CS1           - Dữ liệu CS2           - Linked Servers
- Khoa HN               - Khoa HCM              - Views tổng hợp
- Lớp HN                - Lớp HCM               - Stored Procedures
- SV HN                 - SV HCM                - Truy vấn phân tán
```

---

## Chuẩn bị

### Yêu cầu
- **SQL Server 2019** (Developer/Express Edition) đã cài trên cả 3 máy
- **SQL Server Management Studio (SSMS)** hoặc Azure Data Studio
- **Radmin VPN** đã kết nối 3 máy vào cùng mạng
- **Tài khoản sa** đã kích hoạt với mật khẩu mạnh
- **Firewall** đã mở port 1433 trên cả 3 máy

### Kiểm tra trước khi chạy

#### 1. Kiểm tra SQL Server đang chạy
```bash
# Ubuntu (Server 1)
sudo systemctl status mssql-server

# Windows (Server 2, 3)
# Services -> SQL Server -> Status: Running
```

#### 2. Kiểm tra kết nối mạng
```bash
# Từ Server 3, ping đến Server 1 và 2
ping <IP_Server1>
ping <IP_Server2>
```

#### 3. Kiểm tra port 1433
```bash
# Ubuntu
sudo netstat -tulpn | grep 1433

# Windows PowerShell
Test-NetConnection -ComputerName <IP_Server> -Port 1433
```

#### 4. Test kết nối SQL
```sql
-- Từ SSMS, connect đến:
-- Server 1: <IP_Server1>\SQLEXPRESS (hoặc chỉ IP nếu default instance)
-- Server 2: <IP_Server2>\SQLEXPRESS
-- Server 3: <IP_Server3>\SQLEXPRESS
```

---

## Thứ tự thực thi

### Bước 1: Tạo schema trên Server 1 (CS1)

**File:** `01_CREATE_DATABASE_SCHEMA.sql`

```sql
-- Mở file trong SSMS
-- Kết nối đến Server 1
-- SỬA DÒNG 16: Đổi tên database thành TN_CSDLPT_CS1
-- Nhấn F5 để execute
```

**Kết quả mong đợi:**
- Database `TN_CSDLPT_CS1` được tạo
- 9 bảng được tạo với indexes và constraints
- Message: "Schema created successfully!"

---

### Bước 2: Tạo schema trên Server 2 (CS2)

**File:** `01_CREATE_DATABASE_SCHEMA.sql` (cùng file)

```sql
-- Mở file trong SSMS
-- Kết nối đến Server 2
-- SỬA DÒNG 16: Đổi tên database thành TN_CSDLPT_CS2
-- Nhấn F5 để execute
```

**Kết quả mong đợi:**
- Database `TN_CSDLPT_CS2` được tạo
- 9 bảng được tạo với indexes và constraints

---

### Bước 3: Tạo schema trên Server 3 (Tra cứu)

**File:** `01_CREATE_DATABASE_SCHEMA.sql` (cùng file)

```sql
-- Mở file trong SSMS
-- Kết nối đến Server 3
-- SỬA DÒNG 16: Đổi tên database thành TN_CSDLPT_TRACUU
-- Nhấn F5 để execute
```

**Kết quả mong đợi:**
- Database `TN_CSDLPT_TRACUU` được tạo
- 9 bảng được tạo (dù có thể để trống, chỉ dùng cho COSO và MONHOC)

---

### Bước 4: Chèn dữ liệu vào Server 1 (CS1)

**File:** `02_INSERT_DATA_CS1.sql`

```sql
-- Kết nối đến Server 1
-- Đảm bảo đang USE TN_CSDLPT_CS1
-- Nhấn F5 để execute
```

**Dữ liệu được chèn:**
- COSO: 2 cơ sở (CS1, CS2)
- MONHOC: 5 môn học (MMTCB, AVCB, CSDL, CTDL, LTCB)
- KHOA: 3 khoa của CS1 (KHMT, CNTT, HTTT)
- LOP: 3 lớp của CS1
- GIAOVIEN: 5 giảng viên CS1
- SINHVIEN: 9 sinh viên CS1 (bao gồm 4 thành viên nhóm)
- BODE: 60 câu hỏi (MMTCB: 30 câu, AVCB: 30 câu)
- GIAOVIEN_DANGKY: 4 kỳ thi
- BANGDIEM: 5 kết quả thi

**Kết quả mong đợi:**
- Message: "Data inserted successfully for CS1!"

---

### Bước 5: Chèn dữ liệu vào Server 2 (CS2)

**File:** `03_INSERT_DATA_CS2.sql`

```sql
-- Kết nối đến Server 2
-- Đảm bảo đang USE TN_CSDLPT_CS2
-- Nhấn F5 để execute
```

**Dữ liệu được chèn:**
- COSO: 2 cơ sở (giống Server 1 - replicated)
- MONHOC: 5 môn học (giống Server 1 - replicated)
- KHOA: 3 khoa của CS2 (DTVT, KT, QTKD)
- LOP: 3 lớp của CS2
- GIAOVIEN: 5 giảng viên CS2
- SINHVIEN: 6 sinh viên CS2
- BODE: 60 câu hỏi (CSDL: 30 câu, CTDL: 30 câu)
- GIAOVIEN_DANGKY: 4 kỳ thi
- BANGDIEM: 5 kết quả thi

**Kết quả mong đợi:**
- Message: "Data inserted successfully for CS2!"

---

### Bước 6: Tạo Linked Servers trên Server 3

**File:** `04_CREATE_LINKED_SERVERS.sql`

**QUAN TRỌNG:** Phải sửa file trước khi chạy!

```sql
-- Mở file trong editor
-- SỬA CÁC GIÁ TRỊ SAU:

-- Dòng 17: Thay IP_CS1 bằng IP thực của Server 1
@datasrc='192.168.1.100\SQLEXPRESS'  -- Ví dụ

-- Dòng 24: Thay mật khẩu sa
@rmtpassword='MatKhauManhCuaBan123!'

-- Dòng 39: Thay IP_CS2 bằng IP thực của Server 2
@datasrc='192.168.1.101\SQLEXPRESS'  -- Ví dụ

-- Dòng 46: Thay mật khẩu sa
@rmtpassword='MatKhauManhCuaBan123!'
```

**Sau khi sửa:**
```sql
-- Kết nối đến Server 3
-- Nhấn F5 để execute
```

**Kiểm tra:**
```sql
-- Xem linked servers
SELECT name, provider, data_source 
FROM sys.servers 
WHERE is_linked = 1;

-- Test kết nối
SELECT * FROM OPENQUERY(LINK_CS1, 'SELECT @@SERVERNAME');
SELECT * FROM OPENQUERY(LINK_CS2, 'SELECT @@SERVERNAME');
```

**Kết quả mong đợi:**
- 2 linked servers: LINK_CS1, LINK_CS2
- Test query trả về tên server

---

### Bước 7: Tạo Distributed Views trên Server 3

**File:** `05_CREATE_DISTRIBUTED_VIEWS.sql`

```sql
-- Kết nối đến Server 3
-- Đảm bảo đang USE TN_CSDLPT_TRACUU
-- Nhấn F5 để execute
```

**Views được tạo:**
1. `V_KHOA_ALL` - Tất cả khoa từ CS1 và CS2
2. `V_LOP_ALL` - Tất cả lớp
3. `V_GIAOVIEN_ALL` - Tất cả giảng viên
4. `V_SINHVIEN_ALL` - Tất cả sinh viên
5. `V_BODE_ALL` - Tất cả câu hỏi
6. `V_GIAOVIEN_DANGKY_ALL` - Tất cả đăng ký thi
7. `V_BANGDIEM_ALL` - Tất cả bảng điểm
8. `V_THONGTIN_THI` - Thông tin chi tiết kỳ thi
9. `V_KETQUA_THI` - Kết quả thi sinh viên
10. `V_THONGKE_DIEM_MONHOC` - Thống kê theo môn
11. `V_THONGKE_DIEM_LOP` - Thống kê theo lớp

**Kiểm tra:**
```sql
-- Xem tất cả sinh viên từ cả 2 cơ sở
SELECT * FROM V_SINHVIEN_ALL;

-- Xem thống kê điểm
SELECT * FROM V_THONGKE_DIEM_MONHOC;
```

**Kết quả mong đợi:**
- 11 views được tạo
- Query trả về dữ liệu từ cả CS1 và CS2

---

### Bước 8: Tạo Stored Procedures trên Server 3

**File:** `06_SP_LAY_CAU_HOI_THI.sql`

```sql
-- Kết nối đến Server 3
-- Đảm bảo đang USE TN_CSDLPT_TRACUU
-- Nhấn F5 để execute
```

**Stored Procedures được tạo:**
1. `SP_LAY_CAU_HOI_THI` - Lấy câu hỏi thi (70%-30%)
2. `SP_NOP_BAI_THI` - Nộp bài và chấm điểm tự động
3. `SP_XEM_KETQUA_THI` - Xem kết quả thi

**Test:**
```sql
-- Test lấy câu hỏi
EXEC SP_LAY_CAU_HOI_THI 
    @MALOP = 'K24DTCN',
    @MAMH = 'MMTCB',
    @TRINHDO = 'A',
    @SOCAU = 20,
    @LAN = 1;

-- Kết quả: 20 câu hỏi, 14 câu từ CS1 (70%), 6 câu từ CS2 (30%)
```

**Kết quả mong đợi:**
- 3 stored procedures được tạo
- Test trả về câu hỏi với tỷ lệ đúng

---

## Chi tiết từng script

### 01_CREATE_DATABASE_SCHEMA.sql
- **Mục đích:** Tạo cấu trúc database
- **Chạy trên:** Cả 3 servers (sửa tên database mỗi lần)
- **Thời gian:** ~5 giây/server
- **Lưu ý:** Phải sửa dòng 16 (tên database) trước khi chạy

### 02_INSERT_DATA_CS1.sql
- **Mục đích:** Chèn dữ liệu mẫu cho CS1
- **Chạy trên:** Server 1
- **Thời gian:** ~10 giây
- **Dữ liệu:** 60 câu hỏi MMTCB + AVCB, 9 sinh viên

### 03_INSERT_DATA_CS2.sql
- **Mục đích:** Chèn dữ liệu mẫu cho CS2
- **Chạy trên:** Server 2
- **Thời gian:** ~10 giây
- **Dữ liệu:** 60 câu hỏi CSDL + CTDL, 6 sinh viên

### 04_CREATE_LINKED_SERVERS.sql
- **Mục đích:** Kết nối Server 3 với Server 1, 2
- **Chạy trên:** Server 3
- **Thời gian:** ~15 giây
- **Lưu ý:** PHẢI SỬA IP và mật khẩu trước khi chạy

### 05_CREATE_DISTRIBUTED_VIEWS.sql
- **Mục đích:** Tạo views hợp nhất dữ liệu
- **Chạy trên:** Server 3
- **Thời gian:** ~20 giây
- **Yêu cầu:** Linked servers đã tạo

### 06_SP_LAY_CAU_HOI_THI.sql
- **Mục đích:** Tạo logic nghiệp vụ
- **Chạy trên:** Server 3
- **Thời gian:** ~10 giây
- **Chức năng:** Lấy câu hỏi, chấm điểm, xem kết quả

---

## Troubleshooting

### Lỗi: "Cannot open database"
**Nguyên nhân:** Database chưa được tạo hoặc sai tên

**Giải pháp:**
```sql
-- Kiểm tra danh sách database
SELECT name FROM sys.databases;

-- Tạo database nếu chưa có
CREATE DATABASE TN_CSDLPT_CS1;
GO
```

---

### Lỗi: "Login failed for user 'sa'"
**Nguyên nhân:** SQL Authentication chưa bật hoặc sai mật khẩu

**Giải pháp:**
```sql
-- Bật mixed mode authentication
-- SSMS -> Server Properties -> Security -> SQL Server and Windows Authentication mode
-- Restart SQL Server

-- Reset password sa (nếu cần)
ALTER LOGIN sa WITH PASSWORD = 'NewStrongPassword123!';
ALTER LOGIN sa ENABLE;
```

---

### Lỗi: "SQL Server does not exist or access denied" (Linked Server)
**Nguyên nhân:** 
1. Firewall chặn port 1433
2. SQL Server Browser không chạy
3. IP sai
4. Remote connection không bật

**Giải pháp:**
```bash
# 1. Mở firewall (Ubuntu)
sudo ufw allow 1433/tcp
sudo ufw reload

# 2. Mở firewall (Windows)
New-NetFirewallRule -DisplayName "SQL Server" -Direction Inbound -Protocol TCP -LocalPort 1433 -Action Allow

# 3. Bật remote connections
# SSMS -> Server Properties -> Connections -> Allow remote connections
# Restart SQL Server

# 4. Start SQL Server Browser (Windows)
# Services -> SQL Server Browser -> Start
```

---

### Lỗi: "Cannot insert duplicate key"
**Nguyên nhân:** Dữ liệu đã tồn tại (chạy lại script)

**Giải pháp:**
```sql
-- Xóa dữ liệu cũ trước khi chạy lại
USE TN_CSDLPT_CS1;
DELETE FROM BANGDIEM;
DELETE FROM GIAOVIEN_DANGKY;
DELETE FROM BODE;
DELETE FROM SINHVIEN;
DELETE FROM GIAOVIEN;
DELETE FROM LOP;
DELETE FROM KHOA;
DELETE FROM MONHOC;
DELETE FROM COSO;

-- Hoặc drop và tạo lại database
DROP DATABASE TN_CSDLPT_CS1;
-- Chạy lại script 01
```

---

### Lỗi: "Không đủ câu hỏi" khi test SP
**Nguyên nhân:** Chưa chèn đủ dữ liệu BODE

**Giải pháp:**
```sql
-- Kiểm tra số lượng câu hỏi
SELECT MAMH, TRINHDO, COUNT(*) AS SOCAU
FROM V_BODE_ALL
GROUP BY MAMH, TRINHDO;

-- Đảm bảo đã chạy script 02 và 03
```

---

### Lỗi: Linked Server chậm
**Nguyên nhân:** Network latency

**Giải pháp:**
```sql
-- Tăng timeout
EXEC sp_serveroption 'LINK_CS1', 'query timeout', '300';
EXEC sp_serveroption 'LINK_CS1', 'connect timeout', '60';

-- Sử dụng OPENQUERY thay vì four-part name
-- Nhanh hơn:
SELECT * FROM OPENQUERY(LINK_CS1, 'SELECT * FROM TN_CSDLPT_CS1.dbo.SINHVIEN');

-- Chậm hơn:
SELECT * FROM LINK_CS1.TN_CSDLPT_CS1.dbo.SINHVIEN;
```

---

## Kiểm tra hoàn thành

Sau khi chạy xong tất cả scripts, kiểm tra:

### 1. Trên Server 3, query tổng hợp:

```sql
USE TN_CSDLPT_TRACUU;

-- Tổng số sinh viên cả 2 cơ sở
SELECT COUNT(*) AS TONG_SV FROM V_SINHVIEN_ALL;
-- Kết quả mong đợi: 15 (9 CS1 + 6 CS2)

-- Tổng số câu hỏi
SELECT COUNT(*) AS TONG_CAU FROM V_BODE_ALL;
-- Kết quả mong đợi: 120 (60 CS1 + 60 CS2)

-- Tổng số khoa
SELECT COUNT(*) AS TONG_KHOA FROM V_KHOA_ALL;
-- Kết quả mong đợi: 6 (3 CS1 + 3 CS2)
```

### 2. Test lấy câu hỏi thi:

```sql
-- Lấy 20 câu MMTCB trình độ A cho lớp K24DTCN
EXEC SP_LAY_CAU_HOI_THI 
    @MALOP = 'K24DTCN',
    @MAMH = 'MMTCB',
    @TRINHDO = 'A',
    @SOCAU = 20,
    @LAN = 1;

-- Đếm nguồn câu hỏi
-- Phải có ~14 câu từ CS1, ~6 câu từ CS2
```

### 3. Test distributed transaction:

```sql
BEGIN DISTRIBUTED TRANSACTION;

-- Thêm sinh viên mới vào CS1
EXEC ('INSERT INTO TN_CSDLPT_CS1.dbo.SINHVIEN VALUES (''SV999'', N''Nguyễn'', N''Test'', ''2003-01-01'', N''Test'', ''K24DTCN'', ''123456'')')
    AT LINK_CS1;

COMMIT TRANSACTION;

-- Kiểm tra
SELECT * FROM V_SINHVIEN_ALL WHERE MASV = 'SV999';
```

---

## Ghi chú quan trọng

### Bảo mật
- **Đổi mật khẩu sa mặc định** ngay sau khi cài
- **Không commit mật khẩu** vào Git
- **Sử dụng Windows Authentication** trong production nếu có thể

### Performance
- **Index đã được tạo** trên các cột hay query
- **Thống kê tự động** được bật (AUTO_CREATE_STATISTICS)
- **Sử dụng OPENQUERY** cho linked server query nhanh hơn

### Backup
```sql
-- Backup database sau khi hoàn thành
BACKUP DATABASE TN_CSDLPT_CS1 
TO DISK = '/var/opt/mssql/backup/TN_CS1.bak'
WITH FORMAT, INIT;
```

### Monitoring
```sql
-- Xem hoạt động hiện tại
SELECT * FROM sys.dm_exec_requests WHERE status = 'running';

-- Xem linked server queries
SELECT * FROM sys.dm_exec_connections WHERE net_transport = 'TCP';
```

---

## Tài liệu tham khảo
- [SQL Server Documentation](https://docs.microsoft.com/en-us/sql/)
- [Linked Servers Guide](https://docs.microsoft.com/en-us/sql/relational-databases/linked-servers/)
- [Distributed Transactions](https://docs.microsoft.com/en-us/sql/relational-databases/distributed-transactions/)

---

**Tác giả:** Nhóm 11 - K24DTCN  
**Ngày cập nhật:** 2024  
**Phiên bản:** 1.0
