# HƯỚNG DẪN PHÂN MẢNH VÀ REPLICATION

## Mục lục
1. [Tổng quan](#tổng-quan)
2. [Phân mảnh dữ liệu (Fragmentation)](#phân-mảnh-dữ-liệu)
3. [Replication trong SQL Server](#replication-trong-sql-server)
4. [Cấu hình Replication](#cấu-hình-replication)
5. [Giám sát và bảo trì](#giám-sát-và-bảo-trì)
6. [Xử lý xung đột](#xử-lý-xung-đột)
7. [Troubleshooting](#troubleshooting)

---

## Tổng quan

### Mục tiêu
- Phân mảnh dữ liệu hợp lý giữa 2 cơ sở (CS1, CS2)
- Đảm bảo tính nhất quán dữ liệu
- Tối ưu hiệu năng truy vấn
- Hỗ trợ failover và disaster recovery

### Kiến trúc phân mảnh

```
┌─────────────────────────────────────────────────────────────┐
│                    SERVER 3 (TRA CỨU)                       │
│  - Linked Servers đến CS1, CS2                              │
│  - Views tổng hợp (UNION ALL)                               │
│  - Stored Procedures nghiệp vụ                              │
└────────────────┬─────────────────┬──────────────────────────┘
                 │                 │
        ┌────────┴────────┐   ┌────┴────────┐
        │   SERVER 1      │   │  SERVER 2   │
        │   (CS1 - HN)    │   │  (CS2 - HCM)│
        └─────────────────┘   └─────────────┘

Phân mảnh ngang:           Phân mảnh dẫn xuất:
- KHOA (theo MACS)         - LOP (theo KHOA)
- BODE (theo MAGV)         - SINHVIEN (theo LOP)
                           - GIAOVIEN (theo KHOA)
                           - BANGDIEM (theo SINHVIEN)

Replicated (không phân mảnh):
- COSO (2 bản giống nhau)
- MONHOC (5 môn giống nhau)
```

---

## Phân mảnh dữ liệu

### 1. Phân mảnh ngang (Horizontal Fragmentation)

Chia dữ liệu theo **hàng** (rows) dựa trên điều kiện.

#### Bảng KHOA

**Công thức phân mảnh:**
```
KHOA_CS1 = σ(MACS='CS1')(KHOA)
KHOA_CS2 = σ(MACS='CS2')(KHOA)
```

**Ý nghĩa:**
- Server 1 chỉ chứa khoa của cơ sở 1 (Hà Nội)
- Server 2 chỉ chứa khoa của cơ sở 2 (TP.HCM)

**Kiểm tra:**
```sql
-- Trên Server 1
SELECT * FROM KHOA WHERE MACS = 'CS1';
-- Kết quả: 3 khoa (KHMT, CNTT, HTTT)

-- Trên Server 2
SELECT * FROM KHOA WHERE MACS = 'CS2';
-- Kết quả: 3 khoa (DTVT, KT, QTKD)
```

**Đặc điểm:**
- ✅ Hoàn toàn phân tách (disjoint)
- ✅ Đầy đủ (completeness): KHOA = KHOA_CS1 ∪ KHOA_CS2
- ✅ Không trùng lặp: KHOA_CS1 ∩ KHOA_CS2 = ∅

---

### 2. Phân mảnh dẫn xuất (Derived Fragmentation)

Phân mảnh dựa trên bảng khác thông qua **foreign key**.

#### Bảng LOP (dẫn xuất từ KHOA)

**Công thức:**
```
LOP_CS1 = LOP ⋈ KHOA_CS1
LOP_CS2 = LOP ⋈ KHOA_CS2
```

**SQL thực thi:**
```sql
-- LOP_CS1 (trên Server 1)
SELECT l.*
FROM LOP l
JOIN KHOA k ON l.MAKH = k.MAKH
WHERE k.MACS = 'CS1';

-- LOP_CS2 (trên Server 2)
SELECT l.*
FROM LOP l
JOIN KHOA k ON l.MAKH = k.MAKH
WHERE k.MACS = 'CS2';
```

**Lý do:**
- Lớp học thuộc về khoa
- Khoa đã phân mảnh theo cơ sở
- ⟹ Lớp cũng phân mảnh theo cơ sở

---

#### Bảng SINHVIEN (dẫn xuất từ LOP)

**Công thức:**
```
SINHVIEN_CS1 = SINHVIEN ⋈ LOP_CS1
SINHVIEN_CS2 = SINHVIEN ⋈ LOP_CS2
```

**SQL thực thi:**
```sql
-- SINHVIEN_CS1 (trên Server 1)
SELECT sv.*
FROM SINHVIEN sv
JOIN LOP l ON sv.MALOP = l.MALOP
JOIN KHOA k ON l.MAKH = k.MAKH
WHERE k.MACS = 'CS1';
```

**Chuỗi dẫn xuất:**
```
KHOA → LOP → SINHVIEN → BANGDIEM
  ↓
GIAOVIEN → BODE
  ↓
GIAOVIEN_DANGKY
```

---

### 3. Replication (Sao chép toàn bộ)

Các bảng nhỏ, ít thay đổi, được sử dụng bởi cả 2 cơ sở.

#### Bảng COSO

**Đặc điểm:**
- Chỉ có 2 bản ghi (CS1, CS2)
- Không thay đổi thường xuyên
- Cần thiết cho cả 2 server

**Cách triển khai:**
```sql
-- Chèn giống nhau trên cả 2 servers
-- Server 1:
INSERT INTO COSO VALUES (N'CS1', N'Cơ sở 1 - Hà Nội', N'...');
INSERT INTO COSO VALUES (N'CS2', N'Cơ sở 2 - TP.HCM', N'...');

-- Server 2: (giống hệt)
INSERT INTO COSO VALUES (N'CS1', N'Cơ sở 1 - Hà Nội', N'...');
INSERT INTO COSO VALUES (N'CS2', N'Cơ sở 2 - TP.HCM', N'...');
```

#### Bảng MONHOC

**Lý do replicate:**
- Môn học dùng chung toàn hệ thống
- Ít thay đổi (5 môn cố định)
- Tránh join qua linked server khi query

**Ưu điểm:**
- ✅ Truy vấn nhanh (local data)
- ✅ Hoạt động khi mất kết nối
- ✅ Giảm tải network

**Nhược điểm:**
- ❌ Cần đồng bộ khi có thay đổi
- ❌ Tốn dung lượng (nhưng không đáng kể)

---

## Replication trong SQL Server

### Các loại Replication

#### 1. Snapshot Replication
- Sao chép toàn bộ dữ liệu tại 1 thời điểm
- Phù hợp: Dữ liệu ít thay đổi (COSO, MONHOC)

#### 2. Transactional Replication
- Sao chép từng transaction
- Phù hợp: Dữ liệu thay đổi thường xuyên, cần đồng bộ real-time
- **Khuyến nghị cho hệ thống này**

#### 3. Merge Replication
- Cho phép update ở cả Publisher và Subscriber
- Tự động xử lý conflict
- Phức tạp nhưng linh hoạt

---

### Kiến trúc Replication cho hệ thống

```
┌─────────────────────────────────────────┐
│         SERVER 1 (Publisher)            │
│  Database: TN_CSDLPT_CS1                │
│  Tables: COSO, MONHOC (publish)         │
└────────────────┬────────────────────────┘
                 │
                 │ (Distributor Agent)
                 │
                 ▼
┌─────────────────────────────────────────┐
│         SERVER 2 (Subscriber)           │
│  Database: TN_CSDLPT_CS2                │
│  Tables: COSO, MONHOC (subscribe)       │
└─────────────────────────────────────────┘

Và ngược lại (Bidirectional Replication):

SERVER 2 publish → SERVER 1 subscribe
```

---

## Cấu hình Replication

### Bước 1: Chuẩn bị môi trường

#### Trên Server 1 (Ubuntu - Publisher)

```bash
# 1. Bật SQL Server Agent
sudo systemctl start mssql-server-agent
sudo systemctl enable mssql-server-agent

# 2. Kiểm tra
sudo systemctl status mssql-server-agent
```

**Cấu hình SQL Server:**
```sql
-- Bật remote connection
USE master;
EXEC sp_configure 'remote access', 1;
RECONFIGURE;

-- Bật Distributor
EXEC sp_adddistributor 
    @distributor = N'localhost',
    @password = N'StrongPassword123!';
GO

-- Tạo Distribution Database
EXEC sp_adddistributiondb 
    @database = N'distribution',
    @data_folder = N'/var/opt/mssql/data',
    @log_folder = N'/var/opt/mssql/data';
GO

-- Đăng ký Publisher
EXEC sp_adddistpublisher 
    @publisher = N'localhost',
    @distribution_db = N'distribution',
    @working_directory = N'/var/opt/mssql/ReplData';
GO
```

---

#### Trên Server 2 (Windows - Subscriber)

**Sử dụng SSMS GUI:**

1. **Object Explorer** → **Replication** → **Local Subscriptions** → Right-click → **New Subscriptions**

2. **Hoặc dùng T-SQL:**
```sql
-- Đăng ký làm subscriber
USE master;
EXEC sp_addsubscriber 
    @subscriber = N'<IP_Server1>',
    @type = 0;
GO
```

---

### Bước 2: Tạo Publication (Server 1)

#### Sử dụng T-SQL

```sql
USE TN_CSDLPT_CS1;
GO

-- Bật replication cho database
EXEC sp_replicationdboption 
    @dbname = N'TN_CSDLPT_CS1',
    @optname = N'publish',
    @value = N'true';
GO

-- Tạo publication
EXEC sp_addpublication 
    @publication = N'PUB_MASTER_TABLES',
    @description = N'Publication for COSO and MONHOC tables',
    @sync_method = N'concurrent',
    @retention = 0,
    @allow_push = N'true',
    @allow_pull = N'true',
    @allow_anonymous = N'false',
    @enabled_for_internet = N'false',
    @snapshot_in_defaultfolder = N'true',
    @compress_snapshot = N'false',
    @repl_freq = N'continuous',
    @status = N'active',
    @independent_agent = N'true';
GO

-- Thêm bảng COSO vào publication
EXEC sp_addarticle 
    @publication = N'PUB_MASTER_TABLES',
    @article = N'COSO',
    @source_owner = N'dbo',
    @source_object = N'COSO',
    @type = N'logbased',
    @description = N'',
    @creation_script = NULL,
    @pre_creation_cmd = N'drop',
    @schema_option = 0x000000000803509F,
    @destination_table = N'COSO',
    @destination_owner = N'dbo';
GO

-- Thêm bảng MONHOC vào publication
EXEC sp_addarticle 
    @publication = N'PUB_MASTER_TABLES',
    @article = N'MONHOC',
    @source_owner = N'dbo',
    @source_object = N'MONHOC',
    @type = N'logbased',
    @description = N'',
    @pre_creation_cmd = N'drop',
    @schema_option = 0x000000000803509F,
    @destination_table = N'MONHOC',
    @destination_owner = N'dbo';
GO
```

---

### Bước 3: Tạo Snapshot

```sql
-- Tạo snapshot agent job
EXEC sp_addpublication_snapshot 
    @publication = N'PUB_MASTER_TABLES',
    @frequency_type = 1,  -- Once
    @frequency_interval = 0,
    @frequency_relative_interval = 0,
    @frequency_recurrence_factor = 0,
    @frequency_subday = 0,
    @frequency_subday_interval = 0,
    @active_start_time_of_day = 0,
    @active_end_time_of_day = 235959,
    @snapshot_job_name = N'SNAPSHOT_PUB_MASTER_TABLES';
GO

-- Chạy snapshot ngay
EXEC sp_startpublication_snapshot @publication = N'PUB_MASTER_TABLES';
GO
```

**Kiểm tra snapshot:**
```bash
# Trên Ubuntu
ls -la /var/opt/mssql/ReplData/unc/

# Phải thấy file .sch, .bcp
```

---

### Bước 4: Tạo Subscription (Server 2)

#### Sử dụng SSMS (Đơn giản hơn)

1. **Object Explorer** → Kết nối đến Server 1
2. **Replication** → **Local Publications** → Right-click **PUB_MASTER_TABLES** → **New Subscriptions**
3. **New Subscription Wizard:**
   - **Publication:** PUB_MASTER_TABLES
   - **Subscriber:** <IP_Server2>\SQLEXPRESS
   - **Subscription Database:** TN_CSDLPT_CS2
   - **Distribution Agent Location:** Run at Distributor (push)
   - **Synchronization Schedule:** Continuously
   - **Initialize:** Immediately
4. **Finish**

---

#### Hoặc dùng T-SQL (Server 1)

```sql
-- Thêm subscriber
EXEC sp_addsubscription 
    @publication = N'PUB_MASTER_TABLES',
    @subscriber = N'<IP_Server2>\SQLEXPRESS',
    @destination_db = N'TN_CSDLPT_CS2',
    @subscription_type = N'Push',
    @sync_type = N'automatic',
    @article = N'all',
    @update_mode = N'read only',
    @subscriber_type = 0;
GO

-- Tạo push subscription agent
EXEC sp_addpushsubscription_agent 
    @publication = N'PUB_MASTER_TABLES',
    @subscriber = N'<IP_Server2>\SQLEXPRESS',
    @subscriber_db = N'TN_CSDLPT_CS2',
    @job_login = NULL,
    @job_password = NULL,
    @subscriber_security_mode = 0,
    @subscriber_login = N'sa',
    @subscriber_password = N'<Server2_SA_Password>',
    @frequency_type = 64,  -- Continuously
    @frequency_interval = 1,
    @frequency_relative_interval = 1,
    @frequency_recurrence_factor = 0,
    @frequency_subday = 4,  -- Every 4 hours
    @frequency_subday_interval = 5;
GO
```

---

### Bước 5: Cấu hình Bidirectional (2 chiều)

**Lý do:** Khi admin ở CS2 update MONHOC, cần đồng bộ sang CS1.

#### Trên Server 2: Tạo Publication ngược lại

```sql
USE TN_CSDLPT_CS2;
GO

-- Bật publish
EXEC sp_replicationdboption 
    @dbname = N'TN_CSDLPT_CS2',
    @optname = N'publish',
    @value = N'true';
GO

-- Cấu hình làm distributor
EXEC sp_adddistributor 
    @distributor = N'localhost',
    @password = N'StrongPassword123!';
GO

EXEC sp_adddistributiondb 
    @database = N'distribution';
GO

-- Tạo publication
EXEC sp_addpublication 
    @publication = N'PUB_MASTER_TABLES_CS2',
    @repl_freq = N'continuous',
    @status = N'active';
GO

-- Thêm articles
EXEC sp_addarticle @publication = N'PUB_MASTER_TABLES_CS2', @article = N'COSO', @source_object = N'COSO';
EXEC sp_addarticle @publication = N'PUB_MASTER_TABLES_CS2', @article = N'MONHOC', @source_object = N'MONHOC';
GO

-- Tạo subscription đến Server 1
EXEC sp_addsubscription 
    @publication = N'PUB_MASTER_TABLES_CS2',
    @subscriber = N'<IP_Server1>',
    @destination_db = N'TN_CSDLPT_CS1';
GO
```

---

## Giám sát và bảo trì

### 1. Kiểm tra trạng thái Replication

```sql
-- Xem tất cả publications
SELECT * FROM dbo.syspublications;

-- Xem tất cả subscriptions
SELECT * FROM dbo.syssubscriptions;

-- Xem trạng thái distribution agent
EXEC sp_helpsubscription;

-- Kiểm tra lỗi
SELECT * FROM distribution.dbo.MSrepl_errors
ORDER BY time DESC;
```

---

### 2. Monitor bằng Replication Monitor

**Trên SSMS:**
1. **Object Explorer** → **Replication** → Right-click → **Launch Replication Monitor**
2. Xem:
   - **Performance:** Latency, throughput
   - **Warnings:** Subscription expiring, slow agents
   - **Agents:** Snapshot, Log Reader, Distribution

---

### 3. Kiểm tra đồng bộ

```sql
-- Trên Server 1
SELECT COUNT(*) AS CS1_COSO FROM COSO;
SELECT COUNT(*) AS CS1_MONHOC FROM MONHOC;

-- Trên Server 2
SELECT COUNT(*) AS CS2_COSO FROM COSO;
SELECT COUNT(*) AS CS2_MONHOC FROM MONHOC;

-- So sánh checksum
SELECT CHECKSUM_AGG(CHECKSUM(*)) FROM COSO;
-- Kết quả phải giống nhau trên cả 2 servers
```

---

### 4. Reinitialize Subscription (nếu bị lỗi)

```sql
-- Trên Publisher (Server 1)
EXEC sp_reinitsubscription 
    @publication = N'PUB_MASTER_TABLES',
    @subscriber = N'<IP_Server2>\SQLEXPRESS',
    @destination_db = N'TN_CSDLPT_CS2';
GO

-- Chạy lại snapshot
EXEC sp_startpublication_snapshot @publication = N'PUB_MASTER_TABLES';
GO
```

---

## Xử lý xung đột

### Nguyên nhân xung đột

**Trong bidirectional replication:**
- Server 1 update MONHOC: `UPDATE MONHOC SET TENMH = 'ABC' WHERE MAMH = 'MMTCB'`
- Server 2 update cùng lúc: `UPDATE MONHOC SET TENMH = 'XYZ' WHERE MAMH = 'MMTCB'`
- ⟹ **Conflict!**

---

### Chiến lược giải quyết

#### 1. Conflict Resolver (Merge Replication)

```sql
-- Cấu hình conflict resolver
EXEC sp_addmergearticle 
    @publication = N'PUB_MASTER_TABLES',
    @article = N'MONHOC',
    @article_resolver = N'Microsoft SQL Server Additive Conflict Resolver';
GO
```

**Các resolver có sẵn:**
- **Last Write Wins:** Thay đổi sau cùng thắng
- **First Write Wins:** Thay đổi đầu tiên thắng
- **Priority-based:** Theo priority của subscriber
- **Custom Resolver:** Viết logic riêng

---

#### 2. Tránh xung đột (Tốt nhất)

**Phân quyền:**
```sql
-- Admin CS1 chỉ có quyền trên Server 1
-- Admin CS2 chỉ có quyền trên Server 2

-- Không cho phép update COSO, MONHOC trừ admin hệ thống
REVOKE UPDATE ON MONHOC FROM CS1_Admin;
REVOKE UPDATE ON MONHOC FROM CS2_Admin;
```

**Quy trình:**
- Chỉ **1 admin trung tâm** được update COSO, MONHOC
- Update trên **Server 1** (Publisher chính)
- Replication tự động đồng bộ sang Server 2

---

### Xem log xung đột

```sql
-- Xem xung đột trong merge replication
SELECT * FROM MSmerge_conflicts_info;

-- Chi tiết xung đột
SELECT * FROM dbo.conflict_<TableName>;
```

---

## Troubleshooting

### Lỗi: "SQL Server Agent is not running"

**Nguyên nhân:** Replication cần SQL Server Agent để chạy.

**Giải pháp:**
```bash
# Ubuntu
sudo /opt/mssql/bin/mssql-conf set sqlagent.enabled true
sudo systemctl restart mssql-server

# Windows
# Services -> SQL Server Agent -> Start
```

---

### Lỗi: "The subscription could not be found"

**Giải pháp:**
```sql
-- Xóa subscription cũ
EXEC sp_dropsubscription 
    @publication = N'PUB_MASTER_TABLES',
    @subscriber = N'<IP_Server2>',
    @article = N'all';
GO

-- Tạo lại từ bước 4
```

---

### Lỗi: "Snapshot folder is not accessible"

**Nguyên nhân:** Permission hoặc path sai.

**Giải pháp:**
```bash
# Tạo folder và set permission
sudo mkdir -p /var/opt/mssql/ReplData/unc
sudo chown mssql:mssql /var/opt/mssql/ReplData/unc
sudo chmod 755 /var/opt/mssql/ReplData/unc

# Hoặc dùng share folder trên Windows
# \\Server1\ReplData
```

---

### Replication chậm

**Kiểm tra:**
```sql
-- Xem latency
SELECT 
    publication_id,
    publisher_db,
    AVG(DATEDIFF(second, entry_time, GETDATE())) AS avg_latency_seconds
FROM distribution.dbo.MSdistribution_history
GROUP BY publication_id, publisher_db;
```

**Tối ưu:**
```sql
-- Tăng batch size
EXEC sp_changedistributionpublisher 
    @publisher = N'localhost',
    @property = N'heartbeat_interval',
    @value = 60;  -- seconds

-- Tăng commit batch
EXEC sp_changedistributor_property 
    @property = N'HistoryVerboseLevel',
    @value = 1;  -- Giảm logging
```

---

## Best Practices

### 1. Backup trước khi replication
```sql
BACKUP DATABASE TN_CSDLPT_CS1 
TO DISK = '/var/opt/mssql/backup/before_replication.bak'
WITH FORMAT, INIT;
```

### 2. Test trên môi trường dev trước
- Tạo VM test
- Cấu hình replication
- Chạy test 1 tuần
- Giám sát performance

### 3. Giám sát định kỳ
```sql
-- Tạo job kiểm tra latency hàng ngày
CREATE PROCEDURE SP_CHECK_REPLICATION_HEALTH
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM distribution.dbo.MSrepl_errors
        WHERE time > DATEADD(hour, -24, GETDATE())
    )
    BEGIN
        -- Gửi email cảnh báo
        EXEC msdb.dbo.sp_send_dbmail
            @recipients = 'admin@example.com',
            @subject = 'Replication Error Detected',
            @body = 'Check replication errors!';
    END
END;
```

### 4. Document configuration
- Lưu script tạo publication/subscription
- Ghi chú IP, port, password
- Vẽ diagram replication topology

---

## Kết luận

### Checklist hoàn thành

- [ ] SQL Server Agent đã chạy trên cả 2 servers
- [ ] Publication đã tạo trên Server 1
- [ ] Subscription đã tạo và đồng bộ thành công
- [ ] Test insert/update COSO, MONHOC → đồng bộ sang server kia
- [ ] Replication Monitor không có lỗi
- [ ] Latency < 5 giây
- [ ] Backup policy đã cấu hình

### Tài liệu tham khảo

- [SQL Server Replication Documentation](https://docs.microsoft.com/en-us/sql/relational-databases/replication/)
- [Transactional Replication](https://docs.microsoft.com/en-us/sql/relational-databases/replication/transactional/transactional-replication)
- [Replication Monitor](https://docs.microsoft.com/en-us/sql/relational-databases/replication/monitor/monitoring-replication)

---

**Tác giả:** Nhóm 11 - K24DTCN  
**Ngày cập nhật:** Tháng 11, 2025  
**Phiên bản:** 1.0
