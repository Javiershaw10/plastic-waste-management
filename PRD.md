# Product Requirements Document (PRD)

## Aplikasi Klasifikasi Sampah Plastik Berbasis Deep Learning

**Versi:** 1.0\
**Status:** Draft\
**Platform:** Android\
**Teknologi utama:** PyTorch, FastAPI, Flutter

------------------------------------------------------------------------

## 1. Deskripsi Aplikasi

Aplikasi Klasifikasi Sampah Plastik Berbasis Deep Learning adalah
aplikasi Android yang membantu pengguna mengenali jenis sampah plastik
melalui gambar.

Pengguna dapat mengambil foto menggunakan kamera atau memilih gambar
dari galeri. Gambar tersebut akan dikirim ke backend untuk diproses oleh
model Deep Learning. Aplikasi kemudian menampilkan hasil prediksi berupa
jenis plastik, deskripsi, karakteristik, dan informasi umum mengenai
daur ulang.

Pada versi awal, aplikasi hanya mengklasifikasikan empat jenis plastik:

-   **HDPE** --- High-Density Polyethylene
-   **PET** --- Polyethylene Terephthalate
-   **PP** --- Polypropylene
-   **PS** --- Polystyrene

Proyek ini juga mencakup proses pengembangan dan evaluasi beberapa model
Deep Learning untuk menentukan model yang paling sesuai digunakan pada
aplikasi.

## 2. Problem Statement

Sampah plastik memiliki berbagai jenis bahan yang tidak selalu mudah
dibedakan hanya melalui pengamatan visual. Pengguna awam mungkin
kesulitan mengenali jenis plastik dan memahami informasi dasar mengenai
karakteristik serta daur ulangnya.

Diperlukan aplikasi yang dapat membantu pengguna mengidentifikasi jenis
sampah plastik berdasarkan gambar. Untuk itu, proyek ini menggunakan
Deep Learning sebagai metode klasifikasi gambar.

Hasil klasifikasi merupakan prediksi model dan bukan jaminan
identifikasi material yang sepenuhnya akurat.

## 3. Goals

Tujuan pengembangan proyek ini adalah:

1.  Membuat aplikasi Android yang dapat mengklasifikasikan gambar sampah
    plastik ke dalam empat kategori: HDPE, PET, PP, dan PS.
2.  Mengembangkan model Deep Learning menggunakan PyTorch untuk
    melakukan klasifikasi gambar.
3.  Membandingkan beberapa arsitektur model untuk mengetahui model yang
    paling sesuai.
4.  Mengevaluasi model menggunakan metrik seperti accuracy, precision,
    recall, F1-score, dan confusion matrix.
5.  Mengintegrasikan model terpilih ke backend agar dapat digunakan oleh
    aplikasi Android.
6.  Menampilkan informasi yang mudah dipahami pengguna mengenai jenis
    plastik yang terdeteksi.

## 4. Target User

Target pengguna aplikasi ini adalah:

-   **Masyarakat umum:** pengguna yang ingin mengetahui jenis sampah
    plastik melalui foto.
-   **Pelajar dan mahasiswa:** pengguna yang ingin mempelajari jenis
    plastik dan penerapan Deep Learning dalam klasifikasi gambar.
-   **Pengguna yang peduli lingkungan:** pengguna yang ingin memperoleh
    informasi dasar mengenai karakteristik dan daur ulang sampah
    plastik.

Aplikasi dirancang agar dapat digunakan tanpa pengetahuan teknis
mengenai Machine Learning atau Deep Learning.

## 5. User Stories

  -----------------------------------------------------------------------
  ID                      Sebagai pengguna, saya  Agar...
                          ingin...                
  ----------------------- ----------------------- -----------------------
  US-01                   Membuka aplikasi tanpa  Saya dapat langsung
                          harus login             menggunakan aplikasi

  US-02                   Mengambil foto sampah   Saya dapat
                          plastik menggunakan     mengklasifikasikan
                          kamera                  objek secara langsung

  US-03                   Memilih gambar dari     Saya dapat menggunakan
                          galeri                  foto yang sudah
                                                  tersedia

  US-04                   Melihat pratinjau       Saya dapat memastikan
                          gambar sebelum          gambar yang dipilih
                          klasifikasi             sudah benar

  US-05                   Mendapatkan hasil       Saya dapat mengetahui
                          klasifikasi             jenis plastik dari
                                                  gambar

  US-06                   Melihat deskripsi dan   Saya dapat memahami
                          karakteristik jenis     hasil klasifikasi
                          plastik                 

  US-07                   Melihat informasi umum  Saya mendapatkan
                          mengenai daur ulang     informasi tambahan
                                                  mengenai plastik
                                                  tersebut

  US-08                   Mengklasifikasikan      Saya dapat melakukan
                          gambar lain             klasifikasi berulang
                                                  kali
  -----------------------------------------------------------------------

