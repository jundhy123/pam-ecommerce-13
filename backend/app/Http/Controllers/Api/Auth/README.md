# Fitur: Auth (F01 Registrasi & Login)

- **Kode Fungsi**: F01 Registrasi & Login
- **Role**: Admin, Pelanggan
- **Pemilik**: Hanny R. Sirait (`feat/akun-profil`)
- **Tabel Terkait**: `users`, `roles`

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| POST | `/api/v1/auth/register` | Registrasi Akun Pelanggan | Planned |
| POST | `/api/v1/auth/login` | Login Email/Password (Admin & Pelanggan) | Planned |
| POST | `/api/v1/auth/firebase-login` | Login via Google SDK / Firebase Token | Planned |
| POST | `/api/v1/auth/logout` | Logout & Revoke Sanctum Token | Planned |
