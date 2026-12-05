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

dataset = https://www.kaggle.com/datasets/aliefrahmanhakim/type-of-plastic-waste-dataset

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

Training mendukung tiga arsitektur (`custom_cnn`, `resnet50`, dan `mobilenet_v2`). Contoh training penuh:

```powershell
python -m plastic_waste_ml.train --model resnet50 --epochs 10
```

Progress bar terminal menampilkan batch, kecepatan, ETA, running loss, dan accuracy untuk train serta validasi. CUDA dipilih otomatis dan memakai mixed precision; pada CPU AMP dinonaktifkan. ResNet50 dan MobileNetV2 membekukan feature extractor, sementara Custom CNN tetap dilatih penuh. Batch size default 64 dan DataLoader menggunakan `num_workers=0`.

Untuk dry-run cepat, batasi batch train dan validasi per epoch. Untuk smoke test offline tanpa mengunduh bobot ImageNet, gunakan `--no-pretrained` (training normal menggunakan bobot pretrained secara default):

```powershell
python -m plastic_waste_ml.train --model resnet50 --epochs 1 --max-batches 5 --no-pretrained
```

Checkpoint terbaik dan pemetaan label disimpan di `ml/models/`, sedangkan riwayat setiap run disimpan di `ml/experiments/`. Evaluasi semua checkpoint pada seluruh `dataset/test` dan hasilkan confusion matrix serta tabel perbandingan:

```powershell
python -m plastic_waste_ml.evaluate
```

Evaluasi juga menyediakan `--max-batches` untuk dry-run. Hasilnya disimpan di `ml/reports/`; evaluasi penuh tidak membatasi jumlah batch.

### Aplikasi Android

Memerlukan Flutter SDK dan Android toolchain:

```powershell
cd mobile
flutter pub get
```

Model dapat dilatih dan dievaluasi melalui skrip di `plastic_waste_ml`; endpoint backend dan fitur aplikasi belum diimplementasikan.
