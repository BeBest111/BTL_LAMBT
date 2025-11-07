# CÀI ĐẶT SQL SERVER CHO DỰ ÁN

## I. CÀI ĐẶT SQL SERVER TRÊN UBUNTU (MÁY CHỦ - SERVER 3)

### 1. Cài đặt SQL Server 2019 trên Ubuntu

```bash
# Import the public repository GPG keys
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | sudo apt-key add -

# Add repository
sudo add-apt-repository "$(wget -qO- https://packages.microsoft.com/config/ubuntu/20.04/mssql-server-2019.list)"

# Install SQL Server
sudo apt-get update
sudo apt-get install -y mssql-server

# Configure SQL Server
sudo /opt/mssql/bin/mssql-conf setup
# Chọn: 2) Developer (free, no production use rights)
# Nhập password cho SA: YourStrong@Passw0rd

# Verify service
systemctl status mssql-server

# Install SQL Server command-line tools
curl https://packages.microsoft.com/keys/microsoft.asc | sudo apt-key add -
curl https://packages.microsoft.com/config/ubuntu/20.04/prod.list | sudo tee /etc/apt/sources.list.d/msprod.list
sudo apt-get update 
sudo apt-get install mssql-tools unixodbc-dev

# Add to PATH
echo 'export PATH="$PATH:/opt/mssql-tools/bin"' >> ~/.bashrc
source ~/.bashrc
```

### 2. Cấu hình Firewall trên Ubuntu

```bash
# Mở port 1433
sudo ufw allow 1433/tcp
sudo ufw reload

# Kiểm tra
sudo ufw status

# Cho phép kết nối từ xa trong SQL Server
sudo /opt/mssql/bin/mssql-conf set network.tcpport 1433
sudo systemctl restart mssql-server
```

### 3. Kết nối và tạo database

```bash
# Kết nối với sqlcmd
sqlcmd -S localhost -U SA -P 'YourStrong@Passw0rd'

# Hoặc sử dụng Azure Data Studio (GUI)
# Download: https://docs.microsoft.com/en-us/sql/azure-data-studio/download-azure-data-studio
```

### 4. Tạo database ban đầu

```sql
CREATE DATABASE TN_CSDLPT;
GO

USE TN_CSDLPT;
GO

-- Chạy script TN_CSDLPT.sql để tạo các bảng
```

## II. CÀI ĐẶT SQL SERVER TRÊN WINDOWS (3 THÀNH VIÊN)

### 1. Download SQL Server 2019

- Truy cập: https://www.microsoft.com/en-us/sql-server/sql-server-downloads
- Chọn: **Developer Edition** (miễn phí)
- Download file ISO

### 2. Cài đặt SQL Server

**Bước 1**: Chạy setup.exe từ file ISO
- Chọn: **Installation** → **New SQL Server stand-alone installation**

**Bước 2**: Product Key
- Chọn: **Developer** → Next

**Bước 3**: License Terms
- Accept → Next

**Bước 4**: Feature Selection
- Chọn:
  - [x] Database Engine Services
  - [x] Full-Text and Semantic Extractions for Search
  - [x] Replication
- Next

**Bước 5**: Instance Configuration
- **Named instance**: SQLSERVER2019
- Instance ID: SQLSERVER2019
- Next

**Bước 6**: Server Configuration
- Để mặc định
- Next

**Bước 7**: Database Engine Configuration
- **Authentication Mode**: Mixed Mode
- **SA password**: YourStrong@Passw0rd
- Click "Add Current User"
- Next → Install

### 3. Cài đặt SQL Server Management Studio (SSMS)

```
Download: https://docs.microsoft.com/en-us/sql/ssms/download-sql-server-management-studio-ssms
```

- Chạy file SSMS-Setup-ENU.exe
- Install
- Restart sau khi cài xong

### 4. Cấu hình SQL Server

**4.1. Enable TCP/IP:**

