# PAM E-Commerce Kelompok 13

Tugas Besar 4232103 Pengembangan Aplikasi Mobile, Studi Kasus I. Aplikasi dirancang dengan Flutter, REST API Laravel 13, dan MySQL.

## Struktur

- `backend/` aplikasi Laravel. Controller, request, resource, dan service dikelompokkan per fitur.
- `mobile/` kerangka Flutter dengan struktur feature-first.
- `database/` skema, data contoh, dan ekspor SQL untuk pengumpulan.
- `docs/` laporan, API, ERD, matriks keterlacakan, dan tangkapan layar.
- `.github/` pembagian pemilik file dan template pull request.

## Pembagian tugas

| Pemilik | Branch | Fitur |
|---|---|---|
| Hanny R. Sirait | `feat/akun-profil` | F01, F02, F13 |
| Jundhy | `feat/produk-katalog` | F03, F04, F05, F06, F14 |
| Rouli Sibarani | `feat/belanja-pembayaran` | F07, F08, F09, F10 |
| Margareth Chintia Sipahutar | `feat/pesanan-laporan` | F11, F12, F15, F16 |

F13 bersifat opsional. Rincian layar, rute, dan data terkait tercatat di [matriks fitur](docs/traceability/matriks-fitur.md).

## Bagian Jundhy

Kerjakan kategori, produk, katalog, detail produk, dan ulasan di folder fitur masing-masing. Pada backend, F05 dan F06 berbagi modul `Catalog` dan `catalog.php`. Model dan migration kategori, produk, serta ulasan mengikuti pembagian tabel di `backend/database/README.md`.

## Alur kerja Git

Gunakan branch sesuai pembagian tugas. Koordinasikan perubahan file bersama seperti konfigurasi aplikasi, model lintas fitur, dan dokumentasi utama. Gunakan template pull request untuk mencatat fitur dan hasil pengujian.

## Status kerangka

Folder dan README menyiapkan tempat implementasi. Aplikasi Flutter masih perlu diinisialisasi saat mulai mengerjakan aplikasi. Rute modular backend perlu dihubungkan ke aplikasi Laravel saat implementasi. Endpoint dalam dokumentasi berstatus rencana sampai diuji.
