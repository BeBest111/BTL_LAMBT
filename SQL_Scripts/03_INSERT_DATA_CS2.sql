-- ================================================
-- SCRIPT CHÈN DỮ LIỆU MẪU CHO SERVER 2 (CS2)
-- File: 03_INSERT_DATA_CS2.sql
-- Mục đích: Chèn dữ liệu cho cơ sở 2
-- Chạy trên: Server 2 (CS2) - Database: TN_CSDLPT_CS2
-- ================================================

USE TN_CSDLPT_CS2;
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG COSO (Replicated - chèn trên cả 3 server)
-- ================================================
INSERT INTO COSO (MACS, TENCS, DIACHI) VALUES
(N'CS1', N'Cơ sở 1 - Hà Nội', N'123 Đường Láng, Đống Đa, Hà Nội'),
(N'CS2', N'Cơ sở 2 - TP.HCM', N'456 Nguyễn Văn Cừ, Quận 5, TP.HCM');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG MONHOC (Replicated - chèn trên cả 3 server)
-- ================================================
INSERT INTO MONHOC (MAMH, TENMH) VALUES
(N'MMTCB', N'Mạng máy tính cơ bản'),
(N'AVCB', N'Anh văn cơ bản'),
(N'CSDL', N'Cơ sở dữ liệu'),
(N'CTDL', N'Cấu trúc dữ liệu'),
(N'LTCB', N'Lập trình cơ bản');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG KHOA (Chỉ CS2)
-- ================================================
INSERT INTO KHOA (MAKH, TENKH, MACS) VALUES
(N'DTVT', N'Khoa Điện tử viễn thông', N'CS2'),
(N'KT', N'Khoa Kinh tế', N'CS2'),
(N'QTKD', N'Khoa Quản trị kinh doanh', N'CS2');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG LOP (Chỉ CS2)
-- ================================================
INSERT INTO LOP (MALOP, TENLOP, MAKH) VALUES
(N'K24DTVT', N'Lớp Điện tử viễn thông', N'DTVT'),
(N'K24KT', N'Lớp Kinh tế', N'KT'),
(N'K24QTKD', N'Lớp Quản trị', N'QTKD');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG GIAOVIEN (Chỉ CS2)
-- ================================================
INSERT INTO GIAOVIEN (MAGV, HO, TEN, HOCVI, MAKH) VALUES
(N'GV006', N'Nguyễn Thị', N'Hoa', N'Thạc sĩ', N'DTVT'),
(N'GV007', N'Trần Văn', N'Khôi', N'Tiến sĩ', N'KT'),
(N'GV008', N'Lê Thị', N'Lan', N'Thạc sĩ', N'QTKD'),
(N'GV009', N'Phạm Văn', N'Minh', N'Tiến sĩ', N'DTVT'),
(N'GV010', N'Hoàng Thị', N'Nga', N'Thạc sĩ', N'KT');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG SINHVIEN (Chỉ CS2)
-- ================================================
INSERT INTO SINHVIEN (MASV, HO, TEN, NGAYSINH, DIACHI, MALOP, PASSWORD) VALUES
(N'SV006', N'Nguyễn Văn', N'F', '2003-06-01', N'123 Lê Văn Sỹ, Q3, TP.HCM', N'K24DTVT', N'123456'),
(N'SV007', N'Trần Thị', N'G', '2003-07-05', N'456 Nguyễn Thị Minh Khai, Q1, TP.HCM', N'K24DTVT', N'123456'),
(N'SV008', N'Lê Văn', N'H', '2003-08-10', N'789 Võ Văn Tần, Q3, TP.HCM', N'K24KT', N'123456'),
(N'SV009', N'Phạm Thị', N'I', '2003-09-15', N'321 Pasteur, Q1, TP.HCM', N'K24KT', N'123456'),
(N'SV010', N'Hoàng Văn', N'K', '2003-10-20', N'654 Cách Mạng Tháng 8, Q3, TP.HCM', N'K24QTKD', N'123456'),
(N'SV011', N'Đặng Thị', N'L', '2003-11-25', N'111 Hai Bà Trưng, Q1, TP.HCM', N'K24QTKD', N'123456');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG BODE - MÔN CSDL (Chỉ CS2)
-- ================================================
SET IDENTITY_INSERT BODE ON;
GO

