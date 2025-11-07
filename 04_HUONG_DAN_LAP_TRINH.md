# HƯỚNG DẪN LẬP TRÌNH ỨNG DỤNG C#

## Mục lục
1. [Tổng quan](#tổng-quan)
2. [Chuẩn bị môi trường](#chuẩn-bị-môi-trường)
3. [Kiến trúc ứng dụng](#kiến-trúc-ứng-dụng)
4. [Kết nối Distributed Database](#kết-nối-distributed-database)
5. [Triển khai các chức năng](#triển-khai-các-chức-năng)
6. [Distributed Transaction](#distributed-transaction)
7. [Xử lý lỗi và bảo mật](#xử-lý-lỗi-và-bảo-mật)
8. [Testing và Debugging](#testing-và-debugging)

---

## Tổng quan

### Công nghệ sử dụng
- **Platform:** .NET Framework 4.8 hoặc .NET 6/7
- **UI Framework:** Windows Forms (WinForms)
- **Database:** SQL Server 2019 (Distributed)
- **ORM:** ADO.NET (không dùng Entity Framework để có control tốt hơn)
- **Reporting:** Crystal Reports hoặc ReportViewer

### Yêu cầu chức năng (11 chức năng)

| STT | Chức năng | Quyền sử dụng | Độ ưu tiên |
|-----|-----------|---------------|------------|
| 1 | Đăng nhập | Tất cả | Cao |
| 2 | Quản lý môn học | Trưởng, Cơ sở | Cao |
| 3 | Quản lý lớp | Trưởng, Cơ sở | Cao |
| 4 | Quản lý giảng viên | Trưởng, Cơ sở | Cao |
| 5 | Quản lý sinh viên | Trưởng, Cơ sở | Cao |
| 6 | Nhập đề thi | Giảng viên | Cao |
| 7 | Đăng ký thi | Giảng viên | Cao |
| 8 | Thi trắc nghiệm | Sinh viên | Cao |
| 9 | Xem bảng điểm | Sinh viên | Trung bình |
| 10 | Báo cáo điểm môn học | Trưởng, Cơ sở | Trung bình |
| 11 | Báo cáo điểm lớp | Trưởng, Cơ sở | Trung bình |

---

## Chuẩn bị môi trường

### 1. Cài đặt Visual Studio

**Tải về:**
- Visual Studio 2022 Community (Miễn phí)
- [https://visualstudio.microsoft.com/downloads/](https://visualstudio.microsoft.com/downloads/)

**Workloads cần thiết:**
- ✅ .NET desktop development
- ✅ Data storage and processing (cho SQL tools)

---

### 2. Tạo project mới

**File → New → Project:**
1. Chọn **Windows Forms App (.NET Framework)** hoặc **Windows Forms App (.NET 6)**
2. **Project name:** `TN_CSDLPT_APP`
3. **Location:** `C:\Projects\TN_CSDLPT_APP`
4. **Framework:** .NET Framework 4.8

**Cấu trúc thư mục:**
```
TN_CSDLPT_APP/
├── Forms/
│   ├── frmLogin.cs
│   ├── frmMain.cs
│   ├── frmMonHoc.cs
│   ├── frmLop.cs
│   ├── frmGiaoVien.cs
│   ├── frmSinhVien.cs
│   ├── frmBoDe.cs
│   ├── frmDangKyThi.cs
│   ├── frmThiTracNghiem.cs
│   ├── frmBangDiem.cs
│   └── frmBaoCao.cs
├── DataAccess/
│   ├── DatabaseHelper.cs
│   ├── ConnectionManager.cs
│   └── DistributedTransactionHelper.cs
├── Models/
│   ├── User.cs
│   ├── MonHoc.cs
│   ├── Lop.cs
│   ├── GiaoVien.cs
│   ├── SinhVien.cs
│   ├── BoDe.cs
│   └── BangDiem.cs
├── Utils/
│   ├── ConfigHelper.cs
│   ├── SecurityHelper.cs
│   └── Logger.cs
└── App.config
```

---

### 3. Cài đặt NuGet Packages

**Tools → NuGet Package Manager → Manage NuGet Packages for Solution:**

```powershell
Install-Package System.Data.SqlClient -Version 4.8.5
Install-Package System.Configuration.ConfigurationManager -Version 7.0.0
Install-Package System.Transactions -Version 4.3.0
```

---

## Kiến trúc ứng dụng

### Layered Architecture

```
┌─────────────────────────────────────────┐
│        Presentation Layer               │
│  (Windows Forms - frmXXX.cs)            │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│        Business Logic Layer             │
│  (Models, Validation, Business Rules)   │
└────────────────┬────────────────────────┘
                 │
┌────────────────▼────────────────────────┐
│        Data Access Layer                │
│  (DatabaseHelper, ConnectionManager)    │
└────────────────┬────────────────────────┘
                 │
    ┌────────────┼────────────┐
    │            │            │
┌───▼───┐   ┌───▼───┐   ┌───▼───┐
│Server1│   │Server2│   │Server3│
│ CS1   │   │ CS2   │   │TraCuu │
└───────┘   └───────┘   └───────┘
```

---

## Kết nối Distributed Database

### 1. Cấu hình App.config

```xml
<?xml version="1.0" encoding="utf-8" ?>
<configuration>
  <appSettings>
    <!-- Cơ sở hiện tại (CS1 hoặc CS2) -->
    <add key="CurrentSite" value="CS1"/>
    
    <!-- Thông tin servers -->
    <add key="Server1_Name" value="CS1"/>
    <add key="Server1_IP" value="192.168.1.100"/>
    <add key="Server1_Instance" value="SQLEXPRESS"/>
    <add key="Server1_Database" value="TN_CSDLPT_CS1"/>
    
    <add key="Server2_Name" value="CS2"/>
    <add key="Server2_IP" value="192.168.1.101"/>
    <add key="Server2_Instance" value="SQLEXPRESS"/>
    <add key="Server2_Database" value="TN_CSDLPT_CS2"/>
    
    <add key="Server3_IP" value="192.168.1.102"/>
    <add key="Server3_Instance" value="SQLEXPRESS"/>
    <add key="Server3_Database" value="TN_CSDLPT_TRACUU"/>
    
    <!-- Authentication -->
    <add key="UseWindowsAuth" value="false"/>
    <add key="SqlUsername" value="sa"/>
    <add key="SqlPassword" value="YourStrongPassword123!"/>
    
    <!-- Connection settings -->
    <add key="ConnectionTimeout" value="30"/>
    <add key="CommandTimeout" value="60"/>
  </appSettings>
  
  <connectionStrings>
    <add name="Server1" 
         connectionString="Data Source={IP}\{Instance};Initial Catalog={Database};User ID={User};Password={Pass};Connection Timeout={Timeout}"/>
    <add name="Server2" 
         connectionString="Data Source={IP}\{Instance};Initial Catalog={Database};User ID={User};Password={Pass};Connection Timeout={Timeout}"/>
    <add name="Server3" 
         connectionString="Data Source={IP}\{Instance};Initial Catalog={Database};User ID={User};Password={Pass};Connection Timeout={Timeout}"/>
  </connectionStrings>
</configuration>
```

---

### 2. ConnectionManager.cs

```csharp
using System;
using System.Configuration;
using System.Data.SqlClient;

namespace TN_CSDLPT_APP.DataAccess
{
    public class ConnectionManager
    {
        private static ConnectionManager _instance;
        private static readonly object _lock = new object();
        
        // Connection strings
        private string _server1ConnStr;
        private string _server2ConnStr;
        private string _server3ConnStr;
        private string _currentSite;
        
        private ConnectionManager()
        {
            LoadConfiguration();
        }
        
        public static ConnectionManager Instance
        {
            get
            {
                if (_instance == null)
                {
                    lock (_lock)
                    {
                        if (_instance == null)
                        {
                            _instance = new ConnectionManager();
                        }
                    }
                }
                return _instance;
            }
        }
        
        private void LoadConfiguration()
        {
            try
            {
                _currentSite = ConfigurationManager.AppSettings["CurrentSite"];
                
                // Build connection string for Server 1
                _server1ConnStr = BuildConnectionString(
                    ConfigurationManager.AppSettings["Server1_IP"],
                    ConfigurationManager.AppSettings["Server1_Instance"],
                    ConfigurationManager.AppSettings["Server1_Database"]
                );
                
                // Build connection string for Server 2
                _server2ConnStr = BuildConnectionString(
                    ConfigurationManager.AppSettings["Server2_IP"],
                    ConfigurationManager.AppSettings["Server2_Instance"],
                    ConfigurationManager.AppSettings["Server2_Database"]
                );
                
                // Build connection string for Server 3 (Tra cứu)
                _server3ConnStr = BuildConnectionString(
                    ConfigurationManager.AppSettings["Server3_IP"],
                    ConfigurationManager.AppSettings["Server3_Instance"],
                    ConfigurationManager.AppSettings["Server3_Database"]
                );
            }
            catch (Exception ex)
            {
                throw new Exception("Lỗi khi load cấu hình: " + ex.Message);
            }
        }
        
        private string BuildConnectionString(string ip, string instance, string database)
        {
            string dataSource = string.IsNullOrEmpty(instance) ? ip : $"{ip}\\{instance}";
            
            SqlConnectionStringBuilder builder = new SqlConnectionStringBuilder
            {
                DataSource = dataSource,
                InitialCatalog = database,
                ConnectTimeout = int.Parse(ConfigurationManager.AppSettings["ConnectionTimeout"] ?? "30")
            };
            
            bool useWindowsAuth = bool.Parse(ConfigurationManager.AppSettings["UseWindowsAuth"] ?? "false");
            
            if (useWindowsAuth)
            {
                builder.IntegratedSecurity = true;
            }
            else
            {
                builder.UserID = ConfigurationManager.AppSettings["SqlUsername"];
                builder.Password = ConfigurationManager.AppSettings["SqlPassword"];
            }
            
            return builder.ConnectionString;
        }
        
        /// <summary>
        /// Lấy connection đến server hiện tại (CS1 hoặc CS2)
        /// </summary>
        public SqlConnection GetCurrentConnection()
        {
            string connStr = _currentSite == "CS1" ? _server1ConnStr : _server2ConnStr;
            return new SqlConnection(connStr);
        }
        
        /// <summary>
        /// Lấy connection đến Server 1 (CS1)
        /// </summary>
        public SqlConnection GetServer1Connection()
        {
            return new SqlConnection(_server1ConnStr);
        }
        
        /// <summary>
        /// Lấy connection đến Server 2 (CS2)
        /// </summary>
        public SqlConnection GetServer2Connection()
        {
            return new SqlConnection(_server2ConnStr);
        }
        
        /// <summary>
        /// Lấy connection đến Server 3 (Tra cứu)
        /// </summary>
        public SqlConnection GetServer3Connection()
        {
            return new SqlConnection(_server3ConnStr);
        }
        
        /// <summary>
        /// Lấy cơ sở hiện tại
        /// </summary>
        public string CurrentSite => _currentSite;
        
        /// <summary>
        /// Test kết nối đến tất cả servers
        /// </summary>
        public bool TestAllConnections(out string message)
        {
            message = string.Empty;
            
            try
            {
                // Test Server 1
                using (var conn = GetServer1Connection())
                {
                    conn.Open();
                    message += "✓ Server 1 (CS1): OK\n";
                }
                
                // Test Server 2
                using (var conn = GetServer2Connection())
                {
                    conn.Open();
                    message += "✓ Server 2 (CS2): OK\n";
                }
                
                // Test Server 3
                using (var conn = GetServer3Connection())
                {
                    conn.Open();
                    message += "✓ Server 3 (Tra cứu): OK\n";
                }
                
                return true;
            }
            catch (Exception ex)
            {
                message += "✗ Lỗi kết nối: " + ex.Message;
                return false;
            }
        }
    }
}
```

---

### 3. DatabaseHelper.cs

```csharp
using System;
using System.Data;
using System.Data.SqlClient;

namespace TN_CSDLPT_APP.DataAccess
{
    public class DatabaseHelper
    {
        /// <summary>
        /// Execute SELECT query và trả về DataTable
        /// </summary>
        public static DataTable ExecuteQuery(SqlConnection connection, string query, SqlParameter[] parameters = null)
        {
            DataTable dataTable = new DataTable();
            
            try
            {
                using (SqlCommand cmd = new SqlCommand(query, connection))
                {
                    cmd.CommandTimeout = int.Parse(ConfigurationManager.AppSettings["CommandTimeout"] ?? "60");
                    
                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    
                    if (connection.State != ConnectionState.Open)
                        connection.Open();
                    
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        adapter.Fill(dataTable);
                    }
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Lỗi khi thực thi query: " + ex.Message);
            }
            
            return dataTable;
        }
        
        /// <summary>
        /// Execute INSERT, UPDATE, DELETE và trả về số dòng bị ảnh hưởng
        /// </summary>
        public static int ExecuteNonQuery(SqlConnection connection, string query, SqlParameter[] parameters = null)
        {
            int rowsAffected = 0;
            
            try
            {
                using (SqlCommand cmd = new SqlCommand(query, connection))
                {
                    cmd.CommandTimeout = int.Parse(ConfigurationManager.AppSettings["CommandTimeout"] ?? "60");
                    
                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    
                    if (connection.State != ConnectionState.Open)
                        connection.Open();
                    
                    rowsAffected = cmd.ExecuteNonQuery();
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Lỗi khi thực thi non-query: " + ex.Message);
            }
            
            return rowsAffected;
        }
        
        /// <summary>
        /// Execute scalar query (SELECT COUNT, SELECT TOP 1, etc.)
        /// </summary>
        public static object ExecuteScalar(SqlConnection connection, string query, SqlParameter[] parameters = null)
        {
            object result = null;
            
            try
            {
                using (SqlCommand cmd = new SqlCommand(query, connection))
                {
                    cmd.CommandTimeout = int.Parse(ConfigurationManager.AppSettings["CommandTimeout"] ?? "60");
                    
                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    
                    if (connection.State != ConnectionState.Open)
                        connection.Open();
                    
                    result = cmd.ExecuteScalar();
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Lỗi khi thực thi scalar: " + ex.Message);
            }
            
            return result;
        }
        
        /// <summary>
        /// Execute Stored Procedure
        /// </summary>
        public static DataTable ExecuteStoredProcedure(SqlConnection connection, string procedureName, SqlParameter[] parameters = null)
        {
            DataTable dataTable = new DataTable();
            
            try
            {
                using (SqlCommand cmd = new SqlCommand(procedureName, connection))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = int.Parse(ConfigurationManager.AppSettings["CommandTimeout"] ?? "60");
                    
                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    
                    if (connection.State != ConnectionState.Open)
                        connection.Open();
                    
                    using (SqlDataAdapter adapter = new SqlDataAdapter(cmd))
                    {
                        adapter.Fill(dataTable);
                    }
                }
            }
            catch (Exception ex)
            {
                throw new Exception($"Lỗi khi thực thi SP '{procedureName}': " + ex.Message);
            }
            
            return dataTable;
        }
        
        /// <summary>
        /// Execute Stored Procedure (non-query)
        /// </summary>
        public static int ExecuteStoredProcedureNonQuery(SqlConnection connection, string procedureName, SqlParameter[] parameters = null)
        {
            int rowsAffected = 0;
            
            try
            {
                using (SqlCommand cmd = new SqlCommand(procedureName, connection))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.CommandTimeout = int.Parse(ConfigurationManager.AppSettings["CommandTimeout"] ?? "60");
                    
                    if (parameters != null)
                    {
                        cmd.Parameters.AddRange(parameters);
                    }
                    
                    if (connection.State != ConnectionState.Open)
                        connection.Open();
                    
                    rowsAffected = cmd.ExecuteNonQuery();
                }
            }
            catch (Exception ex)
            {
                throw new Exception($"Lỗi khi thực thi SP '{procedureName}': " + ex.Message);
            }
            
            return rowsAffected;
        }
    }
}
```

---

## Triển khai các chức năng

### 1. Đăng nhập (frmLogin.cs)

```csharp
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;
using TN_CSDLPT_APP.DataAccess;
using TN_CSDLPT_APP.Models;

namespace TN_CSDLPT_APP.Forms
{
    public partial class frmLogin : Form
    {
        public frmLogin()
        {
            InitializeComponent();
        }
        
        private void btnLogin_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text.Trim();
            
            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                MessageBox.Show("Vui lòng nhập tên đăng nhập và mật khẩu!", "Thông báo", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            
            try
            {
                User user = AuthenticateUser(username, password);
                
                if (user != null)
                {
                    // Lưu thông tin user vào session
                    Program.CurrentUser = user;
                    
                    MessageBox.Show($"Đăng nhập thành công!\nXin chào {user.HoTen}", 
                        "Thành công", MessageBoxButtons.OK, MessageBoxIcon.Information);
                    
                    // Mở form chính
                    this.Hide();
                    frmMain mainForm = new frmMain();
                    mainForm.ShowDialog();
                    this.Close();
                }
                else
                {
                    MessageBox.Show("Tên đăng nhập hoặc mật khẩu không đúng!", 
                        "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Error);
                    txtPassword.Clear();
                    txtUsername.Focus();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi đăng nhập: " + ex.Message, "Lỗi", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private User AuthenticateUser(string username, string password)
        {
            // Kiểm tra trong bảng SINHVIEN
            User user = CheckSinhVien(username, password);
            if (user != null) return user;
            
            // Kiểm tra trong bảng GIAOVIEN
            user = CheckGiaoVien(username, password);
            if (user != null) return user;
            
            // Kiểm tra admin (hardcode hoặc từ bảng riêng)
            user = CheckAdmin(username, password);
            return user;
        }
        
        private User CheckSinhVien(string masv, string password)
        {
            try
            {
                // Query từ Server 3 (view tổng hợp)
                using (SqlConnection conn = ConnectionManager.Instance.GetServer3Connection())
                {
                    string query = @"
                        SELECT sv.MASV, sv.HO, sv.TEN, sv.MALOP, l.TENLOP, k.MACS
                        FROM V_SINHVIEN_ALL sv
                        JOIN V_LOP_ALL l ON sv.MALOP = l.MALOP
                        JOIN V_KHOA_ALL k ON l.MAKH = k.MAKH
                        WHERE sv.MASV = @MASV AND sv.PASSWORD = @PASSWORD";
                    
                    SqlParameter[] parameters = {
                        new SqlParameter("@MASV", masv),
                        new SqlParameter("@PASSWORD", password)
                    };
                    
                    DataTable dt = DatabaseHelper.ExecuteQuery(conn, query, parameters);
                    
                    if (dt.Rows.Count > 0)
                    {
                        DataRow row = dt.Rows[0];
                        return new User
                        {
                            Username = row["MASV"].ToString(),
                            HoTen = row["HO"].ToString().Trim() + " " + row["TEN"].ToString().Trim(),
                            Role = "SINHVIEN",
                            MACS = row["MACS"].ToString(),
                            MALOP = row["MALOP"].ToString()
                        };
                    }
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Lỗi khi kiểm tra sinh viên: " + ex.Message);
            }
            
            return null;
        }
        
        private User CheckGiaoVien(string magv, string password)
        {
            try
            {
                // Giảng viên không có password trong DB mẫu
                // Có thể thêm cột PASSWORD vào bảng GIAOVIEN
                // Hoặc dùng MAGV làm password tạm
                
                using (SqlConnection conn = ConnectionManager.Instance.GetServer3Connection())
                {
                    string query = @"
                        SELECT gv.MAGV, gv.HO, gv.TEN, k.MACS
                        FROM V_GIAOVIEN_ALL gv
                        JOIN V_KHOA_ALL k ON gv.MAKH = k.MAKH
                        WHERE gv.MAGV = @MAGV";
                    
                    SqlParameter[] parameters = {
                        new SqlParameter("@MAGV", magv)
                    };
                    
                    DataTable dt = DatabaseHelper.ExecuteQuery(conn, query, parameters);
                    
                    if (dt.Rows.Count > 0)
                    {
                        DataRow row = dt.Rows[0];
                        
                        // Tạm thời check password = MAGV (cần thay đổi trong production)
                        if (password == magv)
                        {
                            return new User
                            {
                                Username = row["MAGV"].ToString(),
                                HoTen = row["HO"].ToString().Trim() + " " + row["TEN"].ToString().Trim(),
                                Role = "GIANGVIEN",
                                MACS = row["MACS"].ToString()
                            };
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                throw new Exception("Lỗi khi kiểm tra giảng viên: " + ex.Message);
            }
            
            return null;
        }
        
        private User CheckAdmin(string username, string password)
        {
            // Hardcode admin (nên lưu trong database hoặc config file mã hóa)
            if (username == "TRUONG" && password == "truong123")
            {
                return new User
                {
                    Username = "TRUONG",
                    HoTen = "Trưởng phòng đào tạo",
                    Role = "TRUONG",
                    MACS = "ALL"
                };
            }
            
            if (username == "CS1ADMIN" && password == "cs1admin")
            {
                return new User
                {
                    Username = "CS1ADMIN",
                    HoTen = "Quản trị cơ sở 1",
                    Role = "COSO",
                    MACS = "CS1"
                };
            }
            
            if (username == "CS2ADMIN" && password == "cs2admin")
            {
                return new User
                {
                    Username = "CS2ADMIN",
                    HoTen = "Quản trị cơ sở 2",
                    Role = "COSO",
                    MACS = "CS2"
                };
            }
            
            return null;
        }
    }
}
```

**User.cs (Model):**
```csharp
namespace TN_CSDLPT_APP.Models
{
    public class User
    {
        public string Username { get; set; }
        public string HoTen { get; set; }
        public string Role { get; set; }  // TRUONG, COSO, GIANGVIEN, SINHVIEN
        public string MACS { get; set; }   // CS1, CS2, ALL
        public string MALOP { get; set; }  // Chỉ cho sinh viên
        
        public bool IsTruong => Role == "TRUONG";
        public bool IsCoSo => Role == "COSO";
        public bool IsGiangVien => Role == "GIANGVIEN";
        public bool IsSinhVien => Role == "SINHVIEN";
    }
}
```

**Program.cs (Global state):**
```csharp
using System;
using System.Windows.Forms;
using TN_CSDLPT_APP.Models;

namespace TN_CSDLPT_APP
{
    static class Program
    {
        public static User CurrentUser { get; set; }
        
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new Forms.frmLogin());
        }
    }
}
```

---

### 2. Quản lý Môn học (frmMonHoc.cs)

**Form design:**
- DataGridView: dgvMonHoc
- TextBox: txtMAMH, txtTENMH
- Buttons: btnThem, btnSua, btnXoa, btnLamMoi

```csharp
using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;
using TN_CSDLPT_APP.DataAccess;

namespace TN_CSDLPT_APP.Forms
{
    public partial class frmMonHoc : Form
    {
        public frmMonHoc()
        {
            InitializeComponent();
        }
        
        private void frmMonHoc_Load(object sender, EventArgs e)
        {
            LoadData();
            SetPermissions();
        }
        
        private void SetPermissions()
        {
            // Chỉ TRUONG và COSO được thêm/sửa/xóa
            bool canEdit = Program.CurrentUser.IsTruong || Program.CurrentUser.IsCoSo;
            
            btnThem.Enabled = canEdit;
            btnSua.Enabled = canEdit;
            btnXoa.Enabled = canEdit;
            
            txtMAMH.ReadOnly = !canEdit;
            txtTENMH.ReadOnly = !canEdit;
        }
        
        private void LoadData()
        {
            try
            {
                using (SqlConnection conn = ConnectionManager.Instance.GetServer3Connection())
                {
                    string query = "SELECT MAMH, TENMH FROM MONHOC ORDER BY MAMH";
                    DataTable dt = DatabaseHelper.ExecuteQuery(conn, query);
                    dgvMonHoc.DataSource = dt;
                    
                    // Format DataGridView
                    dgvMonHoc.Columns["MAMH"].HeaderText = "Mã môn học";
                    dgvMonHoc.Columns["TENMH"].HeaderText = "Tên môn học";
                    dgvMonHoc.Columns["MAMH"].Width = 100;
                    dgvMonHoc.Columns["TENMH"].AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi load dữ liệu: " + ex.Message, "Lỗi", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void btnThem_Click(object sender, EventArgs e)
        {
            if (!ValidateInput()) return;
            
            try
            {
                // Thêm vào cả 2 servers (replicated table)
                using (SqlConnection conn1 = ConnectionManager.Instance.GetServer1Connection())
                using (SqlConnection conn2 = ConnectionManager.Instance.GetServer2Connection())
                {
                    string query = "INSERT INTO MONHOC (MAMH, TENMH) VALUES (@MAMH, @TENMH)";
                    
                    SqlParameter[] parameters = {
                        new SqlParameter("@MAMH", txtMAMH.Text.Trim()),
                        new SqlParameter("@TENMH", txtTENMH.Text.Trim())
                    };
                    
                    // Insert vào Server 1
                    DatabaseHelper.ExecuteNonQuery(conn1, query, parameters);
                    
                    // Insert vào Server 2
                    DatabaseHelper.ExecuteNonQuery(conn2, query, parameters);
                }
                
                MessageBox.Show("Thêm môn học thành công!", "Thành công", 
                    MessageBoxButtons.OK, MessageBoxIcon.Information);
                
                ClearInputs();
                LoadData();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi thêm: " + ex.Message, "Lỗi", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void btnSua_Click(object sender, EventArgs e)
        {
            if (dgvMonHoc.CurrentRow == null)
            {
                MessageBox.Show("Vui lòng chọn môn học cần sửa!", "Thông báo", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            
            if (!ValidateInput()) return;
            
            try
            {
                string oldMAMH = dgvMonHoc.CurrentRow.Cells["MAMH"].Value.ToString();
                
                // Update trên cả 2 servers
                using (SqlConnection conn1 = ConnectionManager.Instance.GetServer1Connection())
                using (SqlConnection conn2 = ConnectionManager.Instance.GetServer2Connection())
                {
                    string query = "UPDATE MONHOC SET MAMH = @NewMAMH, TENMH = @TENMH WHERE MAMH = @OldMAMH";
                    
                    SqlParameter[] parameters = {
                        new SqlParameter("@NewMAMH", txtMAMH.Text.Trim()),
                        new SqlParameter("@TENMH", txtTENMH.Text.Trim()),
                        new SqlParameter("@OldMAMH", oldMAMH)
                    };
                    
                    DatabaseHelper.ExecuteNonQuery(conn1, query, parameters);
                    DatabaseHelper.ExecuteNonQuery(conn2, query, parameters);
                }
                
                MessageBox.Show("Cập nhật thành công!", "Thành công", 
                    MessageBoxButtons.OK, MessageBoxIcon.Information);
                
                ClearInputs();
                LoadData();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi cập nhật: " + ex.Message, "Lỗi", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
        
        private void btnXoa_Click(object sender, EventArgs e)
        {
            if (dgvMonHoc.CurrentRow == null)
            {
                MessageBox.Show("Vui lòng chọn môn học cần xóa!", "Thông báo", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            
            string mamh = dgvMonHoc.CurrentRow.Cells["MAMH"].Value.ToString();
            
            var result = MessageBox.Show($"Bạn có chắc muốn xóa môn học '{mamh}'?", 
                "Xác nhận", MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            
            if (result == DialogResult.Yes)
            {
                try
                {
                    // Xóa trên cả 2 servers
                    using (SqlConnection conn1 = ConnectionManager.Instance.GetServer1Connection())
                    using (SqlConnection conn2 = ConnectionManager.Instance.GetServer2Connection())
                    {
                        string query = "DELETE FROM MONHOC WHERE MAMH = @MAMH";
                        
                        SqlParameter[] parameters = {
                            new SqlParameter("@MAMH", mamh)
                        };
                        
                        DatabaseHelper.ExecuteNonQuery(conn1, query, parameters);
                        DatabaseHelper.ExecuteNonQuery(conn2, query, parameters);
                    }
                    
                    MessageBox.Show("Xóa thành công!", "Thành công", 
                        MessageBoxButtons.OK, MessageBoxIcon.Information);
                    
                    ClearInputs();
                    LoadData();
                }
                catch (Exception ex)
                {
                    MessageBox.Show("Lỗi khi xóa: " + ex.Message + 
                        "\nLưu ý: Không thể xóa môn học đã có đề thi hoặc bảng điểm!", 
                        "Lỗi", MessageBoxButtons.OK, MessageBoxIcon.Error);
                }
            }
        }
        
        private void dgvMonHoc_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex >= 0)
            {
                DataGridViewRow row = dgvMonHoc.Rows[e.RowIndex];
                txtMAMH.Text = row.Cells["MAMH"].Value.ToString();
                txtTENMH.Text = row.Cells["TENMH"].Value.ToString();
            }
        }
        
        private bool ValidateInput()
        {
            if (string.IsNullOrWhiteSpace(txtMAMH.Text))
            {
                MessageBox.Show("Vui lòng nhập mã môn học!", "Thông báo", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtMAMH.Focus();
                return false;
            }
            
            if (string.IsNullOrWhiteSpace(txtTENMH.Text))
            {
                MessageBox.Show("Vui lòng nhập tên môn học!", "Thông báo", 
                    MessageBoxButtons.OK, MessageBoxIcon.Warning);
                txtTENMH.Focus();
                return false;
            }
            
            return true;
        }
        
        private void ClearInputs()
        {
            txtMAMH.Clear();
            txtTENMH.Clear();
            txtMAMH.Focus();
        }
        
        private void btnLamMoi_Click(object sender, EventArgs e)
        {
            ClearInputs();
            LoadData();
        }
    }
}
```

---

### 3. Thi trắc nghiệm (frmThiTracNghiem.cs)

Đây là chức năng phức tạp nhất, cần:
- Lấy câu hỏi từ SP (70%-30%)
- Hiển thị từng câu với radio buttons
- Timer đếm ngược
- Tự động nộp bài khi hết giờ
- Chấm điểm và lưu kết quả

```csharp
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;
using TN_CSDLPT_APP.DataAccess;
using TN_CSDLPT_APP.Models;

namespace TN_CSDLPT_APP.Forms
{
    public partial class frmThiTracNghiem : Form
    {
        private List<CauHoi> _danhSachCauHoi;
        private int _cauHienTai = 0;
        private int _thoiGianConLai; // seconds
        private string _mamh, _malop;
        private int _lan;
        
        public frmThiTracNghiem(string mamh, string malop, int lan)
        {
            InitializeComponent();
            _mamh = mamh;
            _malop = malop;
            _lan = lan;
        }
        
        private void frmThiTracNghiem_Load(object sender, EventArgs e)
        {
            // Load thông tin kỳ thi
            LoadThongTinThi();
            
            // Load câu hỏi
            LoadCauHoi();
            
            // Hiển thị câu đầu tiên
            if (_danhSachCauHoi.Count > 0)
            {
                HienThiCauHoi(0);
                StartTimer();
            }
        }
        
        private void LoadThongTinThi()
        {
            try
            {
                using (SqlConnection conn = ConnectionManager.Instance.GetServer3Connection())
                {
                    string query = @"
                        SELECT SOCAUTHI, THOIGIAN, TRINHDO
                        FROM V_GIAOVIEN_DANGKY_ALL
                        WHERE MALOP = @MALOP AND MAMH = @MAMH AND LAN = @LAN";
                    
                    SqlParameter[] parameters = {
                        new SqlParameter("@MALOP", _malop),
                        new SqlParameter("@MAMH", _mamh),
                        new SqlParameter("@LAN", _lan)
                    };
                    
                    DataTable dt = DatabaseHelper.ExecuteQuery(conn, query, parameters);
                    
                    if (dt.Rows.Count > 0)
                    {
                        _thoiGianConLai = Convert.ToInt32(dt.Rows[0]["THOIGIAN"]) * 60; // phút -> giây
                        lblThongTin.Text = $"Môn: {_mamh} | Số câu: {dt.Rows[0]["SOCAUTHI"]} | Thời gian: {dt.Rows[0]["THOIGIAN"]} phút";
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi load thông tin thi: " + ex.Message);
            }
        }
        
        private void LoadCauHoi()
        {
            try
            {
                _danhSachCauHoi = new List<CauHoi>();
                
                using (SqlConnection conn = ConnectionManager.Instance.GetServer3Connection())
                {
                    SqlParameter[] parameters = {
                        new SqlParameter("@MALOP", _malop),
                        new SqlParameter("@MAMH", _mamh),
                        new SqlParameter("@TRINHDO", "A"), // Hoặc lấy từ đăng ký
                        new SqlParameter("@SOCAU", 20), // Hoặc lấy từ đăng ký
                        new SqlParameter("@LAN", _lan)
                    };
                    
                    DataTable dt = DatabaseHelper.ExecuteStoredProcedure(conn, "SP_LAY_CAU_HOI_THI", parameters);
                    
                    foreach (DataRow row in dt.Rows)
                    {
                        _danhSachCauHoi.Add(new CauHoi
                        {
                            STT = Convert.ToInt32(row["STT"]),
                            CAUHOI = Convert.ToInt32(row["CAUHOI"]),
                            NOIDUNG = row["NOIDUNG"].ToString(),
                            A = row["A"].ToString(),
                            B = row["B"].ToString(),
                            C = row["C"].ToString(),
                            D = row["D"].ToString(),
                            DapAnChon = null
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi load câu hỏi: " + ex.Message);
            }
        }
        
        private void HienThiCauHoi(int index)
        {
            if (index < 0 || index >= _danhSachCauHoi.Count) return;
            
            _cauHienTai = index;
            CauHoi cau = _danhSachCauHoi[index];
            
            lblSTT.Text = $"Câu {cau.STT}/{_danhSachCauHoi.Count}";
            txtNoiDung.Text = cau.NOIDUNG;
            radioA.Text = "A. " + cau.A;
            radioB.Text = "B. " + cau.B;
            radioC.Text = "C. " + cau.C;
            radioD.Text = "D. " + cau.D;
            
            // Set đáp án đã chọn
            radioA.Checked = cau.DapAnChon == "A";
            radioB.Checked = cau.DapAnChon == "B";
            radioC.Checked = cau.DapAnChon == "C";
            radioD.Checked = cau.DapAnChon == "D";
            
            btnTruoc.Enabled = index > 0;
            btnSau.Enabled = index < _danhSachCauHoi.Count - 1;
        }
        
        private void SaveDapAnHienTai()
        {
            if (radioA.Checked) _danhSachCauHoi[_cauHienTai].DapAnChon = "A";
            else if (radioB.Checked) _danhSachCauHoi[_cauHienTai].DapAnChon = "B";
            else if (radioC.Checked) _danhSachCauHoi[_cauHienTai].DapAnChon = "C";
            else if (radioD.Checked) _danhSachCauHoi[_cauHienTai].DapAnChon = "D";
        }
        
        private void btnTruoc_Click(object sender, EventArgs e)
        {
            SaveDapAnHienTai();
            HienThiCauHoi(_cauHienTai - 1);
        }
        
        private void btnSau_Click(object sender, EventArgs e)
        {
            SaveDapAnHienTai();
            HienThiCauHoi(_cauHienTai + 1);
        }
        
        private void StartTimer()
        {
            timer1.Interval = 1000; // 1 second
            timer1.Tick += Timer_Tick;
            timer1.Start();
        }
        
        private void Timer_Tick(object sender, EventArgs e)
        {
            _thoiGianConLai--;
            
            int phut = _thoiGianConLai / 60;
            int giay = _thoiGianConLai % 60;
            lblTimer.Text = $"⏱ {phut:D2}:{giay:D2}";
            
            if (_thoiGianConLai <= 60)
            {
                lblTimer.ForeColor = Color.Red; // Cảnh báo
            }
            
            if (_thoiGianConLai <= 0)
            {
                timer1.Stop();
                MessageBox.Show("Hết giờ! Bài thi sẽ được nộp tự động.", "Thông báo");
                NopBai();
            }
        }
        
        private void btnNopBai_Click(object sender, EventArgs e)
        {
            SaveDapAnHienTai();
            
            var result = MessageBox.Show("Bạn có chắc muốn nộp bài?", "Xác nhận", 
                MessageBoxButtons.YesNo, MessageBoxIcon.Question);
            
            if (result == DialogResult.Yes)
            {
                NopBai();
            }
        }
        
        private void NopBai()
        {
            try
            {
                timer1.Stop();
                
                // Tạo chuỗi đáp án: "1:A,2:B,3:C,..."
                string dapAnString = string.Join(",", 
                    _danhSachCauHoi.ConvertAll(c => $"{c.CAUHOI}:{c.DapAnChon ?? ""}"));
                
                using (SqlConnection conn = ConnectionManager.Instance.GetServer3Connection())
                {
                    SqlParameter[] parameters = {
                        new SqlParameter("@MASV", Program.CurrentUser.Username),
                        new SqlParameter("@MAMH", _mamh),
                        new SqlParameter("@LAN", _lan),
                        new SqlParameter("@DapAnSinhVien", dapAnString)
                    };
                    
                    DataTable dt = DatabaseHelper.ExecuteStoredProcedure(conn, "SP_NOP_BAI_THI", parameters);
                    
                    if (dt.Rows.Count > 0)
                    {
                        float diem = Convert.ToSingle(dt.Rows[0]["DIEM"]);
                        int soCauDung = Convert.ToInt32(dt.Rows[0]["SOCAU_DUNG"]);
                        int tongSoCau = Convert.ToInt32(dt.Rows[0]["TONGSO_CAU"]);
                        
                        MessageBox.Show($"Nộp bài thành công!\n\n" +
                            $"Số câu đúng: {soCauDung}/{tongSoCau}\n" +
                            $"Điểm: {diem:F1}", 
                            "Kết quả", MessageBoxButtons.OK, MessageBoxIcon.Information);
                        
                        this.Close();
                    }
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Lỗi khi nộp bài: " + ex.Message, "Lỗi", 
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
```

**CauHoi.cs (Model):**
```csharp
namespace TN_CSDLPT_APP.Models
{
    public class CauHoi
    {
        public int STT { get; set; }
        public int CAUHOI { get; set; }
        public string NOIDUNG { get; set; }
        public string A { get; set; }
        public string B { get; set; }
        public string C { get; set; }
        public string D { get; set; }
        public string DapAnChon { get; set; }
    }
}
```

---

## Distributed Transaction

### DistributedTransactionHelper.cs

```csharp
using System;
using System.Data.SqlClient;
using System.Transactions;

namespace TN_CSDLPT_APP.DataAccess
{
    public class DistributedTransactionHelper
    {
        /// <summary>
        /// Thực thi distributed transaction trên nhiều servers
        /// </summary>
        public static bool ExecuteDistributedTransaction(
            Action<SqlConnection> action1,
            Action<SqlConnection> action2,
            out string errorMessage)
        {
            errorMessage = string.Empty;
            
            try
            {
                using (TransactionScope scope = new TransactionScope(
                    TransactionScopeOption.Required,
                    new TransactionOptions
                    {
                        IsolationLevel = IsolationLevel.ReadCommitted,
                        Timeout = TimeSpan.FromMinutes(2)
                    }))
                {
                    // Thực thi action 1 trên Server 1
                    using (SqlConnection conn1 = ConnectionManager.Instance.GetServer1Connection())
                    {
                        conn1.Open();
                        action1(conn1);
                    }
                    
                    // Thực thi action 2 trên Server 2
                    using (SqlConnection conn2 = ConnectionManager.Instance.GetServer2Connection())
                    {
                        conn2.Open();
                        action2(conn2);
                    }
                    
                    // Commit nếu cả 2 thành công
                    scope.Complete();
                }
                
                return true;
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }
        }
    }
}
```

**Sử dụng:**
```csharp
// Thêm môn học vào cả 2 servers trong 1 transaction
bool success = DistributedTransactionHelper.ExecuteDistributedTransaction(
    conn1 => {
        string sql = "INSERT INTO MONHOC VALUES (@MAMH, @TENMH)";
        SqlParameter[] pars = { ... };
        DatabaseHelper.ExecuteNonQuery(conn1, sql, pars);
    },
    conn2 => {
        string sql = "INSERT INTO MONHOC VALUES (@MAMH, @TENMH)";
        SqlParameter[] pars = { ... };
        DatabaseHelper.ExecuteNonQuery(conn2, sql, pars);
    },
    out string error
);

if (!success)
{
    MessageBox.Show("Lỗi: " + error);
}
```

---

## Xử lý lỗi và bảo mật

### SecurityHelper.cs

```csharp
using System;
using System.Security.Cryptography;
using System.Text;

namespace TN_CSDLPT_APP.Utils
{
    public class SecurityHelper
    {
        /// <summary>
        /// Hash password bằng SHA256
        /// </summary>
        public static string HashPassword(string password)
        {
            using (SHA256 sha256 = SHA256.Create())
            {
                byte[] bytes = sha256.ComputeHash(Encoding.UTF8.GetBytes(password));
                StringBuilder builder = new StringBuilder();
                foreach (byte b in bytes)
                {
                    builder.Append(b.ToString("x2"));
                }
                return builder.ToString();
            }
        }
        
        /// <summary>
        /// So sánh password với hash
        /// </summary>
        public static bool VerifyPassword(string password, string hash)
        {
            string passwordHash = HashPassword(password);
            return passwordHash.Equals(hash, StringComparison.OrdinalIgnoreCase);
        }
        
        /// <summary>
        /// Mã hóa connection string
        /// </summary>
        public static string EncryptString(string plainText, string key)
        {
            // Implementation using AES
            // ...
        }
    }
}
```

---

## Testing và Debugging

### Test Connection

```csharp
// Trong form Main Load
private void frmMain_Load(object sender, EventArgs e)
{
    bool success = ConnectionManager.Instance.TestAllConnections(out string message);
    
    if (!success)
    {
        MessageBox.Show("Không thể kết nối đến servers:\n" + message, 
            "Cảnh báo", MessageBoxButtons.OK, MessageBoxIcon.Warning);
    }
    else
    {
        statusLabel.Text = "Kết nối thành công đến tất cả servers";
    }
}
```

---

**LƯU Ý QUAN TRỌNG:**

1. **Security:**
   - Không lưu password plain text trong App.config
   - Sử dụng hash cho password
   - Encrypt connection strings

2. **Performance:**
   - Sử dụng connection pooling (default trong ADO.NET)
   - Close connection ngay sau khi dùng
   - Sử dụng `using` statement

3. **Error Handling:**
   - Try-catch mọi database operations
   - Log errors vào file
   - Hiển thị thông báo user-friendly

4. **Testing:**
   - Test từng chức năng riêng
   - Test distributed transaction
   - Test khi mất kết nối 1 server

---

**Tác giả:** Nhóm 11 - K24DTCN  
**Ngày cập nhật:** Tháng 11, 2025  
**Phiên bản:** 1.0
