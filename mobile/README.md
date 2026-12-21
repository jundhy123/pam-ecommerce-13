# Mobile - Flutter Application (Feature-First Architecture)

Folder mobile ini berisi aplikasi **Flutter** E-Commerce Kelompok 13.

## 📂 Struktur Folder Flutter (`lib/`)

```
lib/
├── core/                  # Core modules (API Client, Config, Theme, Utils, Local Storage, Router)
│   ├── api/               # HTTP Client & Interceptor Bearer Token
│   ├── config/            # Base URL, Constants, App Configuration
│   ├── router/            # GoRouter / App Navigation Routes
│   ├── storage/           # Token Session Manager & SQLite Database Helper
│   ├── theme/             # App Colors, Typography & Theme Data
│   ├── utils/             # Currency Format (Rupiah), Date Format, Validators
│   └── widgets/           # Global Reusable UI Components
├── features/              # Feature Modules (Feature-First Pattern)
│   ├── auth/              # F01 Registrasi & Login
│   ├── profile_address/   # F02 Kelola Profil & Alamat
│   ├── category/          # F03 Kelola Kategori Produk
│   ├── product/           # F04 Kelola Produk (Admin)
│   ├── catalog/           # F05 Katalog & Pencarian Produk
│   ├── product_detail/    # F06 Detail Produk
│   ├── cart/              # F07 Kelola Keranjang Belanja (SQLite)
│   ├── checkout/          # F08 Checkout Pesanan
│   ├── payment/           # F09 Pembayaran Pesanan
│   ├── payment_verification/ # F10 Verifikasi Pembayaran (Admin)
│   ├── order_management/  # F11 Kelola Status Pesanan (Admin)
│   ├── order_history/     # F12 Riwayat & Lacak Pesanan
│   ├── notification/      # F13 Notifikasi Push FCM
│   ├── review/            # F14 Ulasan & Rating Produk
│   ├── invoice/           # F15 Unduh Invoice PDF
│   └── dashboard/         # F16 Dashboard Penjualan (Admin)
└── shared/                # Shared Models & DTOs (User, OrderStatus, ProductSummary)
```

## 🏗️ Struktur Internal Setiap Fitur (`features/<fitur>/`)

- `data/`:
  - `models/`: Data Transfer Objects (DTO) & JSON Serialization
  - `repositories/`: Interface Implementations & Data Sources mapping
  - `datasources/`: Remote API Data Source & Local Data Source
- `presentation/`:
  - `pages/`: UI Screen / Page (`admin/` dan `customer/`)
  - `widgets/`: Reusable components khusus fitur tersebut
- `README.md`: Spesifikasi fitur, role, pemilik, dan rincian endpoint API.