INSERT INTO BODE (CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN, MAGV) VALUES
-- Câu hỏi trình độ A (Dễ)
(61, N'CSDL', N'A', N'DBMS là viết tắt của gì?', N'Database Management System', N'Data Base Main System', N'Database Managing Software', N'Data Business Management', N'A', N'GV006'),
(62, N'CSDL', N'A', N'Khóa chính (Primary Key) có thể NULL không?', N'Có', N'Không', N'Tùy trường hợp', N'Không xác định', N'B', N'GV006'),
(63, N'CSDL', N'A', N'SQL là viết tắt của gì?', N'Standard Query Language', N'Structured Query Language', N'Simple Query Language', N'System Query Language', N'B', N'GV006'),
(64, N'CSDL', N'A', N'Lệnh nào dùng để lấy dữ liệu?', N'INSERT', N'UPDATE', N'SELECT', N'DELETE', N'C', N'GV006'),
(65, N'CSDL', N'A', N'Khóa ngoại (Foreign Key) tham chiếu đến?', N'Khóa chính của bảng khác', N'Bất kỳ cột nào', N'Chỉ số', N'Trigger', N'A', N'GV006'),
(66, N'CSDL', N'A', N'Lệnh nào dùng để xóa dữ liệu?', N'REMOVE', N'DROP', N'DELETE', N'CLEAR', N'C', N'GV006'),
(67, N'CSDL', N'A', N'Constraint NOT NULL có ý nghĩa gì?', N'Cột phải có giá trị', N'Cột không được trùng', N'Cột là khóa chính', N'Cột là khóa ngoại', N'A', N'GV006'),
(68, N'CSDL', N'A', N'Lệnh nào tạo bảng mới?', N'CREATE TABLE', N'NEW TABLE', N'ADD TABLE', N'INSERT TABLE', N'A', N'GV006'),
(69, N'CSDL', N'A', N'JOIN được dùng để làm gì?', N'Thêm dữ liệu', N'Kết hợp dữ liệu từ nhiều bảng', N'Xóa dữ liệu', N'Sao lưu dữ liệu', N'B', N'GV006'),
(70, N'CSDL', N'A', N'Lệnh UPDATE dùng để?', N'Thêm dữ liệu mới', N'Sửa dữ liệu có sẵn', N'Xóa dữ liệu', N'Tạo bảng', N'B', N'GV006'),

