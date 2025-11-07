# HƯỚNG DẪN TỔNG QUAN DỰ ÁN THI TRẮC NGHIỆM PHÂN TÁN

## I. TỔNG QUAN DỰ ÁN

### 1. Mục tiêu
Xây dựng hệ thống thi trắc nghiệm với cơ sở dữ liệu phân tán cho trường có 2 cơ sở (CS1, CS2).

### 2. Kiến trúc hệ thống

```
┌─────────────────────────────────────────────────────────┐
│                    SERVER 3 (TRA CỨU)                   │
│            Chứa toàn bộ dữ liệu Lớp, SV                 │
│                   (Ubuntu - Máy chủ)                    │
└─────────────────────────────────────────────────────────┘
                          ▲  ▲
                          │  │
                ┌─────────┘  └─────────┐
                │                      │
    ┌───────────▼───────────┐  ┌──────▼──────────────┐
    │   SERVER 1 (CS1)      │  │   SERVER 2 (CS2)    │
    │   Dữ liệu CS1         │  │   Dữ liệu CS2       │
    │   (Windows)           │  │   (Windows)         │
    └───────────────────────┘  └─────────────────────┘
```

### 3. Phân chia công việc nhóm (4 thành viên)

#### Thành viên 1 (Định Đức Long - Ubuntu - Máy chủ):
- Cài đặt SQL Server trên Ubuntu
- Cấu hình Server 3 (tra cứu)
- Thiết lập replication
- Quản lý toàn hệ thống

#### Thành viên 2 (Vũ Tuân Anh - Windows):
- Cài đặt và cấu hình Server 1 (CS1)
- Phát triển chức năng đăng nhập
- Phát triển quản lý môn học, khoa, lớp

#### Thành viên 3 (Bùi Văn Hiệp - Windows):
- Cài đặt và cấu hình Server 2 (CS2)
- Phát triển chức năng nhập sinh viên, giáo viên
- Phát triển chức năng nhập đề

#### Thành viên 4 (Đặng Vương Cường - Windows):
- Phát triển chức năng thi trắc nghiệm
- Phát triển báo cáo, thống kê
- Phát triển phân quyền

## II. CẤU TRÚC DATABASE

### 1. Bảng dữ liệu chính

```sql
-- Dữ liệu chung (trên cả 3 server)
COSO        : Thông tin cơ sở
MONHOC      : Môn học

-- Dữ liệu phân mảnh theo cơ sở
KHOA        : Khoa (phân mảnh theo MACS)
LOP         : Lớp (phân mảnh theo MAKH -> MACS)
SINHVIEN    : Sinh viên (phân mảnh theo MALOP -> MAKH -> MACS)
GIAOVIEN    : Giáo viên (phân mảnh theo MAKH -> MACS)
BODE        : Bộ đề (phân mảnh theo MAGV -> MAKH -> MACS)
GIAOVIEN_DANGKY : Đăng ký thi (phân mảnh theo MALOP -> MAKH -> MACS)
BANGDIEM    : Bảng điểm (phân mảnh theo MASV -> MALOP -> MAKH -> MACS)
```

### 2. Chiến lược phân mảnh

**Phân mảnh ngang (Horizontal Fragmentation):**

```sql
-- Server 1 (CS1): Chứa dữ liệu cơ sở 1
KHOA_CS1 = σ(MACS='CS1')(KHOA)
LOP_CS1  = LOP ⋈ KHOA_CS1
SINHVIEN_CS1 = SINHVIEN ⋈ LOP_CS1
...

-- Server 2 (CS2): Chứa dữ liệu cơ sở 2
KHOA_CS2 = σ(MACS='CS2')(KHOA)
LOP_CS2  = LOP ⋈ KHOA_CS2
SINHVIEN_CS2 = SINHVIEN ⋈ LOP_CS2
...

-- Server 3: Chứa toàn bộ (Replica)
LOP_ALL = LOP_CS1 ∪ LOP_CS2
SINHVIEN_ALL = SINHVIEN_CS1 ∪ SINHVIEN_CS2
```

## III. CÔNG NGHỆ SỬ DỤNG

### 1. Backend
- **SQL Server 2019** (Express/Developer Edition)
- **Replication**: Merge Replication hoặc Transactional Replication
- **Linked Server**: Để truy vấn giữa các server

### 2. Frontend
- **C# Windows Forms** hoặc **WPF**
- **.NET Framework 4.7+** hoặc **.NET 6+**
- **ADO.NET** hoặc **Entity Framework**

### 3. Kết nối
- **VPN**: Radmin VPN hoặc Hamachi (kết nối 4 máy)
- **SQL Server port**: 1433

## IV. QUY TRÌNH TRIỂN KHAI

### Giai đoạn 1: Chuẩn bị môi trường (Tuần 1)
1. Cài đặt SQL Server trên cả 4 máy
2. Kết nối VPN giữa 4 máy
3. Cấu hình Firewall, mở port 1433
4. Test kết nối giữa các server

