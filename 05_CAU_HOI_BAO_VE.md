# CÂU HỎI VÀ TRẢ LỜI BẢO VỆ DỰ ÁN

## A. CÂU HỎI VỀ LÝ THUYẾT CSDL PHÂN TÁN

### 1. Phân mảnh và Tính minh bạch

**Q1: Em hãy giải thích tại sao dự án này sử dụng phân mảnh ngang?**

**Trả lời:**
> Dự án sử dụng phân mảnh ngang vì:
> 
> 1. **Phân chia tự nhiên**: Dữ liệu được chia theo cơ sở (CS1, CS2). Mỗi cơ sở quản lý sinh viên, giáo viên riêng.
> 
> 2. **Tăng hiệu suất**: 
>    - Truy vấn local nhanh hơn (không cần distributed query)
>    - Mỗi site chỉ xử lý dữ liệu của mình (70%)
> 
> 3. **Giảm tải mạng**: Phần lớn query chỉ truy cập 1 site
> 
> 4. **Dễ mở rộng**: Thêm cơ sở mới chỉ cần thêm mảnh mới
>
> **Ví dụ phân mảnh:**
> ```sql
> KHOA_CS1 = σ(MACS='CS1')(KHOA)
> KHOA_CS2 = σ(MACS='CS2')(KHOA)
> KHOA = KHOA_CS1 ∪ KHOA_CS2  -- Reconstruction
> ```

---

**Q2: Có những loại tính minh bạch nào trong CSDL phân tán? Dự án này đạt được những tính minh bạch nào?**

**Trả lời:**

**4 loại tính minh bạch:**

1. **Location Transparency (Minh bạch vị trí)**
   - ✅ **ĐẠT**: User không cần biết dữ liệu ở server nào
   - View `V_SINHVIEN_ALL` ẩn đi vị trí thực tế

2. **Fragmentation Transparency (Minh bạch phân mảnh)**
   - ✅ **ĐẠT**: User truy vấn như DB tập trung
   - View tự động UNION dữ liệu từ các mảnh

3. **Replication Transparency (Minh bạch nhân bản)**
   - ⚠️ **ĐẠT MỘT PHẦN**: COSO, MONHOC được nhân bản
   - SQL Server tự động đồng bộ

4. **Concurrency Transparency (Minh bạch đồng thời)**
   - ✅ **ĐẠT**: SQL Server tự động lock

**Ví dụ trong code:**
```csharp
// User không biết query từ server nào
string sql = "SELECT * FROM V_SINHVIEN_ALL WHERE MALOP = @malop";
// Thực tế query chạy trên Server 3, join từ Server 1 và 2
```

---

**Q3: Giải thích sự khác biệt giữa phân mảnh ngang và phân mảnh dẫn xuất?**

**Trả lời:**

| **Phân mảnh ngang** | **Phân mảnh dẫn xuất** |
|---------------------|------------------------|
| Phân chia theo điều kiện trực tiếp | Phân chia theo join với bảng khác |
| `KHOA` phân theo `MACS='CS1'` | `LOP` phân theo join với `KHOA` |
| Độc lập | Phụ thuộc vào bảng gốc |

**Ví dụ trong dự án:**

```sql
-- Phân mảnh ngang nguyên thủy
KHOA_CS1 = σ(MACS='CS1')(KHOA)

-- Phân mảnh dẫn xuất
LOP_CS1 = LOP ⋈ KHOA_CS1
-- LOP không có cột MACS, nên phải join với KHOA

SINHVIEN_CS1 = SINHVIEN ⋈ LOP_CS1
-- SINHVIEN join với LOP_CS1 đã được phân mảnh
```

---

### 2. Replication và Đồng bộ hóa

**Q4: Tại sao bảng COSO và MONHOC được nhân bản toàn phần trên cả 3 server?**

**Trả lời:**
> 1. **Dữ liệu ít**: COSO chỉ 2 dòng, MONHOC vài chục dòng
> 2. **Ít thay đổi**: Hầu như không update
> 3. **Thường đọc**: Mọi query đều cần join với MONHOC
> 4. **Giảm distributed join**: Không cần query qua linked server
> 
> **Trade-off:**
> - ✅ **Ưu điểm**: Query nhanh, không phụ thuộc network
> - ❌ **Nhược điểm**: Chiếm storage (nhưng rất ít)