## 6. Functional Requirements

Functional requirements menjelaskan fitur dan kemampuan yang harus
tersedia pada aplikasi.

  --------------------------------------------------------------------------
  ID                Fitur             Deskripsi            Prioritas
  ----------------- ----------------- -------------------- -----------------
  FR-01             Home              Menampilkan          Wajib
                                      pengenalan aplikasi  
                                      dan akses ke fitur   
                                      klasifikasi          

  FR-02             Kamera            Memungkinkan         Wajib
                                      pengguna mengambil   
                                      foto sampah plastik  

  FR-03             Galeri            Memungkinkan         Wajib
                                      pengguna memilih     
                                      gambar dari galeri   

  FR-04             Preview Gambar    Menampilkan gambar   Wajib
                                      yang dipilih sebelum 
                                      diproses             

  FR-05             Klasifikasi       Mengirim gambar ke   Wajib
                                      backend untuk        
                                      diprediksi oleh      
                                      model Deep Learning  

  FR-06             Hasil Klasifikasi Menampilkan jenis    Wajib
                                      plastik hasil        
                                      prediksi: HDPE, PET, 
                                      PP, atau PS          

  FR-07             Informasi Plastik Menampilkan nama     Wajib
                                      lengkap, deskripsi,  
                                      dan karakteristik    
                                      jenis plastik        

  FR-08             Informasi Daur    Menampilkan          Wajib
                    Ulang             informasi umum       
                                      mengenai daur ulang  
                                      jenis plastik        
                                      tersebut              

  FR-09             Klasifikasi Ulang Memungkinkan         Wajib
                                      pengguna             
                                      mengklasifikasikan   
                                      gambar lainnya       

  FR-10             Loading dan Error Menampilkan          Wajib
                    State             indikator proses dan 
                                      pesan jika terjadi   
                                      kesalahan            

  FR-11             About             Menampilkan tujuan   Opsional
                                      aplikasi dan         
                                      penjelasan singkat   
                                      mengenai             
                                      keterbatasan model   
  --------------------------------------------------------------------------

### Ketentuan Hasil Klasifikasi

Hasil klasifikasi minimal menampilkan:

-   Jenis plastik yang diprediksi.
-   Nama lengkap jenis plastik.
-   Deskripsi dan karakteristik.
-   Informasi umum mengenai daur ulang.
-   Jika skor keyakinan tertinggi model berada di bawah ambang batas (*confidence threshold*, misalnya < 0.55) atau selisih skor dua kelas teratas terlalu kecil (< 0.15), sistem mengembalikan status bahwa objek tidak dikenali sebagai sampah plastik (HDPE, PET, PP, atau PS) dan menyarankan pengguna mengambil foto ulang.
-   Jika model open-set memprediksi kelas tambahan `NON_PLASTIC` dengan skor yang melewati ambang, sistem menampilkan bahwa gambar bukan salah satu jenis plastik yang didukung. Model ini memerlukan data nonplastik yang beragam dan evaluasi terpisah sebelum diaktifkan.



## 7. Non-Functional Requirements

  -----------------------------------------------------------------------
  ID                      Aspek                   Requirement
  ----------------------- ----------------------- -----------------------
  NFR-01                  Usability               Antarmuka harus
                                                  sederhana dan mudah
                                                  dipahami pengguna umum.

  NFR-02                  Performance             Aplikasi harus
                                                  menampilkan indikator
                                                  loading selama proses
                                                  klasifikasi.

  NFR-03                  Reliability             Aplikasi harus
                                                  menangani kegagalan
                                                  koneksi atau proses
                                                  klasifikasi dengan
                                                  pesan yang jelas.

  NFR-04                  Compatibility           Aplikasi dikembangkan
                                                  untuk perangkat
                                                  Android dan bisa dipakai
                                                  di website/dekstop secara 
                                                  responsive

  NFR-05                  Maintainability         Kode dipisahkan
                                                  berdasarkan fungsi,
                                                  seperti frontend,
                                                  backend, dan model Deep
                                                  Learning.

  NFR-06                  Accuracy Evaluation     Model harus dievaluasi
                                                  menggunakan data
                                                  pengujian yang tidak
                                                  digunakan saat
                                                  training.

  NFR-07                  Consistency             Preprocessing gambar
                                                  pada backend harus
                                                  sesuai dengan
                                                  preprocessing yang
                                                  digunakan saat training
                                                  model.

  NFR-08                  Privacy                 Aplikasi tidak
                                                  memerlukan akun dan
                                                  tidak menyimpan gambar
                                                  pengguna secara
                                                  permanen secara
                                                  default.
  -----------------------------------------------------------------------

