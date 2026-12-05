# Plastik Scan API

FastAPI backend untuk prediksi jenis plastik menggunakan checkpoint ResNet50
yang sudah tersedia. Backend tidak melatih model; eksperimen dan retraining
dilakukan melalui skrip di `ml/`.

## Menjalankan di Windows

Dari root repository:

```powershell
Set-Location .\backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -e ".[dev]"
python -m uvicorn app.main:app --reload --host 0.0.0.0
```

Server berjalan di port `8000`. Endpoint dokumentasi tersedia di
`http://127.0.0.1:8000/docs`. Binding ke `0.0.0.0` diperlukan agar Android
emulator atau perangkat di LAN dapat menjangkau server.

Checkpoint dibaca langsung dari
`..\ml\models\resnet50_best.pth`, dengan urutan kelas yang diverifikasi dari
checkpoint dan `resnet50_classes.json`. Jalankan Uvicorn dari folder
`backend/` seperti contoh di atas. Model dimuat satu kali saat aplikasi mulai.
Jika file model atau metadata tidak ditemukan/tidak cocok, aplikasi gagal
memulai dengan error yang jelas.

## Endpoint

- `GET /health` — status backend dan status model yang sudah dimuat.
- `POST /predict` — unggah gambar menggunakan multipart field `file`.

Contoh PowerShell:

```powershell
curl.exe http://127.0.0.1:8000/health
curl.exe -F "file=@D:\path\to\plastic.jpg" http://127.0.0.1:8000/predict
```

File gambar hanya dibaca dalam buffer request, tidak disimpan sebagai file
permanen. Batas upload adalah 10 MB. Klasifikasi mengembalikan `unknown` jika
confidence tertinggi di bawah `0.55` atau selisih dua skor tertinggi di bawah
`0.15`. Jika model open-set memprediksi kelas `NON_PLASTIC` dengan skor yang
melewati ambang tersebut, respons berstatus `non_plastic`; jika tidak, respons
berstatus `recognized` atau `unknown`.

Model empat kelas tetap menjadi default. Setelah melatih dan mengevaluasi
checkpoint lima kelas sesuai petunjuk root `README.md`, aktifkan dengan memilih
artefaknya sebelum menjalankan Uvicorn:

```powershell
$env:RESNET50_MODEL_ARTIFACT = "resnet50_open_set"
python -m uvicorn app.main:app --reload --host 0.0.0.0
```

Hapus variabel tersebut atau set ke `resnet50` untuk kembali memakai checkpoint
empat kelas. Jangan aktifkan model open-set sebelum checkpoint dan
`resnet50_open_set_classes.json` tersedia.

Untuk origin web non-localhost saat deployment, atur `CORS_ALLOWED_ORIGINS`
sebagai daftar origin dipisahkan koma. Flutter Web lokal di `localhost` atau
`127.0.0.1` diizinkan secara default.

## Tes

Dari folder `backend/`:

```powershell
pytest
```