-- Câu hỏi trình độ B (Trung bình)
(71, N'CSDL', N'B', N'Chuẩn hóa 2NF yêu cầu gì?', N'Loại bỏ phụ thuộc bắc cầu', N'Loại bỏ phụ thuộc hàm từng phần', N'Loại bỏ dư thừa', N'Tạo khóa chính', N'B', N'GV006'),
(72, N'CSDL', N'B', N'ACID là gì trong transaction?', N'Tính chất của giao dịch', N'Loại database', N'Ngôn ngữ truy vấn', N'Công cụ quản lý', N'A', N'GV006'),
(73, N'CSDL', N'B', N'Isolation level nào cao nhất?', N'READ UNCOMMITTED', N'READ COMMITTED', N'REPEATABLE READ', N'SERIALIZABLE', N'D', N'GV006'),
(74, N'CSDL', N'B', N'Index được dùng để?', N'Tăng tốc độ truy vấn', N'Giảm dung lượng', N'Mã hóa dữ liệu', N'Sao lưu', N'A', N'GV006'),
(75, N'CSDL', N'B', N'Trigger được kích hoạt khi nào?', N'Khi server khởi động', N'Khi có sự kiện DML', N'Khi backup', N'Khi login', N'B', N'GV006'),
(76, N'CSDL', N'B', N'Deadlock là gì?', N'Lỗi cú pháp', N'Hai transaction chờ nhau', N'Mất dữ liệu', N'Lỗi kết nối', N'B', N'GV006'),
(77, N'CSDL', N'B', N'View là gì?', N'Bảng ảo', N'Bảng tạm', N'Stored procedure', N'Index', N'A', N'GV006'),
(78, N'CSDL', N'B', N'Stored Procedure có ưu điểm gì?', N'Tăng hiệu suất', N'Giảm network traffic', N'Tái sử dụng code', N'Tất cả đều đúng', N'D', N'GV006'),
(79, N'CSDL', N'B', N'LEFT JOIN khác INNER JOIN như thế nào?', N'Trả về tất cả bản ghi bên trái', N'Trả về tất cả bản ghi bên phải', N'Không khác', N'LEFT JOIN nhanh hơn', N'A', N'GV006'),
(80, N'CSDL', N'B', N'Clustered Index khác Non-clustered Index như thế nào?', N'Sắp xếp vật lý dữ liệu', N'Chỉ lưu con trỏ', N'Nhanh hơn', N'Chiếm ít dung lượng hơn', N'A', N'GV006'),

-- Câu hỏi trình độ C (Khó)
(81, N'CSDL', N'C', N'MVCC là gì?', N'Multi-Version Concurrency Control', N'Multiple View Concurrent Control', N'Main Version Control Code', N'Managed Version Cache Control', N'A', N'GV007'),
(82, N'CSDL', N'C', N'2-Phase Commit Protocol được dùng trong?', N'Single database', N'Distributed database', N'Backup', N'Replication', N'B', N'GV007'),
(83, N'CSDL', N'C', N'CAP theorem nói về?', N'Consistency, Availability, Partition tolerance', N'Create, Alter, Print', N'Cache, Access, Performance', N'Commit, Abort, Process', N'A', N'GV007'),
(84, N'CSDL', N'C', N'Query optimization sử dụng gì?', N'Cost-based optimizer', N'Rule-based optimizer', N'Cả hai', N'Không có', N'C', N'GV007'),
(85, N'CSDL', N'C', N'Sharding là kỹ thuật gì?', N'Sao lưu dữ liệu', N'Phân mảnh ngang', N'Mã hóa', N'Nén dữ liệu', N'B', N'GV007'),
(86, N'CSDL', N'C', N'Write-Ahead Logging (WAL) đảm bảo?', N'Durability', N'Consistency', N'Isolation', N'Atomicity', N'A', N'GV007'),
(87, N'CSDL', N'C', N'Phantom Read xảy ra ở isolation level nào?', N'READ UNCOMMITTED', N'READ COMMITTED', N'REPEATABLE READ', N'SERIALIZABLE', N'C', N'GV007'),
(88, N'CSDL', N'C', N'B-Tree Index có độ phức tạp tìm kiếm?', N'O(1)', N'O(log n)', N'O(n)', N'O(n log n)', N'B', N'GV007'),
(89, N'CSDL', N'C', N'Eventual Consistency là gì?', N'Dữ liệu nhất quán ngay lập tức', N'Dữ liệu nhất quán sau một thời gian', N'Không nhất quán', N'Nhất quán một phần', N'B', N'GV007'),
(90, N'CSDL', N'C', N'Materialized View khác View thường như thế nào?', N'Lưu kết quả vật lý', N'Nhanh hơn', N'Chiếm dung lượng', N'Tất cả đều đúng', N'D', N'GV007');

SET IDENTITY_INSERT BODE OFF;
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG BODE - MÔN CTDL (Chỉ CS2)
-- ================================================
SET IDENTITY_INSERT BODE ON;
GO

