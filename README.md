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

Dataset yang sudah ada tidak dipindahkan atau diubah. Folder `dataset/test` disiapkan untuk pembagian data pengujian terpisah sesuai PRD.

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
```

### Aplikasi Android

Memerlukan Flutter SDK dan Android toolchain:

```powershell
cd mobile
flutter pub get
```

Tahap ini hanya menyiapkan struktur dan konfigurasi awal. Endpoint backend, pipeline data/model, dan fitur aplikasi belum diimplementasikan.
