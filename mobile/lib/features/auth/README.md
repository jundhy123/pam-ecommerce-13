# Fitur: Auth (F01 Registrasi & Login)

- **Kode Fungsi**: F01 Registrasi & Login
- **Role**: Admin, Pelanggan
- **Pemilik**: Hanny R. Sirait (`feat/akun-profil`)

## Layar Flutter (Presentation)
- `LoginPage`: Form login email/password & tombol Google Sign-In SDK.
- `RegisterPage`: Form registrasi akun pelanggan baru.

## Endpoint API Terkait

| Method | Endpoint | Deskripsi | Status |
|---|---|---|---|
| POST | `/api/v1/auth/register` | Registrasi Akun Baru | Planned |
| POST | `/api/v1/auth/login` | Login Email & Password | Planned |
| POST | `/api/v1/auth/firebase-login` | Authentication Token Firebase/Google | Planned |
| POST | `/api/v1/auth/logout` | Revoke Session Token | Planned |
