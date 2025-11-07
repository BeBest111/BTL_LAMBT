-- ================================================
-- SCRIPT CHÈN DỮ LIỆU MẪU CHO SERVER 1 (CS1)
-- File: 02_INSERT_DATA_CS1.sql
-- Mục đích: Chèn dữ liệu cho cơ sở 1
-- Chạy trên: Server 1 (CS1) - Database: TN_CSDLPT_CS1
-- ================================================

USE TN_CSDLPT_CS1;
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
-- CHÈN DỮ LIỆU BẢNG KHOA (Chỉ CS1)
-- ================================================
INSERT INTO KHOA (MAKH, TENKH, MACS) VALUES
(N'KHMT', N'Khoa Khoa học máy tính', N'CS1'),
(N'CNTT', N'Khoa Công nghệ thông tin', N'CS1'),
(N'HTTT', N'Khoa Hệ thống thông tin', N'CS1');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG LOP (Chỉ CS1)
-- ================================================
INSERT INTO LOP (MALOP, TENLOP, MAKH) VALUES
(N'K24DTCN', N'Lớp D24CQCN01-N', N'CNTT'),
(N'K24KHDL', N'Lớp Khoa học dữ liệu', N'KHMT'),
(N'K24HTTT', N'Lớp Hệ thống thông tin', N'HTTT');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG GIAOVIEN (Chỉ CS1)
-- ================================================
INSERT INTO GIAOVIEN (MAGV, HO, TEN, HOCVI, MAKH) VALUES
(N'GV001', N'Nguyễn Văn', N'An', N'Thạc sĩ', N'CNTT'),
(N'GV002', N'Trần Thị', N'Bình', N'Tiến sĩ', N'KHMT'),
(N'GV003', N'Lê Văn', N'Cường', N'Thạc sĩ', N'HTTT'),
(N'GV004', N'Phạm Thị', N'Dung', N'Tiến sĩ', N'CNTT'),
(N'GV005', N'Hoàng Văn', N'Em', N'Thạc sĩ', N'KHMT');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG SINHVIEN (Chỉ CS1)
-- ================================================
INSERT INTO SINHVIEN (MASV, HO, TEN, NGAYSINH, DIACHI, MALOP, PASSWORD) VALUES
(N'K24DTCN137', N'Định Đức', N'Long', '2003-05-15', N'Hà Nội', N'K24DTCN', N'123456'),
(N'K24DTCN112', N'Vũ Tuân', N'Anh', '2003-08-20', N'Hà Nội', N'K24DTCN', N'123456'),
(N'K24DTCN209', N'Bùi Văn', N'Hiệp', '2003-03-10', N'Hà Nội', N'K24DTCN', N'123456'),
(N'K24DTCN120', N'Đặng Vương', N'Cường', '2003-11-25', N'Hà Nội', N'K24DTCN', N'123456'),
(N'SV001', N'Nguyễn Văn', N'A', '2003-01-15', N'123 Lê Lợi, Hà Nội', N'K24DTCN', N'123456'),
(N'SV002', N'Trần Thị', N'B', '2003-02-20', N'456 Trần Phú, Hà Nội', N'K24DTCN', N'123456'),
(N'SV003', N'Lê Văn', N'C', '2003-03-25', N'789 Nguyễn Huệ, Hà Nội', N'K24KHDL', N'123456'),
(N'SV004', N'Phạm Thị', N'D', '2003-04-10', N'321 Lý Thường Kiệt, Hà Nội', N'K24KHDL', N'123456'),
(N'SV005', N'Hoàng Văn', N'E', '2003-05-15', N'654 Hai Bà Trưng, Hà Nội', N'K24HTTT', N'123456');
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG BODE - MÔN MMTCB (Chỉ CS1)
-- ================================================
SET IDENTITY_INSERT BODE ON;
GO