## 8. Scope

### 8.1 In Scope (Wajib)

Fitur dan pekerjaan yang termasuk dalam pengembangan versi awal:

**Aplikasi Android** - Halaman utama. - Mengambil gambar melalui
kamera. - Memilih gambar melalui galeri. - Preview gambar. - Proses
klasifikasi. - Menampilkan hasil klasifikasi. - Menampilkan deskripsi,
karakteristik, dan informasi daur ulang. - Klasifikasi gambar berikutnya
tanpa perlu login.

**Deep Learning** - Menggunakan dataset empat kelas: HDPE, PET, PP, dan
PS. - Melakukan pemeriksaan dan preprocessing dataset. - Membagi dataset
menjadi training, validation, dan testing. - Mengembangkan dan
membandingkan tiga arsitektur: - Custom CNN - ResNet50 - MobileNetV2 -
Melakukan training dan evaluasi model. - Membandingkan hasil menggunakan
accuracy, precision, recall, F1-score, dan confusion matrix. - Memilih
model berdasarkan hasil evaluasi untuk digunakan pada aplikasi.

**Backend** - Menggunakan FastAPI. - Menerima gambar dari aplikasi
Flutter. - Melakukan validasi dan preprocessing gambar. - Menjalankan
model Deep Learning. - Mengirimkan hasil prediksi kembali ke aplikasi.

**Dokumentasi** - Dokumentasi sumber dataset. - Dokumentasi eksperimen
dan hasil evaluasi. - README berisi petunjuk menjalankan proyek. -
Laporan akhir proyek.

### 8.2 Out of Scope (Tidak Wajib)

Fitur berikut tidak menjadi prioritas pada versi awal dan hanya
dikerjakan jika waktu memungkinkan:

-   Login dan registrasi pengguna.
-   Riwayat klasifikasi.
-   Penyimpanan hasil klasifikasi.
-   Akun atau profil pengguna.
-   Dashboard admin.
-   Aplikasi versi iOS.
-   Klasifikasi jenis plastik selain HDPE, PET, PP, dan PS.
-   Deteksi beberapa objek sekaligus dalam satu gambar.
-   Segmentasi objek sampah.
-   Rekomendasi lokasi tempat daur ulang.
-   Integrasi dengan layanan pengangkutan sampah.
-   Deployment ke cloud atau publikasi aplikasi ke Play Store.

## 9. Teknologi yang Digunakan

  Bagian                                         Teknologi
  ---------------------------------------------- -----------------------------------
  Bahasa pemrograman Deep Learning dan backend   Python
  Framework Deep Learning                        PyTorch
  Arsitektur model                               Custom CNN, ResNet50, MobileNetV2
  Backend API                                    FastAPI
  Mobile application                             Flutter (Dart)
  Image processing                               Pillow, torchvision
  Evaluasi model                                 scikit-learn
  Visualisasi eksperimen                         Matplotlib
  Version control                                Git dan GitLab

## 10. Batasan Proyek

1.  Model hanya dirancang untuk mengenali empat kategori plastik yang
    telah ditentukan.
2.  Hasil prediksi dipengaruhi kualitas gambar, pencahayaan, sudut
    pengambilan gambar, dgan kondisi objek.
3.  Model dapat menghasilkan prediksi yang salah, termasuk ketika skor
    keyakinannya tinggi.
4.  Informasi daur ulang yang ditampilkan bersifat umum dan dapat
    berbeda berdasarkan fasilitas serta aturan setempat.
5.  Performa model bergantung pada kualitas, jumlah, dan keberagaman
    dataset.
6.  Pemilihan model akhir harus didasarkan pada hasil evaluasi, bukan
    hanya asumsi bahwa arsitektur tertentu lebih baik.

------------------------------------------------------------------------