---

**Q5: Nếu thầy giáo thêm một môn học mới, làm sao đồng bộ đến 3 server?**

**Trả lời:**

**Cách 1: Replication (Tự động)**
```sql
-- Insert trên Server 3 (Publisher)
INSERT INTO MONHOC VALUES ('PYTHON', N'Lập trình Python');
-- Replication tự động sync đến Server 1, 2
```

**Cách 2: Trigger (Thủ công)**
```sql
CREATE TRIGGER TRG_MONHOC_INSERT ON MONHOC
AFTER INSERT AS
BEGIN
    -- Insert vào Server 1
    INSERT INTO SERVER1_CS1.DB.dbo.MONHOC
    SELECT * FROM INSERTED;
    
    -- Insert vào Server 2
    INSERT INTO SERVER2_CS2.DB.dbo.MONHOC
    SELECT * FROM INSERTED;
END
```

**Cách 3: Application layer**
```csharp
public void ThemMonHoc(MonHoc mh) {
    using (var scope = new TransactionScope()) {
        server1.Insert(mh);
        server2.Insert(mh);
        server3.Insert(mh);
        scope.Complete();
    }
}
```

---

### 3. Distributed Transaction

**Q6: Khi sinh viên thi, dữ liệu được lưu ở đâu? Làm sao đảm bảo tính nhất quán?**

**Trả lời:**

**Lưu trữ:**
- Sinh viên CS1 thi → BANGDIEM lưu trên Server 1
- Sinh viên CS2 thi → BANGDIEM lưu trên Server 2
- Server 3 chỉ đọc (view union)

**Đảm bảo nhất quán:**

```csharp
// Sử dụng TransactionScope (.NET)
using (var scope = new TransactionScope()) {
    try {
        // 1. Insert BANGDIEM
        string sql1 = "INSERT INTO BANGDIEM VALUES (...)";
        ExecuteNonQuery(connectionString_CS1, sql1);
        
        // 2. Update số lần thi
        string sql2 = "UPDATE GIAOVIEN_DANGKY SET ...";
        ExecuteNonQuery(connectionString_CS1, sql2);
        
        // Commit cả 2
        scope.Complete();
    } catch {
        // Automatic rollback
    }
}
```

**SQL Server sử dụng:**
- **Two-Phase Commit Protocol (2PC)**
  - Phase 1: Prepare (tất cả server vote)
  - Phase 2: Commit (nếu tất cả OK)

---

## B. CÂU HỎI VỀ THIẾT KẾ HỆ THỐNG

### 4. Kiến trúc và Phân mảnh

**Q7: Vẽ sơ đồ kiến trúc hệ thống và giải thích?**

**Trả lời:**

```
┌─────────────────────────────────────────────────┐
│         Application Layer (C# WinForms)         │
│  - Login                                        │
│  - Thi trắc nghiệm                              │
│  - Báo cáo                                      │
└──────────┬──────────────┬───────────────────────┘
           │              │
    ┌──────▼──────┐  ┌───▼────────┐  ┌──────────┐
    │  Server 1   │  │  Server 2  │  │ Server 3 │
    │   (CS1)     │  │   (CS2)    │  │ (Tra cứu)│
    │             │  │            │  │          │
    │ KHOA_CS1    │  │ KHOA_CS2   │  │ View ALL │
    │ LOP_CS1     │  │ LOP_CS2    │  │          │
    │ SV_CS1      │  │ SV_CS2     │  │ Linked   │
    │ ...         │  │ ...        │  │ Server   │
    └─────────────┘  └────────────┘  └──────────┘
         ▲                ▲               ▲
         │                │               │
         └────────────────┴───────────────┘
                Radmin VPN Network
```

**Giải thích:**
1. **Client Layer**: 4 máy cùng VPN
2. **3 Server**: Mỗi server quản lý một mảnh
3. **Linked Server**: Server 3 liên kết với Server 1, 2
4. **View**: Tổng hợp dữ liệu distributed

---

**Q8: Tại sao cần Server 3 (tra cứu) khi đã có Server 1, 2?**

**Trả lời:**