INSERT INTO BODE (CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN, MAGV) VALUES
-- Câu hỏi trình độ A (Dễ)
(1, N'MMTCB', N'A', N'Giao thức nào thuộc tầng ứng dụng trong mô hình TCP/IP?', N'IP', N'TCP', N'HTTP', N'Ethernet', N'C', N'GV001'),
(2, N'MMTCB', N'A', N'Địa chỉ IP nào sau đây là địa chỉ private?', N'192.168.1.1', N'8.8.8.8', N'1.1.1.1', N'123.45.67.89', N'A', N'GV001'),
(3, N'MMTCB', N'A', N'Subnet mask /24 tương đương với giá trị nào?', N'255.255.0.0', N'255.255.255.0', N'255.0.0.0', N'255.255.255.255', N'B', N'GV001'),
(4, N'MMTCB', N'A', N'Giao thức nào dùng để gửi email?', N'POP3', N'SMTP', N'IMAP', N'FTP', N'B', N'GV001'),
(5, N'MMTCB', N'A', N'Port mặc định của HTTP là?', N'21', N'22', N'80', N'443', N'C', N'GV001'),
(6, N'MMTCB', N'A', N'DNS có chức năng gì?', N'Định tuyến', N'Phân giải tên miền', N'Mã hóa dữ liệu', N'Nén dữ liệu', N'B', N'GV001'),
(7, N'MMTCB', N'A', N'Thiết bị nào hoạt động ở tầng vật lý?', N'Router', N'Switch', N'Hub', N'Gateway', N'C', N'GV001'),
(8, N'MMTCB', N'A', N'IPv4 có độ dài bao nhiêu bit?', N'16', N'32', N'64', N'128', N'B', N'GV001'),
(9, N'MMTCB', N'A', N'Giao thức nào cung cấp kết nối tin cậy?', N'UDP', N'IP', N'TCP', N'ICMP', N'C', N'GV001'),
(10, N'MMTCB', N'A', N'DHCP có chức năng gì?', N'Cấp phát IP tự động', N'Định tuyến', N'Mã hóa', N'Nén dữ liệu', N'A', N'GV001'),

-- Câu hỏi trình độ B (Trung bình)
(11, N'MMTCB', N'B', N'Trong mô hình OSI, tầng nào đảm bảo truyền dữ liệu end-to-end?', N'Tầng Network', N'Tầng Transport', N'Tầng Session', N'Tầng Application', N'B', N'GV001'),
(12, N'MMTCB', N'B', N'Kỹ thuật NAT được sử dụng để làm gì?', N'Mã hóa dữ liệu', N'Chuyển đổi địa chỉ IP', N'Nén dữ liệu', N'Định tuyến', N'B', N'GV001'),
(13, N'MMTCB', N'B', N'Giao thức nào sử dụng cơ chế 3-way handshake?', N'UDP', N'TCP', N'ICMP', N'ARP', N'B', N'GV001'),
(14, N'MMTCB', N'B', N'VLAN được sử dụng để làm gì?', N'Tăng tốc độ mạng', N'Phân chia mạng logic', N'Mã hóa', N'Định tuyến động', N'B', N'GV001'),
(15, N'MMTCB', N'B', N'Giao thức định tuyến nào là distance-vector?', N'OSPF', N'RIP', N'BGP', N'IS-IS', N'B', N'GV001'),
(16, N'MMTCB', N'B', N'STP (Spanning Tree Protocol) được dùng để?', N'Định tuyến', N'Chống loop trong mạng switched', N'Cân bằng tải', N'Mã hóa', N'B', N'GV001'),
(17, N'MMTCB', N'B', N'MTU là gì?', N'Maximum Transmission Unit', N'Minimum Transfer Unit', N'Media Transfer Unit', N'Multiple Transmission Unit', N'A', N'GV001'),
(18, N'MMTCB', N'B', N'Giao thức nào hoạt động ở tầng 2 của OSI?', N'IP', N'TCP', N'Ethernet', N'HTTP', N'C', N'GV001'),
(19, N'MMTCB', N'B', N'QoS trong mạng máy tính là gì?', N'Chất lượng dịch vụ', N'Quản lý băng thông', N'Bảo mật', N'Định tuyến', N'A', N'GV001'),
(20, N'MMTCB', N'B', N'ICMP được sử dụng cho mục đích gì?', N'Truyền file', N'Gửi email', N'Kiểm tra kết nối mạng', N'Định tuyến', N'C', N'GV001'),