1. Mở **SQL Server Configuration Manager**
2. **SQL Server Network Configuration** → **Protocols for SQLSERVER2019**
3. Right-click **TCP/IP** → **Enable**
4. Right-click **TCP/IP** → **Properties**
5. Tab **IP Addresses**:
   - Scroll xuống **IPALL**
   - **TCP Port**: 1433
6. Restart **SQL Server** service

**4.2. Cấu hình Firewall:**

```powershell
# Mở PowerShell với quyền Admin
# Mở port 1433
New-NetFirewallRule -DisplayName "SQL Server" -Direction Inbound -Protocol TCP -LocalPort 1433 -Action Allow

# Hoặc thủ công:
# Windows Defender Firewall → Advanced Settings → Inbound Rules → New Rule
# - Port → TCP → 1433 → Allow → OK
```

**4.3. Enable Remote Connections:**

1. Mở SSMS, connect vào server
2. Right-click server name → **Properties**
3. **Connections** page:
   - Check: **Allow remote connections to this server**
4. **Security** page:
   - **Server authentication**: SQL Server and Windows Authentication mode
5. OK → Restart SQL Server

### 5. Test kết nối

```sql
-- Trên SSMS
-- Server name: localhost\SQLSERVER2019
-- Authentication: SQL Server Authentication
-- Login: sa
-- Password: YourStrong@Passw0rd
```

## III. THIẾT LẬP VPN (KẾT NỐI 4 MÁY)

### 1. Cài đặt Radmin VPN (KHUYẾN NGHỊ)

**Trên cả 4 máy:**

1. Download: https://www.radmin-vpn.com/
2. Install Radmin VPN
3. Máy chủ (Ubuntu): 
   - Create Network
   - Network name: **CSDLPT_NHOM11**
   - Password: **nhom11@2025**
4. 3 máy còn lại:
   - Join Network
   - Nhập network name và password

**Lấy IP của từng máy trong VPN:**
- Máy 1 (Ubuntu - Server 3): 26.x.x.x (ví dụ: 26.10.20.1)
- Máy 2 (Windows - Server 1): 26.x.x.x (ví dụ: 26.10.20.2)
- Máy 3 (Windows - Server 2): 26.x.x.x (ví dụ: 26.10.20.3)
- Máy 4 (Windows - Client): 26.x.x.x (ví dụ: 26.10.20.4)

### 2. Hoặc sử dụng Hamachi

1. Download: https://vpn.net/
2. Tạo network trên 1 máy
3. Join network từ 3 máy khác

### 3. Test kết nối giữa các máy

**Từ Ubuntu:**
```bash
# Ping đến Windows machines
ping 26.10.20.2
ping 26.10.20.3
ping 26.10.20.4

# Test SQL Server connection
sqlcmd -S 26.10.20.2,1433 -U sa -P 'YourStrong@Passw0rd' -Q "SELECT @@VERSION"
```

**Từ Windows:**
```powershell
# Ping đến Ubuntu
ping 26.10.20.1

# Test SQL connection trong SSMS
# Server: 26.10.20.1,1433
# Login: sa
# Password: YourStrong@Passw0rd
```

## IV. TẠO DATABASE TRÊN CÁC SERVER

### Server 1 (CS1) - Windows

```sql
-- Connect đến Server 1
-- Tạo database
CREATE DATABASE TN_CSDLPT_CS1;
GO

USE TN_CSDLPT_CS1;
GO

-- Import schema từ TN_CSDLPT.sql
-- (chỉ tạo bảng, chưa insert dữ liệu)
```

### Server 2 (CS2) - Windows

```sql
-- Connect đến Server 2
CREATE DATABASE TN_CSDLPT_CS2;
GO

USE TN_CSDLPT_CS2;
GO

-- Import schema từ TN_CSDLPT.sql
```

### Server 3 (Tra cứu) - Ubuntu

```sql
-- Connect đến Server 3
CREATE DATABASE TN_CSDLPT_TRACUU;
GO

USE TN_CSDLPT_TRACUU;
GO

-- Import schema và TOÀN BỘ dữ liệu từ TN_CSDLPT.sql
```