**Lý do cần Server 3:**

1. **Tra cứu tổng hợp**
   - Xem toàn bộ sinh viên cả 2 cơ sở
   - Báo cáo tổng hợp
   
2. **Đảm bảo yêu cầu đề bài**
   > "Server 3 dùng để tra cứu thông tin lớp, sinh viên của cả 2 cơ sở"
   
3. **Giảm tải Server 1, 2**
   - Query đọc (SELECT) chạy trên Server 3
   - Server 1, 2 chỉ lo write (INSERT/UPDATE)
   
4. **Backup và High Availability**
   - Nếu Server 1 down → vẫn đọc được dữ liệu từ Server 3

**Không thể bỏ vì:**
```sql
-- Nếu chỉ có Server 1, 2:
-- Làm sao query: "Danh sách tất cả sinh viên"?

-- Cần chạy trên 1 server:
SELECT * FROM SERVER1_CS1.DB.dbo.SINHVIEN
UNION ALL
SELECT * FROM SERVER2_CS2.DB.dbo.SINHVIEN

-- Hoặc chạy trên Client → chậm, phức tạp

-- Server 3 có View:
SELECT * FROM V_SINHVIEN_ALL  -- Đơn giản, nhanh
```

---

### 5. Chức năng Thi Trắc Nghiệm

**Q9: Giải thích thuật toán lấy câu hỏi thi theo yêu cầu?**

**Trả lời:**

**Yêu cầu đề bài:**
- 70% câu từ cơ sở của lớp
- 30% câu từ cơ sở khác (nếu thiếu)
- Ưu tiên trình độ cao, cho phép trình độ thấp hơn 1 bậc

**Thuật toán:**

```sql
-- Bước 1: Xác định cơ sở của lớp
DECLARE @MACS NCHAR(3);
SELECT @MACS = K.MACS 
FROM LOP L JOIN KHOA K ON L.MAKH = K.MAKH 
WHERE L.MALOP = @MALOP;

-- Bước 2: Lấy 70% từ cơ sở của lớp
DECLARE @SoCau70 INT = @SOCAUTHI * 0.7;

SELECT TOP (@SoCau70) * 
FROM BODE
WHERE MAMH = @MAMH 
  AND TRINHDO = @TRINHDO
  AND MAGV IN (
    SELECT MAGV FROM GIAOVIEN G
    JOIN KHOA K ON G.MAKH = K.MAKH
    WHERE K.MACS = @MACS
  )
ORDER BY NEWID();  -- Random

-- Bước 3: Nếu thiếu, lấy trình độ thấp hơn
IF @@ROWCOUNT < @SoCau70
BEGIN
    -- Lấy thêm từ trình độ B (nếu đang chọn C)
    -- hoặc từ trình độ A (nếu đang chọn B)
END

-- Bước 4: Lấy 30% từ cơ sở khác
DECLARE @SoCau30 INT = @SOCAUTHI * 0.3;

SELECT TOP (@SoCau30) *
FROM LINKED_SERVER.DB.dbo.BODE
WHERE MAMH = @MAMH
  AND TRINHDO <= @TRINHDO
  AND CAUHOI NOT IN (SELECT CAUHOI FROM #TempCauHoi)
ORDER BY NEWID();
```

**Flow chart:**
```
[Start]
   |
   v
[Xác định MACS của lớp]
   |
   v
[Lấy 70% câu từ cơ sở này]
   |
   v
<Đủ 70%?> --No--> [Lấy từ trình độ thấp hơn]
   |Yes               |
   v                  v
<Đủ 100%?> --No--> [Lấy 30% từ cơ sở khác]
   |Yes
   v
[Return câu hỏi]
   |
   v
[End]
```

---

**Q10: Làm sao chấm điểm tự động và tính đúng?**

**Trả lời:**

**Quy trình chấm điểm:**