-- Câu hỏi trình độ C (Khó)
(21, N'MMTCB', N'C', N'Trong BGP, thuộc tính nào được ưu tiên cao nhất khi chọn đường đi?', N'AS-PATH', N'LOCAL_PREF', N'MED', N'ORIGIN', N'B', N'GV001'),
(22, N'MMTCB', N'C', N'MPLS hoạt động ở tầng nào trong mô hình OSI?', N'Tầng 2', N'Tầng 3', N'Giữa tầng 2 và 3', N'Tầng 4', N'C', N'GV002'),
(23, N'MMTCB', N'C', N'Trong OSPF, DR (Designated Router) được chọn dựa trên?', N'MAC address cao nhất', N'IP cao nhất', N'Router ID cao nhất', N'Priority cao nhất', N'D', N'GV002'),
(24, N'MMTCB', N'C', N'SDN (Software Defined Networking) tách biệt gì?', N'Hardware và software', N'Control plane và data plane', N'Router và switch', N'LAN và WAN', N'B', N'GV002'),
(25, N'MMTCB', N'C', N'TCP congestion control sử dụng thuật toán nào?', N'Dijkstra', N'Bellman-Ford', N'Slow start', N'DFS', N'C', N'GV002'),
(26, N'MMTCB', N'C', N'IPv6 có độ dài địa chỉ bao nhiêu bit?', N'32', N'64', N'128', N'256', N'C', N'GV002'),
(27, N'MMTCB', N'C', N'Kỹ thuật nào giúp tăng throughput trong TCP?', N'Window scaling', N'Checksum', N'Sequence number', N'Port number', N'A', N'GV002'),
(28, N'MMTCB', N'C', N'VPN sử dụng giao thức nào để mã hóa?', N'HTTP', N'FTP', N'IPSec', N'SMTP', N'C', N'GV002'),
(29, N'MMTCB', N'C', N'Multicast routing protocol nào sử dụng PIM?', N'IGMP', N'PIM-SM', N'DVMRP', N'MOSPF', N'B', N'GV002'),
(30, N'MMTCB', N'C', N'Load balancing trong mạng có thể được thực hiện ở tầng nào?', N'Chỉ tầng 4', N'Chỉ tầng 7', N'Cả tầng 4 và 7', N'Tầng 2', N'C', N'GV002');

SET IDENTITY_INSERT BODE OFF;
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG BODE - MÔN AVCB (Chỉ CS1)
-- ================================================
SET IDENTITY_INSERT BODE ON;
GO

INSERT INTO BODE (CAUHOI, MAMH, TRINHDO, NOIDUNG, A, B, C, D, DAP_AN, MAGV) VALUES
-- Câu hỏi trình độ A (Dễ)
(31, N'AVCB', N'A', N'What is the capital of Vietnam?', N'Hanoi', N'Ho Chi Minh City', N'Da Nang', N'Hue', N'A', N'GV004'),
(32, N'AVCB', N'A', N'How do you say "xin chào" in English?', N'Goodbye', N'Hello', N'Thank you', N'Sorry', N'B', N'GV004'),
(33, N'AVCB', N'A', N'Choose the correct verb: She ___ to school every day.', N'go', N'goes', N'going', N'gone', N'B', N'GV004'),
(34, N'AVCB', N'A', N'What is the plural of "child"?', N'childs', N'children', N'childes', N'child', N'B', N'GV004'),
(35, N'AVCB', N'A', N'Which word is a noun?', N'run', N'quickly', N'happy', N'book', N'D', N'GV004'),
(36, N'AVCB', N'A', N'Complete: I ___ a student.', N'am', N'is', N'are', N'be', N'A', N'GV004'),
(37, N'AVCB', N'A', N'What does "cat" mean in Vietnamese?', N'chó', N'mèo', N'gà', N'lợn', N'B', N'GV004'),
(38, N'AVCB', N'A', N'Choose the correct article: ___ apple', N'a', N'an', N'the', N'no article', N'B', N'GV004'),
(39, N'AVCB', N'A', N'How many days are in a week?', N'5', N'6', N'7', N'8', N'C', N'GV004'),
(40, N'AVCB', N'A', N'What is 2 + 2 in words?', N'three', N'four', N'five', N'six', N'B', N'GV004'),

-- Câu hỏi trình độ B (Trung bình)
(41, N'AVCB', N'B', N'Choose the correct tense: I ___ TV when she called.', N'watch', N'watched', N'was watching', N'have watched', N'C', N'GV004'),
(42, N'AVCB', N'B', N'Which sentence is correct?', N'He don''t like coffee', N'He doesn''t likes coffee', N'He doesn''t like coffee', N'He not like coffee', N'C', N'GV004'),
(43, N'AVCB', N'B', N'What is the comparative form of "good"?', N'gooder', N'better', N'more good', N'best', N'B', N'GV004'),
(44, N'AVCB', N'B', N'Choose the synonym of "happy":', N'sad', N'angry', N'joyful', N'tired', N'C', N'GV004'),
(45, N'AVCB', N'B', N'Complete the sentence: If I ___ rich, I would travel the world.', N'am', N'was', N'were', N'be', N'C', N'GV004'),
(46, N'AVCB', N'B', N'What is the past participle of "go"?', N'went', N'gone', N'going', N'goed', N'B', N'GV004'),
(47, N'AVCB', N'B', N'Choose the antonym of "difficult":', N'hard', N'easy', N'complicated', N'tough', N'B', N'GV004'),
(48, N'AVCB', N'B', N'Which is a modal verb?', N'run', N'can', N'happy', N'book', N'B', N'GV004'),
(49, N'AVCB', N'B', N'Complete: She has lived here ___ 2010.', N'for', N'since', N'in', N'at', N'B', N'GV004'),
(50, N'AVCB', N'B', N'What does "procrastinate" mean?', N'To hurry', N'To delay', N'To finish', N'To start', N'B', N'GV004'),

