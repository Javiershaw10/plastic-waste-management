# Klasifikasi Sampah Plastik

Kerangka awal proyek aplikasi klasifikasi sampah plastik berbasis Deep Learning. Proyek mengikuti [PRD](./PRD.md) dan dipisahkan menjadi aplikasi Android Flutter, backend FastAPI, serta eksperimen model PyTorch.

## Struktur

```text
backend/                 Backend API FastAPI
  app/                   Paket aplikasi backend
  tests/                 Pengujian backend
dataset/
  train/                 Data training yang tersedia
  val/                   Data validasi yang tersedia
  test/                  Lokasi data pengujian
ml/
  experiments/           Eksperimen arsitektur model
  models/                Artefak model hasil training (diabaikan Git)
  reports/               Hasil evaluasi dan laporan
  src/plastic_waste_ml/  Paket eksperimen Deep Learning
mobile/                  Aplikasi Android Flutter
PRD.md                   Kebutuhan produk
```

Dataset diatur dalam empat kelas (HDPE, PET, PP, dan PS). Test set dibuat dengan pemilihan stratified berbasis grup sumber agar hasil augmentasi dari gambar sumber yang sama tidak tersebar antara test dan train/val.

## Persiapan lingkungan

### Backend

Gunakan Python 3.11 atau lebih baru:

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -e ".[dev]"
```

### Eksperimen Deep Learning

Jalankan dari direktori root proyek. Instalasi PyTorch dapat disesuaikan dengan perangkat keras yang digunakan:

```powershell
python -m pip install -r ml\requirements.txt
$env:PYTHONPATH = "ml\src"
```

Tinjau rencana pembagian test (dry-run), lalu jalankan pembagian satu kali:

```powershell
python -m plastic_waste_ml.prepare_test_split
python -m plastic_waste_ml.prepare_test_split --apply
```

Validasi seluruh gambar dalam ketiga split melalui dataloader:

```powershell
python -m plastic_waste_ml.verify_dataloader
```

Konfigurasi kelas, ukuran input, dan normalisasi bersama berada di `ml/src/plastic_waste_ml/config.py`. Transformasi validasi/inferensi deterministik dan augmentasi training berada di `preprocessing.py`.

### Aplikasi Android

Memerlukan Flutter SDK dan Android toolchain:

```powershell
cd mobile
flutter pub get
```

Tahap ini menyiapkan data dan preprocessing. Model belum dilatih; endpoint backend dan fitur aplikasi belum diimplementasikan.
