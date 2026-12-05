# Plastik Scan

Frontend Flutter untuk aplikasi klasifikasi sampah plastik. UI mengikuti
`../DESIGN.md` dan mengirim gambar ke backend FastAPI untuk klasifikasi ResNet50.

## Fitur demo

- Navigasi Home, Scan, Result, dan Learn.
- Pemilihan foto melalui galeri/kamera pada browser dan perangkat seluler.
- Kamera browser menampilkan pratinjau langsung; izinkan akses kamera saat diminta.
- Hasil klasifikasi aktual dari backend, termasuk status objek tidak dikenali.
- Status bukan plastik jika backend memakai checkpoint open-set lima kelas.
- Layout responsif untuk mobile, tablet, dan desktop.
- Gambar dikirim dalam memori melalui multipart upload dan tidak disimpan
  permanen oleh aplikasi.

## Menjalankan

Jalankan backend terlebih dahulu sesuai petunjuk di `../backend/README.md`.
Untuk Flutter Web, pastikan backend berjalan di `http://127.0.0.1:8000`. Backend
mengizinkan origin `localhost` dan `127.0.0.1` untuk pengembangan lokal.

Jalankan dari folder `mobile/`:

```powershell
flutter pub get
flutter run -d chrome
```

Untuk Android Emulator, jalankan backend dengan host `0.0.0.0`, lalu:

```powershell
flutter run -d <device-id> --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Untuk perangkat Android fisik, ganti `10.0.2.2` dengan alamat IP LAN komputer
yang menjalankan backend. Pastikan perangkat dan komputer berada di jaringan
yang sama. URL API dapat diubah lewat `--dart-define=API_BASE_URL=...`.
Kamera browser memerlukan izin kamera dan berjalan pada `localhost` atau koneksi HTTPS.
