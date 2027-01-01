# WFASH splash

Pratinjau animasi tersedia di [preview.gif](preview.gif). GIF berulang untuk memudahkan peninjauan. Timeline Rive **WFASH Intro** berjalan sekali selama 5,15 detik dan berakhir pada layar hitam.

## Sumber

- `scene.rml` berisi artboard 390 × 844, bentuk vektor, grup yang dapat diedit, dan keyframe.
- `rive.yaml` adalah konfigurasi proyek Rive CLI.
- `generate.py` menghasilkan ulang `scene.rml`. Jalankan dengan Python, paket `fonttools`, serta font Georgia dan Arial bawaan Windows. File RML yang sudah tersedia dapat digunakan tanpa menjalankan generator.

## Ekspor

Dengan Rive CLI resmi terpasang, jalankan dari folder ini.

```powershell
rive login
rive . --verify
rive . --publish=local
```

Ekspor lokal memerlukan sesi login Rive. CLI menampilkan lokasi berkas hasil ekspor. Untuk menggunakannya di Flutter, salin berkas `.riv` ke `mobile/assets/animations/` dan daftarkan aset tersebut di `pubspec.yaml`. Putar artboard `WFASH Splash` dengan animasi `WFASH Intro` sekali. Aplikasi perlu membuka halaman login setelah animasi selesai.

## Urutan

1. Karakter masuk dan dua pakaian terlihat.
2. Kepala dan pandangan berganti arah, tanda tanya muncul.
3. Tangan kanan bergerak menuju jaket dan pakaian berayun.
4. Garis emas lewat saat ruang berganti menjadi hitam.
5. Identitas WFASH muncul, lalu memudar ke hitam.