-- Câu hỏi trình độ C (Khó)
(51, N'AVCB', N'C', N'Identify the error: "Despite of the rain, we went out."', N'Despite of', N'the rain', N'we', N'went out', N'A', N'GV004'),
(52, N'AVCB', N'C', N'Which is the correct passive form: "They built this house in 1990"?', N'This house is built in 1990', N'This house was built in 1990', N'This house built in 1990', N'This house has built in 1990', N'B', N'GV004'),
(53, N'AVCB', N'C', N'Choose the correct phrase: "I wish I ___ speak Japanese."', N'can', N'could', N'will', N'am', N'B', N'GV004'),
(54, N'AVCB', N'C', N'What is the meaning of "serendipity"?', N'A happy accident', N'A sad event', N'A planned meeting', N'A disaster', N'A', N'GV004'),
(55, N'AVCB', N'C', N'Which sentence uses subjunctive mood?', N'I am happy', N'I suggest that he go', N'He goes to school', N'They are students', N'B', N'GV004'),
(56, N'AVCB', N'C', N'Identify the clause type: "Although it was raining, we went out."', N'Noun clause', N'Adverb clause', N'Adjective clause', N'Independent clause', N'B', N'GV004'),
(57, N'AVCB', N'C', N'What is a "euphemism"?', N'Direct language', N'Mild expression for harsh reality', N'Poetic language', N'Technical term', N'B', N'GV004'),
(58, N'AVCB', N'C', N'Choose the correct form: "Neither John nor his friends ___ ready."', N'is', N'are', N'was', N'been', N'B', N'GV004'),
(59, N'AVCB', N'C', N'What is the function of "nevertheless"?', N'To show cause', N'To show contrast', N'To show time', N'To show place', N'B', N'GV004'),
(60, N'AVCB', N'C', N'Identify the literary device: "The wind whispered through the trees."', N'Metaphor', N'Simile', N'Personification', N'Hyperbole', N'C', N'GV004');

SET IDENTITY_INSERT BODE OFF;
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG GIAOVIEN_DANGKY (Chỉ CS1)
-- ================================================
INSERT INTO GIAOVIEN_DANGKY (MAGV, MALOP, MAMH, TRINHDO, NGAYTHI, LAN, SOCAUTHI, THOIGIAN) VALUES
(N'GV001', N'K24DTCN', N'MMTCB', N'A', '2024-12-01 09:00:00', 1, 20, 30),
(N'GV001', N'K24DTCN', N'MMTCB', N'B', '2024-12-15 09:00:00', 2, 20, 30),
(N'GV004', N'K24DTCN', N'AVCB', N'A', '2024-12-05 14:00:00', 1, 15, 25),
(N'GV002', N'K24KHDL', N'MMTCB', N'C', '2024-12-10 10:00:00', 1, 25, 45);
GO

-- ================================================
-- CHÈN DỮ LIỆU BẢNG BANGDIEM (Chỉ CS1)
-- ================================================
INSERT INTO BANGDIEM (MASV, MAMH, LAN, NGAYTHI, DIEM) VALUES
(N'K24DTCN137', N'MMTCB', 1, '2024-12-01 09:00:00', 8.5),
(N'K24DTCN112', N'MMTCB', 1, '2024-12-01 09:00:00', 7.0),
(N'SV001', N'MMTCB', 1, '2024-12-01 09:00:00', 9.0),
(N'SV001', N'AVCB', 1, '2024-12-05 14:00:00', 8.0),
(N'SV002', N'AVCB', 1, '2024-12-05 14:00:00', 6.5);
GO

PRINT 'Data inserted successfully for CS1!';
GO