```csharp
// 1. Lưu đáp án sinh viên chọn
List<DapAn> dapAnSV = new List<DapAn>();
// Trong form thi: mỗi lần chọn đáp án
dapAnSV.Add(new DapAn { 
    CauHoi = cauHoi,
    DapAnChon = 'A'  // hoặc B, C, D
});

// 2. So sánh với đáp án đúng
int soCauDung = 0;
foreach (var da in dapAnSV) {
    string sqlCheck = @"
        SELECT DAP_AN FROM BODE WHERE CAUHOI = @cauhoi";
    string dapAnDung = ExecuteScalar(sql, da.CauHoi);
    
    if (da.DapAnChon == dapAnDung)
        soCauDung++;
}

// 3. Tính điểm
double diem = (double)soCauDung / dapAnSV.Count * 10;

// 4. Lưu vào BANGDIEM
string sqlInsert = @"
    INSERT INTO BANGDIEM (MASV, MAMH, LAN, NGAYTHI, DIEM)
    VALUES (@masv, @mamh, @lan, GETDATE(), @diem)";
```

**Stored Procedure:**
```sql
CREATE PROC SP_CHAM_DIEM
    @MASV NCHAR(8),
    @MAMH NCHAR(5),
    @LAN SMALLINT,
    @CauHoi_DapAn NVARCHAR(MAX)  -- "1:A,2:B,3:C,..."
AS
BEGIN
    -- Parse string thành table
    DECLARE @DapAnTable TABLE (CauHoi INT, DapAn NCHAR(1));
    
    -- Count câu đúng
    DECLARE @SoCauDung INT;
    SELECT @SoCauDung = COUNT(*)
    FROM @DapAnTable DA
    JOIN BODE B ON DA.CauHoi = B.CAUHOI
    WHERE DA.DapAn = B.DAP_AN;
    
    -- Tính điểm
    DECLARE @Diem FLOAT = 
        CAST(@SoCauDung AS FLOAT) / 
        (SELECT COUNT(*) FROM @DapAnTable) * 10;
    
    -- Insert BANGDIEM
    INSERT INTO BANGDIEM VALUES 
        (@MASV, @MAMH, @LAN, GETDATE(), @Diem);
    
    SELECT @Diem AS DIEM;
END
```

---

## C. CÂU HỎI VỀ PHÂN QUYỀN

**Q11: Giải thích hệ thống phân quyền 4 nhóm?**

**Trả lời:**

| Nhóm | Quyền | Server | Ví dụ |
|------|-------|--------|-------|
| **Truong** | Xem toàn bộ, tạo login Truong | Cả 3 | Hiệu trưởng |
| **CoSo** | Toàn quyền 1 cơ sở, tạo login CoSo, GV | 1 hoặc 2 | Trưởng cơ sở |
| **Giangvien** | Thêm/sửa câu hỏi của mình | 1 hoặc 2 | GV dạy MMTCB |
| **Sinhvien** | Thi, xem điểm của mình | 1 hoặc 2 | SV lớp TH04 |

**Implementation:**

```sql
-- Tạo nhóm
CREATE ROLE Truong;
CREATE ROLE CoSo;
CREATE ROLE Giangvien;
CREATE ROLE Sinhvien;

-- Gán quyền cho Truong
GRANT SELECT ON SCHEMA::dbo TO Truong;
GRANT EXECUTE ON SP_BAOCAO_TONGTHE TO Truong;

-- Gán quyền cho CoSo
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO CoSo;
DENY UPDATE ON COSO TO CoSo;  -- Không sửa thông tin cơ sở khác

-- Gán quyền cho Giangvien
GRANT SELECT ON SCHEMA::dbo TO Giangvien;
GRANT INSERT, UPDATE ON BODE TO Giangvien;

-- Row-level security cho GV
CREATE FUNCTION dbo.fn_GV_Security(@MAGV NCHAR(8))
RETURNS TABLE
AS RETURN (
    SELECT * FROM BODE
    WHERE MAGV = @MAGV
);

GRANT SELECT ON dbo.fn_GV_Security TO Giangvien;

-- Gán quyền cho Sinhvien
GRANT SELECT ON V_BANGDIEM_CANHBAN TO Sinhvien;
GRANT EXECUTE ON SP_THI TO Sinhvien;
```

**Trong C#:**
```csharp
// Đăng nhập
string role = GetUserRole(username);

if (role == "Truong") {
    // Show tất cả menu
    menuQuanLy.Enabled = true;
    menuBaoCao.Enabled = true;
}
else if (role == "CoSo") {
    // Chỉ show menu cơ sở của mình
    string macs = GetMaCS(username);
    LoadDataCoSo(macs);
}
else if (role == "Giangvien") {
    // Chỉ show câu hỏi của GV này
    string magv = GetMaGV(username);
    LoadCauHoiGV(magv);
}
```