### Giai đoạn 2: Thiết kế và tạo database (Tuần 2)
1. Tạo database trên Server 3 (master)
2. Phân mảnh dữ liệu cho Server 1, 2
3. Thiết lập Linked Server
4. Tạo View, Stored Procedure cho phân mảnh

### Giai đoạn 3: Phát triển chức năng (Tuần 3-4)
1. Phát triển module đăng nhập, phân quyền
2. Phát triển CRUD cho các bảng
3. Phát triển logic thi trắc nghiệm
4. Phát triển báo cáo

### Giai đoạn 4: Test và hoàn thiện (Tuần 5)
1. Test từng chức năng
2. Test replication
3. Test phân quyền
4. Tối ưu performance

### Giai đoạn 5: Chuẩn bị báo cáo (Tuần 6)
1. Viết báo cáo
2. Chuẩn bị slide thuyết trình
3. Làm video demo
4. Ôn tập câu hỏi bảo vệ

## V. KIẾN THỨC CẦN NẮM

### 1. Lý thuyết CSDL phân tán
- Phân mảnh ngang, phân mảnh dọc
- Replication (sao chép dữ liệu)
- Distributed transaction
- Two-phase commit

### 2. SQL Server
- Replication (Publisher, Distributor, Subscriber)
- Linked Server
- Distributed Query
- Security & Permission

### 3. Lập trình
- Connection String cho distributed DB
- Distributed Transaction (TransactionScope)
- Error handling trong môi trường phân tán
- Async/Await cho performance

## VI. CÂU HỎI THƯỜNG GẶP KHI BẢO VỆ

### 1. Về phân mảnh
**Hỏi**: Tại sao chọn phân mảnh ngang?
**Đáp**: Vì dữ liệu được phân chia tự nhiên theo cơ sở. Mỗi cơ sở quản lý sinh viên, giáo viên riêng.

### 2. Về replication
**Hỏi**: Sử dụng loại replication nào?
**Đáp**: Merge Replication - cho phép cập nhật ở nhiều nơi, tự động đồng bộ.

### 3. Về tính nhất quán
**Hỏi**: Làm sao đảm bảo dữ liệu nhất quán?
**Đáp**: 
- Sử dụng Transaction
- Replication tự động đồng bộ
- Constraint ở database level

### 4. Về performance
**Hỏi**: Xử lý khi Server 3 quá tải?
**Đáp**:
- Phân tải query bằng Linked Server
- Cache dữ liệu thường dùng
- Index các cột tìm kiếm

### 5. Về bài thi
**Hỏi**: Làm sao lấy câu hỏi ưu tiên từ cơ sở của lớp?
**Đáp**:
```sql
-- Lấy 70% từ cơ sở của lớp
SELECT TOP (@SoCau * 0.7) * FROM BODE 
WHERE MAMH = @MaMH AND TRINHDO = @TrinhDo
AND MAGV IN (SELECT MAGV FROM GIAOVIEN 
             WHERE MAKH IN (SELECT MAKH FROM LOP WHERE MALOP = @MaLop))
ORDER BY NEWID()

-- Lấy 30% từ cơ sở khác (nếu thiếu)
SELECT TOP (@SoCau * 0.3) * FROM LINKED_SERVER.DB.dbo.BODE
...
```

## VII. CHECKLIST TRƯỚC KHI BẢO VỆ

### Technical
- [ ] Cả 3 server đều chạy được
- [ ] Replication hoạt động
- [ ] Các chức năng đều demo được
- [ ] Không có lỗi runtime
- [ ] Có dữ liệu mẫu đầy đủ

### Documentation
- [ ] Báo cáo hoàn chỉnh
- [ ] Slide trình bày
- [ ] Video demo (backup)
- [ ] Source code có comment
- [ ] Database script đầy đủ

### Knowledge
- [ ] Hiểu rõ kiến trúc hệ thống
- [ ] Giải thích được phân mảnh
- [ ] Giải thích được replication
- [ ] Demo được từng chức năng
- [ ] Trả lời được câu hỏi mở rộng

## VIII. TÀI LIỆU THAM KHẢO

1. SQL Server Replication: https://docs.microsoft.com/en-us/sql/relational-databases/replication/
2. Distributed Database Systems: Principles and Systems - Stefano Ceri, Giuseppe Pelagatti
3. SQL Server 2019 Bible - Paul Nielsen
4. C# Network Programming - Richard Blum

---

**Ghi chú**: File này là bản tổng quan. Chi tiết từng phần xem các file:
- `01_CAI_DAT_SQL_SERVER.md`
- `02_THIET_KE_DATABASE.md`
- `03_PHAN_MANH_VA_REPLICATION.md`
- `04_HUONG_DAN_LAP_TRINH.md`
- `05_CAU_HOI_BAO_VE.md`