INSERT INTO BODE (CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN, MAGV) VALUES
-- Câu hỏi trình độ A (Dễ)
(91, N'CTDL', N'A', N'Stack hoạt động theo nguyên tắc nào?', N'FIFO', N'LIFO', N'LILO', N'FILO', N'B', N'GV009'),
(92, N'CTDL', N'A', N'Queue hoạt động theo nguyên tắc nào?', N'FIFO', N'LIFO', N'Random', N'Priority', N'A', N'GV009'),
(93, N'CTDL', N'A', N'Array có ưu điểm gì?', N'Truy cập nhanh theo index', N'Thêm/xóa dễ dàng', N'Kích thước linh hoạt', N'Tiết kiệm bộ nhớ', N'A', N'GV009'),
(94, N'CTDL', N'A', N'Linked List có bao nhiêu con trỏ trong mỗi node?', N'0', N'1', N'2', N'3', N'B', N'GV009'),
(95, N'CTDL', N'A', N'Binary tree mỗi node có tối đa bao nhiêu con?', N'1', N'2', N'3', N'Không giới hạn', N'B', N'GV009'),
(96, N'CTDL', N'A', N'Hash table dùng để làm gì?', N'Sắp xếp', N'Tìm kiếm nhanh', N'Duyệt tuần tự', N'Đệ quy', N'B', N'GV009'),
(97, N'CTDL', N'A', N'Graph gồm các thành phần nào?', N'Node và Edge', N'Root và Leaf', N'Head và Tail', N'Start và End', N'A', N'GV009'),
(98, N'CTDL', N'A', N'Bubble Sort có độ phức tạp?', N'O(n)', N'O(n log n)', N'O(n²)', N'O(log n)', N'C', N'GV009'),
(99, N'CTDL', N'A', N'Binary Search yêu cầu gì?', N'Mảng đã sắp xếp', N'Mảng chưa sắp xếp', N'Linked list', N'Tree', N'A', N'GV009'),
(100, N'CTDL', N'A', N'DFS là gì?', N'Depth First Search', N'Data File System', N'Dynamic Function Search', N'Direct File Search', N'A', N'GV009'),

-- Câu hỏi trình độ B
(101, N'CTDL', N'B', N'AVL tree cân bằng dựa trên?', N'Chiều cao', N'Số node', N'Giá trị', N'Độ sâu tối đa', N'A', N'GV009'),
(102, N'CTDL', N'B', N'Quick Sort có độ phức tạp trung bình?', N'O(n)', N'O(n log n)', N'O(n²)', N'O(log n)', N'B', N'GV009'),
(103, N'CTDL', N'B', N'Heap là gì?', N'Complete binary tree', N'Full binary tree', N'Perfect binary tree', N'Balanced tree', N'A', N'GV009'),
(104, N'CTDL', N'B', N'Dijkstra algorithm dùng để?', N'Sắp xếp', N'Tìm đường đi ngắn nhất', N'Tìm kiếm', N'Duyệt cây', N'B', N'GV009'),
(105, N'CTDL', N'B', N'Red-Black tree đảm bảo?', N'O(log n) cho insert/delete/search', N'O(1) cho tất cả', N'O(n) cho insert', N'O(n²) cho search', N'A', N'GV009'),
(106, N'CTDL', N'B', N'Merge Sort có ưu điểm?', N'Stable sort', N'In-place', N'Nhanh nhất', N'Đơn giản nhất', N'A', N'GV009'),
(107, N'CTDL', N'B', N'Priority Queue thường implement bằng?', N'Array', N'Linked List', N'Heap', N'Stack', N'C', N'GV009'),
(108, N'CTDL', N'B', N'Trie được dùng cho?', N'Lưu chuỗi', N'Lưu số', N'Sắp xếp', N'Tìm kiếm đồ thị', N'A', N'GV009'),
(109, N'CTDL', N'B', N'BFS sử dụng cấu trúc dữ liệu nào?', N'Stack', N'Queue', N'Heap', N'Tree', N'B', N'GV009'),
(110, N'CTDL', N'B', N'Dynamic Programming dựa trên?', N'Optimal substructure', N'Overlapping subproblems', N'Cả hai', N'Không có', N'C', N'GV009'),

