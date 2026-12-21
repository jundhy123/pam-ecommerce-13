# Fitur: Checkout (F08 Checkout Pesanan)

- **Kode Fungsi**: F08 Checkout Pesanan
- **Role**: Pelanggan
- **Pemilik**: Rouli Sibarani (`feat/belanja-pembayaran`)
- **Tabel Terkait**: `orders`, `order_items`

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| POST | `/api/v1/checkout` | Buat Pesanan Baru (Checkout) | Planned |
| POST | `/api/v1/checkout/calculate` | Hitung Total + Ongkir & Diskon | Planned |
