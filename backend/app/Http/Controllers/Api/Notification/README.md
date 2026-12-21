# Fitur: Notification (F13 Notifikasi Push FCM, opsional)

- **Kode Fungsi**: F13 Notifikasi Push FCM (opsional)
- **Role**: Admin, Pelanggan
- **Pemilik**: Hanny R. Sirait (`feat/akun-profil`)
- **Tabel Terkait**: `users` / Notification logs

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| POST | `/api/v1/notifications/fcm-token` | Simpan FCM Device Token User | Planned |
| GET | `/api/v1/notifications` | Daftar Notifikasi Akun User | Planned |
| POST | `/api/v1/admin/notifications/send` | Kirim Broadcast Notifikasi (Admin) | Planned |
