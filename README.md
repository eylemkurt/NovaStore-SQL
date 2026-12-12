# 🛒 NovaStore E-Ticaret Veri Yönetim Sistemi

**NovaStore** adlı e-ticaret sitesi için Microsoft SQL Server üzerinde tasarlanmış ilişkisel veritabanı projesi.
Ürünler, müşteriler ve siparişler için tablo tasarımı (DDL), örnek veri girişi (DML), raporlama sorguları (DQL),
bir **View** ve **yedekleme** komutu içerir.

## 📁 Proje Yapısı

```
├── EylemKurt_NovaStore_Proje.sql    # Tüm adımları içeren tek SQL dosyası
├── EylemKurt_NovaStore_Proje.docx   # Kodlar, sorgu çıktıları ve açıklamalardan oluşan rapor
├── EylemKurt_NovaStore_Proje.png    # Tabloların ilişkisel yapısı (ER diyagramı)
└── gorseller/                   # Tabloların ve sorgu sonuçlarının ekran görüntüleri
```

## 🗂️ Veritabanı Tasarımı

![ER Diyagramı](EylemKurt_NovaStore_Proje.png)

| Tablo | Açıklama | Önemli Kısıtlar |
|---|---|---|
| `Categories` | Ürün kategorileri | `CategoryID` PK (IDENTITY), `CategoryName` NOT NULL |
| `Products` | Ürünler | `Stock` DEFAULT 0, `CategoryID` → Categories FK |
| `Customers` | Müşteriler | `Email` UNIQUE |
| `Orders` | Siparişler | `OrderDate` DEFAULT GETDATE(), `CustomerID` → Customers FK |
| `OrderDetails` | Sipariş detayları (ara tablo) | `OrderID` → Orders FK, `ProductID` → Products FK |

**İlişkiler:** Categories 1–N Products · Customers 1–N Orders · Orders 1–N OrderDetails · Products 1–N OrderDetails

## 🚀 Çalıştırma

```bash
git clone https://github.com/eylemkurt/NovaStore-SQL.git
```


1. SQL Server Management Studio (SSMS) veya Azure Data Studio'yu açın.
2. `EylemKurt_NovaStore_Proje.sql` dosyasını açıp tamamını çalıştırın (**F5**).
3. Betik `NovaStoreDB` veritabanını sıfırdan oluşturur, verileri ekler ve tüm sorguları çalıştırır.

> **Not:** Son adımdaki yedekleme komutu için `C:\Yedek\` klasörünün önceden oluşturulmuş olması gerekir.
> Betik tekrar tekrar çalıştırılabilir; mevcut `NovaStoreDB` varsa silinip yeniden oluşturulur.

## 📊 Örnek Veri

| Tablo | Kayıt |
|---|---|
| Categories | 5 (Elektronik, Giyim, Kitap, Kozmetik, Ev ve Yaşam) |
| Products | 12 |
| Customers | 6 |
| Orders | 10 (Eylül–Aralık 2026, farklı tarihler) |
| OrderDetails | 16 |

`Orders.TotalAmount` değerleri sipariş detaylarından (**Adet × Fiyat**) `UPDATE` ile otomatik hesaplanır.

## 🔍 Sorgular ve Raporlar

| # | Rapor | Kullanılan Yapılar |
|---|---|---|
| 1 | Stoğu 20'den az olan ürünler (azalan sırada) | `SELECT`, `WHERE`, `ORDER BY` |
| 2 | Hangi müşteri hangi tarihte sipariş vermiş | `INNER JOIN` |
| 3 | Ahmet Yılmaz'ın aldığı ürünler, fiyatları ve kategorileri | 5 tablolu zincirleme `JOIN` |
| 4 | Kategori bazında ürün sayısı | `LEFT JOIN`, `GROUP BY`, `COUNT()` |
| 5 | Müşteri bazında toplam ciro | `SUM()`, `GROUP BY`, `ORDER BY` |
| 6 | Siparişlerin üzerinden geçen gün sayısı | `DATEDIFF()`, `GETDATE()` |
| V | `vw_SiparisOzet` görünümü | `CREATE VIEW` |
| B | `C:\Yedek\` klasörüne tam yedek | `BACKUP DATABASE` |

### Örnek Çıktılar

**Müşteri bazında toplam ciro (Sorgu 5)**

![Ciro Analizi](gorseller/s5_musteri_ciro.png)

**Ahmet Yılmaz'ın aldığı ürünler (Sorgu 3)**

![Detay Raporu](gorseller/s3_ahmet_urunleri.png)

Tüm sorgu çıktıları [`gorseller/`](gorseller) klasöründe ve Word raporunda yer almaktadır.

## 🛠️ Kullanılan Teknolojiler

- Microsoft SQL Server 2022 (T-SQL)
- SQL Server Management Studio

## 👤 Geliştirici

**Eylem Kurt** · GitHub: [@eylemkurt](https://github.com/eylemkurt)

---
Bu proje, Veri Tabanı ve SQL eğitimi kapsamında hazırlanmıştır.
