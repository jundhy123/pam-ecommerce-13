# Fitur: Invoice (F15 Unduh Invoice PDF)

- **Kode Fungsi**: F15 Unduh Invoice PDF
- **Role**: Pelanggan
- **Pemilik**: Margareth Chintia Sipahutar (`feat/pesanan-laporan`)
- **Tabel Terkait**: `orders`, `order_items`, `payments`

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| GET | `/api/v1/orders/{id}/invoice` | Generate & Download Invoice PDF Pesanan | Planned |
