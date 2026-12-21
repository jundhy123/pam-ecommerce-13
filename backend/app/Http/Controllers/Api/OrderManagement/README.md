# Fitur: OrderManagement (F11 Kelola Status Pesanan)

- **Kode Fungsi**: F11 Kelola Status Pesanan
- **Role**: Admin
- **Pemilik**: Margareth Chintia Sipahutar (`feat/pesanan-laporan`)
- **Tabel Terkait**: `orders`, `order_items` (Tabel dari Rouli)

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| GET | `/api/v1/admin/orders` | Daftar Seluruh Pesanan Masuk | Planned |
| PUT | `/api/v1/admin/orders/{id}/status` | Update Status Pesanan (Diproses/Dikirim/Selesai) | Planned |