---

## D. CÂU HỎI VỀ PERFORMANCE

**Q12: Hệ thống có thể bị chậm ở đâu? Làm sao tối ưu?**

**Trả lời:**

**Bottleneck:**

1. **Distributed Query chậm**
   ```sql
   -- Chậm: Join qua linked server
   SELECT * 
   FROM SERVER1.DB.dbo.SINHVIEN S
   JOIN SERVER2.DB.dbo.BODE B ON ...
   ```
   
   **Giải pháp:**
   - ✅ Dùng View trên Server 3 (đã cache)
   - ✅ Replicate bảng thường dùng

2. **Network latency**
   - VPN có thể chậm (50-200ms)
   
   **Giải pháp:**
   - ✅ Query local database nhiều nhất có thể
   - ✅ Cache dữ liệu master (MONHOC, COSO)
   - ✅ Async query

3. **Thiếu Index**
   ```sql
   -- Chậm: Full table scan
   SELECT * FROM BODE WHERE MAMH = 'MMTCB'
   ```
   
   **Giải pháp:**
   ```sql
   CREATE INDEX IX_BODE_MAMH ON BODE(MAMH);
   CREATE INDEX IX_BODE_MAGV ON BODE(MAGV);
   CREATE INDEX IX_SINHVIEN_MALOP ON SINHVIEN(MALOP);
   ```

4. **Thi trắc nghiệm đồng thời**
   - 100 SV cùng thi → query random câu hỏi 100 lần
   
   **Giải pháp:**
   ```csharp
   // Cache câu hỏi trong application
   static Dictionary<string, List<CauHoi>> cacheDE;
   
   // Lần đầu: query và cache
   if (!cacheDE.ContainsKey(key)) {
       cacheDE[key] = QueryCauHoi();
   }
   
   // Lần sau: lấy từ cache, shuffle khác nhau
   List<CauHoi> de = cacheDE[key].Shuffle();
   ```

---

## E. CÂU HỎI MỞ RỘNG

**Q13: Nếu mở rộng thành 10 cơ sở, có cần thay đổi gì không?**

**Trả lời:**

**Cần thay đổi:**

1. **Thêm Server**
   - Thêm Server 4-11 (cho CS3-CS10)
   - Cấu hình Linked Server

2. **Thêm View trên Server tra cứu**
   ```sql
   ALTER VIEW V_SINHVIEN_ALL AS
   SELECT * FROM SERVER1.DB.dbo.SINHVIEN
   UNION ALL
   SELECT * FROM SERVER2.DB.dbo.SINHVIEN
   UNION ALL
   SELECT * FROM SERVER3.DB.dbo.SINHVIEN
   -- ... thêm 7 dòng
   UNION ALL
   SELECT * FROM SERVER10.DB.dbo.SINHVIEN
   ```

3. **Cập nhật Connection String**
   ```csharp
   Dictionary<string, string> servers = new Dictionary<string, string> {
       {"CS01", "26.10.20.2,1433"},
       {"CS02", "26.10.20.3,1433"},
       // Thêm CS03-CS10
   };
   ```

**KHÔNG cần thay đổi:**
- ✅ Schema database (giữ nguyên)
- ✅ Logic phân mảnh (vẫn theo MACS)
- ✅ Phân quyền (vẫn 4 nhóm)
- ✅ UI application (tự động lấy danh sách COSO)

**Tối ưu hóa:**
```sql
-- Thay vì UNION ALL 10 server:
-- Dùng Partitioned View với CHECK constraint

-- Trên mỗi server:
ALTER TABLE SINHVIEN ADD CONSTRAINT CK_SINHVIEN_CS01
CHECK (MACS = 'CS01');

-- Server tra cứu tạo partitioned view:
CREATE VIEW V_SINHVIEN_PARTITIONED AS
SELECT * FROM SERVER1.DB.dbo.SINHVIEN
UNION ALL
SELECT * FROM SERVER2.DB.dbo.SINHVIEN
-- SQL Server tự động optimize, chỉ query server cần thiết
```

