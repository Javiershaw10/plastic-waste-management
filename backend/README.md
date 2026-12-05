# Plastik Scan API

FastAPI backend untuk prediksi jenis plastik menggunakan checkpoint ResNet50
yang sudah tersedia. Backend tidak melatih ulang atau menyalin model.

## Menjalankan di Windows

Dari root repository:

```powershell
Set-Location .\backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -e ".[dev]"
python -m uvicorn app.main:app --reload
```

Server berjalan di `http://127.0.0.1:8000`. Endpoint dokumentasi tersedia di
`http://127.0.0.1:8000/docs`.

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
`0.15`.

## Tes

Dari folder `backend/`:

```powershell
pytest
```
