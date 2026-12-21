# Fitur: Payment (F09 Pembayaran Pesanan)

- **Kode Fungsi**: F09 Pembayaran Pesanan
- **Role**: Pelanggan
- **Pemilik**: Rouli Sibarani (`feat/belanja-pembayaran`)
- **Tabel Terkait**: `payments`, `orders`

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| POST | `/api/v1/orders/{id}/payments` | Upload Bukti Transaksi Pembayaran | Planned |
| GET | `/api/v1/orders/{id}/payment-status` | Cek Status Pembayaran Pesanan | Planned |
