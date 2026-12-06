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

Dataset plastik yang tersedia diatur dalam empat kelas (HDPE, PET, PP, dan PS). Mode open-set opsional menambahkan kelas `NON_PLASTIC` agar model dapat belajar menolak gambar di luar empat kelas plastik tersebut.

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

#### Menyiapkan model untuk menolak objek nonplastik

Model empat kelas lama tetap menjadi default. Untuk melatih model ResNet50 open-set, sediakan gambar beragam yang bukan plastik pada `dataset/train/NON_PLASTIC` dan `dataset/val/NON_PLASTIC`. Sertakan contoh wajah dan berbagai objek lain, bukan hanya satu jenis objek. Gambar untuk test harus berasal dari sumber berbeda dari train/val.

Setelah data train/val tersedia, rencanakan lalu pindahkan grup sumber terpilih ke `dataset/test/NON_PLASTIC`:

```powershell
python -m plastic_waste_ml.prepare_test_split --include-non-plastic
python -m plastic_waste_ml.prepare_test_split --include-non-plastic --apply
python -m plastic_waste_ml.verify_dataloader --include-non-plastic
```

Latih dan evaluasi model open-set secara terpisah. Checkpoint ini tidak menimpa model empat kelas yang sedang digunakan:

```powershell
python -m plastic_waste_ml.train --model resnet50 --include-non-plastic --epochs 10
python -m plastic_waste_ml.evaluate --model resnet50 --include-non-plastic
```

Jika training terhenti, lanjutkan dari bobot checkpoint terbaik yang tersimpan dengan `--resume`. Nilai `--epochs` tetap merupakan jumlah epoch total; misalnya checkpoint epoch 8 dengan `--epochs 10` akan melanjutkan dari epoch 9. Opsi ini memuat bobot model, tetapi optimizer dan scheduler dimulai ulang karena statusnya tidak disimpan:

```powershell
python -m plastic_waste_ml.train --model resnet50 --include-non-plastic --epochs 10 --resume
```

Jalankan perintah langsung tersebut dari root proyek; skrip `ml\run_open_set_training.ps1` memang menolak checkpoint yang sudah ada agar tidak tertimpa tanpa sengaja.

Training open-set memberi bobot loss berbanding terbalik dengan jumlah gambar per kelas agar kelas NON_PLASTIC yang lebih besar tidak mendominasi. Evaluasi test tetap diperlukan untuk memeriksa precision dan recall tiap kelas.
Evaluasi open-set menulis metrik precision/recall/F1 per kelas ke `ml/reports/open_set/`.

Pada komputer Windows dengan PyTorch/CUDA yang sesuai, jalankan `.\ml\run_open_set_training.ps1` dari PowerShell root proyek. Skrip memeriksa GPU dan folder dataset, memvalidasi gambar, lalu menjalankan training serta evaluasi. Untuk komputer tanpa GPU, training CPU dapat berlangsung sangat lama.

Backend menggunakan checkpoint open-set `ml/models/resnet50_open_set_best.pth` secara default setelah dievaluasi. Untuk kembali menggunakan checkpoint empat kelas, atur `RESNET50_MODEL_ARTIFACT=resnet50` sebelum menjalankan backend.

#### Deploy web dan backend melalui Vercel

Repository ini menyiapkan satu proyek Vercel: Flutter Web dibangun sebagai situs statis dan FastAPI dijalankan sebagai Python Function. Root proyek Vercel harus tetap di root repository. Saat mengimpor repository di Vercel, pilih branch produksi yang diinginkan; `vercel.json` menjalankan `scripts/vercel-build.sh`, yang membangun `mobile/build/web` dan memakai domain deployment Vercel sebagai URL API.

Checkpoint open-set dilacak dengan Git LFS. Build Vercel memerlukan environment variable `GITHUB_TOKEN` berisi fine-grained GitHub token dengan akses **Contents: Read-only** ke repository agar dapat mengambil bobot LFS. Tambahkan token hanya di Vercel Project Settings → Environment Variables untuk Preview dan Production; jangan commit atau membagikannya. Setelah Git LFS terpasang, commit file konfigurasi dan artefak model berikut bersama perubahan deployment:

```powershell
git add .gitattributes .gitignore .python-version pyproject.toml vercel.json api scripts README.md
git add -f ml\models\resnet50_open_set_best.pth ml\models\resnet50_open_set_classes.json
git commit -m "Configure Vercel deployment"
git push origin main
```

Jika log Vercel menampilkan `batch response: Not Found`, pastikan token memiliki akses ke repository yang tepat dan upload objek model dari terminal lokal:

```powershell
git lfs push origin main
```

Kemudian redeploy setelah perubahan environment variable tersimpan.

Di Vercel, impor repository GitHub tersebut dan aktifkan dukungan **Large Functions** bila tersedia pada akun. Bundle Python memuat PyTorch CPU dan checkpoint model; batas standar Function dapat terlampaui. Build mengambil checkpoint melalui endpoint Git LFS repository dan mengunduh Flutter SDK stabil yang dipin di `scripts/vercel-build.sh`. Periksa deployment log untuk memastikan Git LFS mengambil bobot penuh, lalu verifikasi `/health` dan coba klasifikasi dari situs.

### Aplikasi Android

Memerlukan Flutter SDK dan Android toolchain:

```powershell
cd mobile
flutter pub get
```

Frontend Flutter berkomunikasi dengan FastAPI di `backend/`; petunjuk menjalankan keduanya tersedia di `mobile/README.md` dan `backend/README.md`.