---

**Q14: Làm sao xử lý khi một server bị down?**

**Trả lời:**

**Scenario: Server 1 (CS1) down**

**1. Phát hiện:**
```csharp
try {
    using (var conn = new SqlConnection(connString_CS1)) {
        conn.Open();
        // Query
    }
} catch (SqlException ex) {
    if (ex.Number == -1 || ex.Number == 2) {
        // Server unavailable
        MessageBox.Show("Server CS1 đang bảo trì");
        // Chuyển sang chế độ read-only từ Server 3
    }
}
```

**2. Fallback:**
```csharp
// Đọc dữ liệu từ Server 3 (có replica)
string sql = @"
    SELECT * FROM SERVER3_TRACUU.DB.dbo.V_SINHVIEN_ALL
    WHERE MALOP LIKE 'TH%'  -- Chỉ lấy CS1
";
```

**3. Không cho Insert/Update:**
```csharp
if (currentServer == "CS1" && !IsServerOnline("CS1")) {
    btnThem.Enabled = false;
    btnSua.Enabled = false;
    lblStatus.Text = "Chế độ chỉ đọc (Server đang bảo trì)";
}
```

**4. Đồng bộ sau khi phục hồi:**
```sql
-- Khi Server 1 online lại, sync từ Server 3
-- Hoặc từ backup

-- Kiểm tra dữ liệu mất
SELECT * FROM SERVER3.DB.dbo.BANGDIEM
WHERE NGAYTHI > @NgayServer1Down
  AND MASV IN (SELECT MASV FROM SINHVIEN WHERE MALOP LIKE 'TH%');
  
-- Insert lại dữ liệu bị mất
```

---

## F. DEMO SCRIPT

**Q15: Demo các chức năng chính khi bảo vệ?**

**Trả lời:**

**Script demo:**

```sql
-- 1. Kiểm tra phân mảnh
-- Trên Server 1:
SELECT 'Server 1' AS Server, K.MACS, COUNT(*) AS SoSinhVien
FROM SINHVIEN SV
JOIN LOP L ON SV.MALOP = L.MALOP
JOIN KHOA K ON L.MAKH = K.MAKH
GROUP BY K.MACS;
-- Kết quả: Chỉ thấy CS1

-- Trên Server 3:
SELECT K.MACS, COUNT(*) AS SoSinhVien
FROM V_SINHVIEN_ALL SV
JOIN V_LOP_ALL L ON SV.MALOP = L.MALOP
JOIN V_KHOA_ALL K ON L.MAKH = K.MAKH
GROUP BY K.MACS;
-- Kết quả: Thấy cả CS1 và CS2

-- 2. Demo thi trắc nghiệm
-- Lấy câu hỏi cho lớp TH04 (CS1)
EXEC SP_LAY_CAU_HOI_THI 
    @MALOP = 'TH04',
    @MAMH = 'MMTCB',
    @TRINHDO = 'A',
    @SOCAUTHI = 20;
-- Kết quả: 14 câu từ CS1, 6 câu từ CS2

-- 3. Demo phân quyền
-- Login as GV
SELECT * FROM BODE WHERE MAGV = 'TH123';
-- Thấy được

SELECT * FROM BODE WHERE MAGV = 'TH234';
-- Access denied (nếu có row-level security)

-- 4. Demo báo cáo
EXEC SP_BAOCAO_DANGKY_THI 
    @TuNgay = '2024-01-01',
    @DenNgay = '2024-12-31';
-- Kết quả: Nhóm theo CS1, CS2
```

---

**LƯU Ý KHI BẢO VỆ:**

1. **Chuẩn bị kỹ:**
   - Backup database
   - Test mọi chức năng trước
   - Có plan B nếu server down

2. **Giải thích rõ ràng:**
   - Vẽ diagram
   - Nói chậm, rõ
   - Đưa ví dụ cụ thể

3. **Tự tin:**
   - "Em đã test và nó chạy tốt"
   - "Em có thể demo ngay"
   - "Đây là trade-off em chọn vì..."

4. **Thành thật:**
   - "Em chưa triển khai phần này"
   - "Em dự định làm thêm X, Y, Z"
   - "Có phương án khác là..."
