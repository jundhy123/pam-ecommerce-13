# Backend - Laravel 13 REST API

Folder backend ini berisi API Service berbasis **Laravel 13** untuk aplikasi E-Commerce Kelompok 13.

## 📌 Penyesuaian Arsitektur Laravel 13

1. **Bootstrap & Middleware Registration (`bootstrap/app.php`)**:
   - Berbeda dari Laravel versi 10/lama, Laravel 13 menghapus `app/Http/Kernel.php` dan `app/Providers/RouteServiceProvider.php`.
   - Middleware kustom (seperti `CheckRole` Admin/Pelanggan & `FirebaseTokenVerify`) didaftarkan langsung pada file `bootstrap/app.php`:
     ```php
     ->withMiddleware(function (Middleware $middleware) {
         $middleware->alias([
             'role' => \App\Http\Middleware\CheckRole::class,
             'firebase.auth' => \App\Http\Middleware\VerifyFirebaseToken::class,
         ]);
     })
     ```

2. **API Routes (`routes/api/`)**:
   - File rute dipisah menjadi modul per fitur di `routes/api/*.php` untuk mencegah konflik `git merge`.
   - Eksekusi `php artisan install:api` akan membuat file `routes/api.php` dasar.

---

## 📂 Struktur Utama Backend

- `app/Http/Controllers/Api/<Fitur>/`: API Controller per fitur (Auth, Profile, Category, Product, dll.)
- `app/Http/Requests/<Fitur>/`: Validasi Form Request Laravel per fitur
- `app/Http/Resources/<Fitur>/`: JSON API Resources / Transformer per fitur
- `app/Services/<Fitur>/`: Layer Service untuk logika bisnis utama
- `app/Models/`: Model Eloquent (`User`, `Role`, `Category`, `Product`, `Address`, `Order`, `OrderItem`, `Payment`, `Review`)
- `app/Http/Middleware/`: Middleware role & Firebase auth
- `routes/api/`: File rute modular per fitur
- `database/`: Migration, Seeder, dan Factory per tabel