## V. THIẾT LẬP LINKED SERVER

### Trên Server 3 (Ubuntu) - Kết nối đến Server 1 và 2

```sql
-- Linked Server đến Server 1 (CS1)
EXEC sp_addlinkedserver 
    @server = 'SERVER1_CS1',
    @srvproduct = '',
    @provider = 'SQLNCLI',
    @datasrc = '26.10.20.2,1433';

EXEC sp_addlinkedsrvlogin 
    @rmtsrvname = 'SERVER1_CS1',
    @useself = 'FALSE',
    @locallogin = NULL,
    @rmtuser = 'sa',
    @rmtpassword = 'YourStrong@Passw0rd';

-- Linked Server đến Server 2 (CS2)
EXEC sp_addlinkedserver 
    @server = 'SERVER2_CS2',
    @srvproduct = '',
    @provider = 'SQLNCLI',
    @datasrc = '26.10.20.3,1433';

EXEC sp_addlinkedsrvlogin 
    @rmtsrvname = 'SERVER2_CS2',
    @useself = 'FALSE',
    @locallogin = NULL,
    @rmtuser = 'sa',
    @rmtpassword = 'YourStrong@Passw0rd';

-- Test Linked Server
SELECT * FROM SERVER1_CS1.TN_CSDLPT_CS1.dbo.COSO;
SELECT * FROM SERVER2_CS2.TN_CSDLPT_CS2.dbo.COSO;
```

### Trên Server 1 và 2 - Kết nối đến Server 3

```sql
-- Trên Server 1: Linked đến Server 3
EXEC sp_addlinkedserver 
    @server = 'SERVER3_TRACUU',
    @srvproduct = '',
    @provider = 'SQLNCLI',
    @datasrc = '26.10.20.1,1433';

EXEC sp_addlinkedsrvlogin 
    @rmtsrvname = 'SERVER3_TRACUU',
    @useself = 'FALSE',
    @locallogin = NULL,
    @rmtuser = 'sa',
    @rmtpassword = 'YourStrong@Passw0rd';

-- Tương tự cho Server 2
```

## VI. TROUBLESHOOTING

### Lỗi: Cannot connect to server

**Kiểm tra:**
1. SQL Server service đang chạy
2. Port 1433 đã mở
3. VPN đã kết nối
4. Ping được địa chỉ IP

```bash
# Ubuntu
systemctl status mssql-server
sudo netstat -tulpn | grep 1433

# Windows
# Services.msc → SQL Server (SQLSERVER2019) → Running
netstat -an | findstr 1433
```

### Lỗi: Login failed for user 'sa'

```sql
-- Enable sa account
ALTER LOGIN sa ENABLE;
GO

ALTER LOGIN sa WITH PASSWORD = 'YourStrong@Passw0rd';
GO
```

### Lỗi: Linked Server không kết nối được

```sql
-- Test RPC
EXEC sp_serveroption @server='SERVER1_CS1', @optname='rpc', @optvalue='true';
EXEC sp_serveroption @server='SERVER1_CS1', @optname='rpc out', @optvalue='true';

-- Test connection
SELECT * FROM OPENQUERY(SERVER1_CS1, 'SELECT 1');
```

## VII. CHECKLIST SAU KHI CÀI ĐẶT

- [ ] SQL Server đã cài trên cả 4 máy
- [ ] SSMS/Azure Data Studio đã cài và kết nối được
- [ ] Port 1433 đã mở trên Firewall
- [ ] VPN đã kết nối 4 máy
- [ ] Ping được giữa các máy
- [ ] Database đã tạo trên 3 server
- [ ] Linked Server đã thiết lập và test OK
- [ ] Remote connection đã enable
- [ ] Mixed authentication mode đã enable

---

**Lưu ý quan trọng:**
- Thay đổi IP `26.10.20.x` thành IP thực tế trong VPN
- Đổi password `YourStrong@Passw0rd` thành password mạnh hơn
- Backup database thường xuyên trong quá trình phát triển
