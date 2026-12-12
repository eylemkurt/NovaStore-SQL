/* =====================================================================
   PROJE   : NovaStore E-Ticaret Veri Yönetim Sistemi
   VERİTABANI : NovaStoreDB (Microsoft SQL Server / T-SQL)
   İÇERİK  : Bölüm 1 - DDL (Tablolar)
             Bölüm 2 - DML (Örnek veri girişi)
             Bölüm 3 - DQL (Sorgular ve analizler)
             Bölüm 4 - İleri seviye nesneler (View, Backup)
   NOT     : Betik baştan sona tek seferde çalıştırılabilir (SSMS: F5).
             Veritabanı varsa silinip yeniden oluşturulur.
   ===================================================================== */


/* =====================================================================
   BÖLÜM 1: VERİ TABANI TASARIMI (DDL)
   ===================================================================== */

-- 1. Veri Tabanı Oluşturma ---------------------------------------------
USE master;
GO

-- Betik tekrar çalıştırılabilsin diye varsa önce eski veritabanını kaldırıyoruz
IF DB_ID('NovaStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

-- Türkçe karakterlerin (ç, ğ, ı, ö, ş, ü) varchar kolonlarda doğru
-- saklanması için Türkçe collation kullanıyoruz
CREATE DATABASE NovaStoreDB COLLATE Turkish_CI_AS;
GO

USE NovaStoreDB;
GO

-- 2. Tablolar ---------------------------------------------------------
-- Önce ana tablolar (Categories, Customers), sonra bağımlı tablolar
-- (Products, Orders, OrderDetails) oluşturulur.

-- A. Tablo: Categories (Kategoriler)
CREATE TABLE Categories (
    CategoryID   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);
GO

-- C. Tablo: Customers (Müşteriler)
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName   VARCHAR(50),
    City       VARCHAR(20),
    Email      VARCHAR(100) UNIQUE
);
GO