-- Câu hỏi trình độ C
(111, N'CTDL', N'C', N'B-Tree có ứng dụng chính trong?', N'Database indexing', N'Sorting', N'String matching', N'Graph traversal', N'A', N'GV009'),
(112, N'CTDL', N'C', N'Amortized analysis dùng để?', N'Phân tích trung bình dài hạn', N'Phân tích worst case', N'Phân tích best case', N'Không có mục đích', N'A', N'GV009'),
(113, N'CTDL', N'C', N'Skip List có độ phức tạp tìm kiếm?', N'O(1)', N'O(log n)', N'O(n)', N'O(n log n)', N'B', N'GV009'),
(114, N'CTDL', N'C', N'Suffix Tree được dùng trong?', N'Pattern matching', N'Sorting', N'Graph coloring', N'Network flow', N'A', N'GV009'),
(115, N'CTDL', N'C', N'Fibonacci Heap có độ phức tạp decrease-key?', N'O(1) amortized', N'O(log n)', N'O(n)', N'O(n log n)', N'A', N'GV009'),
(116, N'CTDL', N'C', N'Van Emde Boas tree có độ phức tạp?', N'O(log log u)', N'O(log n)', N'O(n)', N'O(1)', N'A', N'GV009'),
(117, N'CTDL', N'C', N'Persistent Data Structure là gì?', N'Giữ lại version cũ sau modify', N'Lưu trên disk', N'Không thay đổi', N'Dùng nhiều bộ nhớ', N'A', N'GV009'),
(118, N'CTDL', N'C', N'Bloom Filter dùng để?', N'Kiểm tra membership xác suất', N'Sắp xếp chính xác', N'Lưu trữ chính xác', N'Tìm kiếm chính xác', N'A', N'GV009'),
(119, N'CTDL', N'C', N'Splay Tree tự điều chỉnh bằng?', N'Rotation', N'Color changing', N'Node splitting', N'Rehashing', N'A', N'GV009'),
(120, N'CTDL', N'C', N'Segment Tree dùng cho?', N'Range query', N'Point query', N'String matching', N'Graph traversal', N'A', N'GV009');

SET IDENTITY_INSERT BODE OFF;
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG GIAOVIEN_DANGKY (Chỉ CS2)
-- ================================================
INSERT INTO GIAOVIEN_DANGKY (MAGV, MALOP, MAMH, TRINHDO, NGAYTHI, LAN, SOCAUTHI, THOIGIAN) VALUES
(N'GV006', N'K24DTVT', N'MMTCB', N'A', '2024-12-03 09:00:00', 1, 20, 30),
(N'GV006', N'K24DTVT', N'CSDL', N'B', '2024-12-08 14:00:00', 1, 25, 40),
(N'GV009', N'K24DTVT', N'CTDL', N'C', '2024-12-12 10:00:00', 1, 30, 50),
(N'GV007', N'K24KT', N'CSDL', N'A', '2024-12-06 09:00:00', 1, 20, 30);
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG BANGDIEM (Chỉ CS2)
-- ================================================
INSERT INTO BANGDIEM (MASV, MAMH, LAN, NGAYTHI, DIEM) VALUES
(N'SV006', N'MMTCB', 1, '2024-12-03 09:00:00', 7.5),
(N'SV007', N'MMTCB', 1, '2024-12-03 09:00:00', 8.0),
(N'SV006', N'CSDL', 1, '2024-12-08 14:00:00', 9.0),
(N'SV008', N'CSDL', 1, '2024-12-06 09:00:00', 6.0),
(N'SV009', N'CSDL', 1, '2024-12-06 09:00:00', 7.0);
GO

PRINT 'Data inserted successfully for CS2!';
GO
