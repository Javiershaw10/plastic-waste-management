# Plastik Scan

Frontend Flutter untuk aplikasi klasifikasi sampah plastik. UI mengikuti
`../DESIGN.md` dan menggunakan data demo; klasifikasi belum terhubung ke backend
atau model.

## Fitur demo

- Navigasi Home, Scan, Result, dan Learn.
- Pemilihan foto melalui galeri/kamera pada browser dan perangkat seluler.
- Kamera browser menampilkan pratinjau langsung; izinkan akses kamera saat diminta.
- Hasil klasifikasi PET contoh setelah tombol klasifikasi ditekan.
- Layout responsif untuk mobile, tablet, dan desktop.

## Menjalankan

Pastikan Flutter SDK tersedia, lalu jalankan dari folder `mobile/`:

```powershell
flutter pub get
flutter run -d chrome
```

Untuk Android, gunakan `flutter run` dengan emulator atau perangkat terhubung.
Kamera browser memerlukan izin kamera dan berjalan pada `localhost` atau koneksi HTTPS.
