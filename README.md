# PAM E-Commerce Kelompok 13

Tugas Besar 4232103 Pengembangan Aplikasi Mobile, Studi Kasus I. Aplikasi dirancang dengan Flutter, REST API Laravel 13, dan MySQL.

## Panduan pertama kali untuk anggota

1. Pastikan akun GitHub kamu sudah diundang sebagai collaborator dan undangannya sudah diterima.
2. Buka terminal VS Code, lalu ambil proyek.

   ```powershell
   git clone https://github.com/jundhy123/pam-ecommerce-13.git
   cd pam-ecommerce-13
   ```

3. Pilih satu perintah sesuai anggota. Jalankan saat branch lokal tersebut belum ada.

   | Anggota | Perintah |
   |---|---|
   | Jundhy | `git switch --track origin/feat/produk-katalog` |
   | Hanny | `git switch --track origin/feat/akun-profil` |
   | Rouli | `git switch --track origin/feat/belanja-pembayaran` |
   | Margareth | `git switch --track origin/feat/pesanan-laporan` |

4. Cek branch aktif dengan `git branch`. Tanda `*` menunjukkan branch yang sedang digunakan.
5. Mulai mengisi folder fitur sesuai pembagian tugas di atas.

Jika proyek sudah ada di komputer, buka folder proyek tersebut. Jalankan `git fetch origin`, lalu `git switch nama-branch` jika branch lokal sudah ada. Gunakan perintah pada tabel jika branch lokal belum ada.

## Pull dan push sehari-hari

Sebelum mulai bekerja, pastikan perubahan lokal sudah disimpan dalam commit jika ada. Contoh untuk Jundhy, anggota lain mengganti nama branch sesuai tabel.

```powershell
git switch feat/produk-katalog
git pull
```

Setelah mengerjakan fitur, cek perubahan lalu commit dan push.

```powershell
git status
git add .
git commit -m "Implementasi fitur kategori"
git push
```

Pastikan hanya file yang kamu maksud masuk commit. Jika ada konflik saat pull, koordinasikan penyelesaiannya dengan pemilik file terkait.

Untuk mengambil pembaruan yang sudah digabung ke `main`, jalankan dari branch fitur setelah menyimpan perubahan lokal.

```powershell
git fetch origin
git merge origin/main
```

Setelah fitur diuji, buat Pull Request di GitHub dengan **base** `main` dan **compare** branch fitur sendiri. Sertakan ringkasan dan hasil pengujian.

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