-- B. Tablo: Products (Ürünler)
CREATE TABLE Products (
    ProductID   INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price       DECIMAL(10,2),
    Stock       INT DEFAULT 0,
    CategoryID  INT,
    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO

-- D. Tablo: Orders (Siparişler)
CREATE TABLE Orders (
    OrderID     INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID  INT,
    OrderDate   DATETIME DEFAULT GETDATE(),
    TotalAmount DECIMAL(10,2),
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

-- E. Tablo: OrderDetails (Sipariş Detayları - Ara Tablo)
CREATE TABLE OrderDetails (
    DetailID  INT IDENTITY(1,1) PRIMARY KEY,
    OrderID   INT,
    ProductID INT,
    Quantity  INT,
    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO


/* =====================================================================
   BÖLÜM 2: VERİ GİRİŞİ (DML - INSERT)
   ===================================================================== */

-- Görev 1: 5 adet kategori ekleme
INSERT INTO Categories (CategoryName) VALUES
('Elektronik'),
('Giyim'),
('Kitap'),
('Kozmetik'),
('Ev ve Yaşam');
GO

-- Görev 2: Her kategoriye ait toplam 12 ürün ekleme
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
('Kablosuz Kulaklık',        1299.90,  35, 1),
('Akıllı Saat',              3499.00,  12, 1),
('Bluetooth Hoparlör',        899.50,   8, 1),
('Erkek Kot Pantolon',        749.99,  50, 2),
('Kadın Kışlık Mont',        2199.00,  15, 2),
('Spor Ayakkabı',            1599.00,  25, 2),
('Suç ve Ceza',               145.00,  60, 3),
('Sefiller',                  180.00,  18, 3),
('Nemlendirici Krem',         329.90,  40, 4),
('Mat Ruj',                   249.00,   5, 4),
('Çelik Tencere Seti',       1899.00,  10, 5),
('Pamuklu Nevresim Takımı',   999.00,  22, 5);
GO

-- Görev 3: 6 adet müşteri kaydı oluşturma
INSERT INTO Customers (FullName, City, Email) VALUES
('Ahmet Yılmaz',   'İstanbul', 'ahmet.yilmaz@example.com'),
('Ayşe Demir',     'Ankara',   'ayse.demir@example.com'),
('Mehmet Kaya',    'İzmir',    'mehmet.kaya@example.com'),
('Zeynep Çelik',   'Bursa',    'zeynep.celik@example.com'),
('Can Öztürk',     'Antalya',  'can.ozturk@example.com'),
('Elif Şahin',     'Eskişehir','elif.sahin@example.com');
GO

-- Görev 4: Farklı tarihlerde 10 sipariş ekleme
-- TotalAmount değeri, sipariş detayları girildikten sonra otomatik hesaplanacak
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2026-09-05 10:15:00', 0),
(2, '2026-09-18 14:30:00', 0),
(3, '2026-10-02 09:45:00', 0),
(1, '2026-10-14 19:20:00', 0),
(4, '2026-10-27 11:05:00', 0),
(5, '2026-11-03 16:40:00', 0),
(2, '2026-11-15 13:10:00', 0),
(6, '2026-11-22 20:55:00', 0),
(3, '2026-12-01 08:30:00', 0),
(1, '2026-12-08 17:25:00', 0);
GO

-- Görev 4 (devamı): Siparişlere ait sipariş detayları
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
(1,  1, 1),   -- Ahmet: Kablosuz Kulaklık
(1,  7, 2),   -- Ahmet: Suç ve Ceza
(2,  5, 1),   -- Ayşe: Kadın Kışlık Mont
(2,  9, 3),   -- Ayşe: Nemlendirici Krem
(3,  2, 1),   -- Mehmet: Akıllı Saat
(4, 11, 1),   -- Ahmet: Çelik Tencere Seti
(4,  6, 1),   -- Ahmet: Spor Ayakkabı
(5, 10, 2),   -- Zeynep: Mat Ruj
(5,  8, 1),   -- Zeynep: Sefiller
(6,  3, 2),   -- Can: Bluetooth Hoparlör
(6,  4, 1),   -- Can: Erkek Kot Pantolon
(7, 12, 1),   -- Ayşe: Pamuklu Nevresim Takımı
(8,  9, 1),   -- Elif: Nemlendirici Krem
(8,  7, 1),   -- Elif: Suç ve Ceza
(9,  1, 2),   -- Mehmet: Kablosuz Kulaklık
(10, 2, 1);   -- Ahmet: Akıllı Saat
GO

-- Siparişlerin toplam tutarını (TotalAmount) detaylardan hesaplayıp güncelleme
-- TotalAmount = Σ (Adet × Ürün Fiyatı)
UPDATE o
SET o.TotalAmount = t.Toplam
FROM Orders o
INNER JOIN (
    SELECT od.OrderID, SUM(od.Quantity * p.Price) AS Toplam
    FROM OrderDetails od
    INNER JOIN Products p ON p.ProductID = od.ProductID
    GROUP BY od.OrderID
) t ON t.OrderID = o.OrderID;
GO


/* =====================================================================
   BÖLÜM 3: SORGULAMA VE ANALİZ (DQL - SELECT ve JOIN)
   ===================================================================== */

-- 1. Temel Listeleme
-- Soru: Stok miktarı 20'den az olan ürünlerin adını ve stok miktarını,
--       stok miktarına göre AZALAN sırada listeleyin.
SELECT ProductName, Stock
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO

-- 2. Veri Birleştirme (JOIN)
-- Soru: Hangi müşteri, hangi tarihte sipariş vermiş?
--       (Müşteri Adı, Şehir, Sipariş Tarihi, Toplam Tutar)
SELECT
    c.FullName    AS MusteriAdi,
    c.City        AS Sehir,
    o.OrderDate   AS SiparisTarihi,
    o.TotalAmount AS ToplamTutar
FROM Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate;
GO

-- 3. Çoklu Birleştirme ve Detay Raporu
-- Soru: "Ahmet Yılmaz" isimli müşterinin aldığı ürünlerin isimlerini,
--       fiyatlarını ve kategorilerini listeleyin.
SELECT
    c.FullName     AS MusteriAdi,
    p.ProductName  AS UrunAdi,
    p.Price        AS Fiyat,
    cat.CategoryName AS Kategori
FROM Customers c
INNER JOIN Orders o        ON o.CustomerID  = c.CustomerID
INNER JOIN OrderDetails od ON od.OrderID    = o.OrderID
INNER JOIN Products p      ON p.ProductID   = od.ProductID
INNER JOIN Categories cat  ON cat.CategoryID = p.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz'
ORDER BY o.OrderDate;
GO

-- 4. Gruplama ve Aggregate Fonksiyonlar
-- Soru: Hangi kategoride toplam kaç adet ürünümüz var?
-- LEFT JOIN sayesinde hiç ürünü olmayan kategoriler de 0 ile listelenir.
SELECT
    cat.CategoryName     AS Kategori,
    COUNT(p.ProductID)   AS UrunSayisi
FROM Categories cat
LEFT JOIN Products p ON p.CategoryID = cat.CategoryID
GROUP BY cat.CategoryName
ORDER BY UrunSayisi DESC, Kategori;
GO

-- 5. Ciro Analizi
-- Soru: Her müşterinin şirkete kazandırdığı toplam ciro nedir?
--       En çok harcama yapandan en aza doğru sıralayın.
SELECT
    c.FullName          AS MusteriAdi,
    SUM(o.TotalAmount)  AS ToplamCiro
FROM Customers c
INNER JOIN Orders o ON o.CustomerID = c.CustomerID
GROUP BY c.FullName
ORDER BY ToplamCiro DESC;
GO

-- 6. Zaman Analizi
-- Soru: Bugünün tarihine göre siparişlerin üzerinden kaç gün geçtiğini hesaplayın.
SELECT
    o.OrderID,
    c.FullName                             AS MusteriAdi,
    o.OrderDate                            AS SiparisTarihi,
    DATEDIFF(DAY, o.OrderDate, GETDATE())  AS GecenGunSayisi
FROM Orders o
INNER JOIN Customers c ON c.CustomerID = o.CustomerID
ORDER BY GecenGunSayisi DESC;
GO


/* =====================================================================
   BÖLÜM 4: İLERİ SEVİYE VERİ TABANI NESNELERİ
   ===================================================================== */

-- 1. View (Görünüm) Oluşturma
-- Müşteri Adı, Sipariş Tarihi, Ürün Adı ve Adet bilgilerini tek tabloda getirir.
CREATE VIEW vw_SiparisOzet
AS
SELECT
    c.FullName    AS MusteriAdi,
    o.OrderDate   AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity   AS Adet
FROM Customers c
INNER JOIN Orders o        ON o.CustomerID = c.CustomerID
INNER JOIN OrderDetails od ON od.OrderID   = o.OrderID
INNER JOIN Products p      ON p.ProductID  = od.ProductID;
GO

-- View'in kullanımı
SELECT * FROM vw_SiparisOzet
ORDER BY SiparisTarihi;
GO

-- 2. Yedekleme (Backup)
-- NOT: C:\Yedek\ klasörü önceden oluşturulmuş olmalı ve SQL Server
--      servis hesabının bu klasöre yazma izni bulunmalıdır.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH FORMAT,
     NAME = 'NovaStoreDB - Tam Yedek';
GO
