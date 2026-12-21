# Matriks keterlacakan F01–F16

Nama layar dan endpoint merupakan rencana awal. Sesuaikan dengan implementasi dan kesepakatan tim.

| Fungsi | Role | Layar Flutter | Endpoint API | Data terkait | Pemilik |
|---|---|---|---|---|---|
| F01 Registrasi & Login | Admin, Pelanggan | Login, Registrasi | /api/v1/auth/* (`auth.php`) | users, roles | Hanny R. Sirait |
| F02 Kelola Profil & Alamat | Pelanggan | Profil, Alamat | /api/v1/profile, /api/v1/addresses (`profile.php`) | users, addresses | Hanny R. Sirait |
| F03 Kelola Kategori Produk | Admin | Daftar dan Form Kategori | /api/v1/categories (`category.php`) | categories | Jundhy |
| F04 Kelola Produk | Admin | Daftar dan Form Produk | /api/v1/products (`product.php`) | products, categories | Jundhy |
| F05 Katalog & Pencarian Produk | Pelanggan | Katalog dan Pencarian | /api/v1/catalog/products (`catalog.php`) | products, categories | Jundhy |
| F06 Detail Produk | Pelanggan | Detail Produk | /api/v1/catalog/products/{id} (`catalog.php`) | products, reviews | Jundhy |
| F07 Kelola Keranjang Belanja | Pelanggan | Keranjang | Lokal SQLite, terkait checkout (`checkout.php`) | SQLite lokal, products | Rouli Sibarani |
| F08 Checkout Pesanan | Pelanggan | Checkout | /api/v1/checkout (`checkout.php`) | orders, order_items, addresses | Rouli Sibarani |
| F09 Pembayaran Pesanan | Pelanggan | Pembayaran | /api/v1/payments (`payment.php`) | payments, orders | Rouli Sibarani |
| F10 Verifikasi Pembayaran | Admin | Verifikasi Pembayaran | /api/v1/payments (`payment.php`) | payments, orders | Rouli Sibarani |
| F11 Kelola Status Pesanan | Admin | Kelola Pesanan | /api/v1/admin/orders (`order_admin.php`) | orders, order_items | Margareth Chintia Sipahutar |
| F12 Riwayat & Lacak Pesanan | Pelanggan | Riwayat dan Detail Pesanan | /api/v1/orders (`order_customer.php`) | orders, order_items | Margareth Chintia Sipahutar |
| F13 Notifikasi Push (opsional) | Admin, Pelanggan | Notifikasi | Belum ditentukan (`notification.php`) | orders, payments | Hanny R. Sirait |
| F14 Ulasan & Rating Produk | Pelanggan | Daftar dan Form Ulasan | /api/v1/products/{id}/reviews (`review.php`) | reviews, order_items, orders | Jundhy |
| F15 Unduh Invoice PDF | Pelanggan | Invoice | /api/v1/invoices (`invoice.php`) | orders, order_items, payments | Margareth Chintia Sipahutar |
| F16 Dashboard Penjualan | Admin | Dashboard | /api/v1/admin/dashboard (`dashboard.php`) | orders, order_items, payments, products | Margareth Chintia Sipahutar |
