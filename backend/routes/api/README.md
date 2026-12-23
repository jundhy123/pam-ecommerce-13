# Modular API Routes (Laravel 13)

File rute API dipisah per fitur di folder `routes/api/` untuk menghindari *merge conflict* pada file rute utama.

## Daftar File Rute Per Fitur

| File Rute | Fitur Terkait | Pemilik |
|---|---|---|
| `auth.php` | F01 Registrasi & Login | Hanny R. Sirait |
| `profile.php` | F02 Kelola Profil & Alamat | Hanny R. Sirait |
| `category.php` | F03 Kelola Kategori Produk | Jundhy |
| `product.php` | F04 Kelola Produk | Jundhy |
| `catalog.php` | F05 Katalog & F06 Detail Produk | Jundhy |
| `review.php` | F14 Ulasan & Rating | Jundhy |
| `checkout.php` | F07 Keranjang & F08 Checkout | Rouli Sibarani |
| `payment.php` | F09 Pembayaran & F10 Verifikasi | Rouli Sibarani |
| `order_admin.php` | F11 Kelola Status Pesanan | Margareth Chintia Sipahutar |
| `order_customer.php` | F12 Riwayat & Lacak Pesanan | Margareth Chintia Sipahutar |
| `invoice.php` | F15 Unduh Invoice PDF | Margareth Chintia Sipahutar |
| `dashboard.php` | F16 Dashboard Penjualan | Margareth Chintia Sipahutar |
| `notification.php` | F13 Notifikasi Push FCM | Hanny R. Sirait |

---

## 📌 Catatan Penyesuaian Laravel 13

1. **Perubahan dari Laravel Versi Lama**:
   - Di Laravel 13 (dan 11+), file `routes/api.php` tidak dibuat secara default saat inisialisasi awal. File `routes/api.php` secara resmi dibuat ketika memanggil command:
     ```bash
     php artisan install:api
     ```
   - Di Laravel 13, `RouteServiceProvider` sudah **dihapus**. Seluruh konfigurasi rute didaftarkan melalui `bootstrap/app.php` menggunakan method `withRouting()`.

2. **Cara Memuat File Rute Modular**:
   Semua file rute modular di folder `routes/api/*.php` ini di-load dari file `routes/api.php` utama (atau melalui `bootstrap/app.php` dengan opsi `then:`):

   *Contoh di `routes/api.php`*:
   ```php
   <?php

   use Illuminate\Support\Facades\Route;

   Route::prefix('v1')->group(function () {
       require __DIR__ . '/api/auth.php';
       require __DIR__ . '/api/profile.php';
       require __DIR__ . '/api/category.php';
       require __DIR__ . '/api/product.php';
       require __DIR__ . '/api/catalog.php';
       require __DIR__ . '/api/review.php';
       require __DIR__ . '/api/checkout.php';
       require __DIR__ . '/api/payment.php';
       require __DIR__ . '/api/order_admin.php';
       require __DIR__ . '/api/order_customer.php';
       require __DIR__ . '/api/invoice.php';
       require __DIR__ . '/api/dashboard.php';
       require __DIR__ . '/api/notification.php';
   });
   ```