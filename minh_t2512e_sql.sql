USE master
GO

ALTER DATABASE ThuVien
SET SINGLE_USER
WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE ThuVien;
GO

CREATE DATABASE ThuVien;
GO

USE ThuVien;
GO

-- 1. Tạo bảng
CREATE TABLE DocGia (
    MaDG INT PRIMARY KEY IDENTITY(1,1),
    HoTen NVARCHAR(50) NOT NULL,
    Email VARCHAR(50) UNIQUE NOT NULL,
    Tuoi INT CHECK (Tuoi BETWEEN 10 AND 80)
);

CREATE TABLE Sach (
    MaSach INT PRIMARY KEY IDENTITY(11,1),
    TenSach NVARCHAR(50) NOT NULL,
    TheLoai NVARCHAR(50),
    SoLuongTon INT DEFAULT 0 CHECK (SoLuongTon >= 0)
);

CREATE TABLE PhieuMuon (
    MaPhieu INT PRIMARY KEY IDENTITY(21,1),
    MaDG INT,
    MaSach INT,
    NgayMuon DATE DEFAULT GETDATE(),

    CONSTRAINT FK_PhieuMuon_DocGia
    FOREIGN KEY (MaDG) REFERENCES DocGia(MaDG),

    CONSTRAINT FK_PhieuMuon_Sach
    FOREIGN KEY (MaSach) REFERENCES Sach(MaSach)
);

-- 2. Thêm dữ liệu
INSERT INTO dbo.DocGia
VALUES
(N'Phạm Quang Minh', 'minh@example.com', 25),
(N'Lê Sơn Hùng', 'hung@example.com', 40),
(N'Trần Sỹ Nam', 'nam@example.com', 15),
(N'Tạ Mạnh Chiến', 'chien@example.com', 70);

INSERT INTO dbo.Sach
VALUES
(N'Toán 12', N'Toán học', 5),
(N'Truyện Kiều', N'Văn học', 10),
(N'Đắc nhân tâm', N'Tâm lý', 2),
(N'Harry Potter', N'Tiểu thuyết', 25),
(N'Lập trình C', N'Tin học', 15),
(N'Playboy', N'Tạp chí', 30),
(N'Toeic test', N'Ngoại ngữ', 10),
(N'Cấu trúc dữ liệu', N'Tin học', 0),
(N'SQL Server Cơ bản', N'Tin học', 8),
(N'Lược sử thời gian', N'Khoa học', 12),
(N'Dế Mèn Phiêu Lưu Ký', N'Văn học', 5),
(N'Java Design Patterns', N'Tin học', 3);

INSERT INTO dbo.PhieuMuon (MaDG, MaSach)
VALUES
(1, 16),
(2, 13),
(3, 11),
(4, 17),
(1, 11),
(1, 15),
(1, 12),
(1, 18),
(1, 16),
(1, 22),
(1, 22);

-- Xem dữ liệu
SELECT * FROM dbo.DocGia;
SELECT * FROM dbo.Sach;
SELECT * FROM dbo.PhieuMuon;

-- 3. Tạo view
GO
CREATE VIEW vw_DanhSachMuonSach AS
SELECT
    p.MaPhieu AS [Mã phiếu],
    d.HoTen AS [Tên độc giả],
    s.TenSach AS [Tên sách],
    p.NgayMuon AS [Ngày mượn]
FROM dbo.DocGia d
JOIN dbo.PhieuMuon p
    ON d.MaDG = p.MaDG
JOIN dbo.Sach s
    ON s.MaSach = p.MaSach;
GO

SELECT * FROM vw_DanhSachMuonSach;

-- 4. Truy vấn có điều kiện
SELECT *
FROM dbo.Sach
WHERE TheLoai = N'Tin học'
AND SoLuongTon > 0;

-- 5. Truy vấn JOIN
SELECT DISTINCT
    d.HoTen AS [Tên độc giả],
    s.TenSach AS [Tên sách],
    p.NgayMuon AS [Ngày mượn]
FROM dbo.DocGia d
JOIN dbo.PhieuMuon p
    ON d.MaDG = p.MaDG
JOIN dbo.Sach s
    ON s.MaSach = p.MaSach;

-- 6. Trigger
GO
CREATE TRIGGER trg_GiamTonKho_KhiMuon
ON PhieuMuon
AFTER INSERT
AS
BEGIN
    UPDATE s
    SET s.SoLuongTon = s.SoLuongTon - 1
    FROM dbo.Sach s
    JOIN inserted i
        ON s.MaSach = i.MaSach;

    SELECT s.TenSach, s.SoLuongTon
    FROM dbo.Sach s
    JOIN inserted i
        ON s.MaSach = i.MaSach;
END;
GO

-- Test trigger
INSERT INTO dbo.PhieuMuon (MaDG, MaSach)
VALUES (1, 16);

-- 7. Stored Procedure
GO
CREATE PROCEDURE sp_DemSoLanMuonSach
    @MaDG INT,
    @TongSoLan INT OUTPUT
AS
BEGIN
    SELECT @TongSoLan = COUNT(*)
    FROM dbo.PhieuMuon
    WHERE MaDG = @MaDG;
END;
GO

-- 8. Gọi procedure
DECLARE @Tong INT;

EXEC sp_DemSoLanMuonSach
    @MaDG = 1,
    @TongSoLan = @Tong OUTPUT;

PRINT CONCAT(N'Tổng số lần mượn sách: ', @Tong);