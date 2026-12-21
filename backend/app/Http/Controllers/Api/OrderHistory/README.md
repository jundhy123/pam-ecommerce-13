# Fitur: OrderHistory (F12 Riwayat & Lacak Pesanan)

- **Kode Fungsi**: F12 Riwayat & Lacak Pesanan
- **Role**: Pelanggan
- **Pemilik**: Margareth Chintia Sipahutar (`feat/pesanan-laporan`)
- **Tabel Terkait**: `orders`, `order_items` (Tabel dari Rouli)

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| GET | `/api/v1/customer/orders` | Riwayat Pesanan Pelanggan | Planned |
| GET | `/api/v1/customer/orders/{id}` | Detail Status Pesanan Pelanggan | Planned |
| GET | `/api/v1/customer/orders/{id}/tracking` | Lacak Pengiriman Pesanan (Google SDK/Maps) | Planned |
