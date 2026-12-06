# DESIGN.md — Plastik Scan (Flutter)

Acuan visual untuk aplikasi Plastik Scan. **Layar acuan utama: tampilan desktop gaya "Green doodle"** (Home, Scan, Result, Learn). Mockup HTML di `mobile/design/` hanya gambar acuan, **bukan kode untuk disalin**.

Bagian mobile sengaja dibuat ringkas (lihat §9). Sesuaikan sendiri dengan tetap memakai token, komponen, dan aturan konten di dokumen ini.

---

## 1. Design Direction
- **Playful, friendly, modern** dengan nuansa buku cerita bergambar.
- Bentuk membulat besar, kartu lembut, bayangan halus.
- **Maskot: Pliko**, botol plastik hijau tersenyum, muncul dalam beberapa pose (melambai, bersorak, menunjuk, memegang lup).
- **Doodle dekoratif**: blob hijau organik, daun, sparkle, simbol daur ulang, jalur titik-titik. Dipakai untuk mengisi ruang kosong di layar lebar.
- Bahasa Indonesia santai ("Yuk", "ya!", "kenalan sama").
- Tidak ada layout yang terasa polos atau kosong, terutama di desktop.

## 2. Aturan Wajib (keputusan yang sudah disepakati)
1. **Logo tidak bersebelahan dengan judul halaman.** Logo berdiri sendiri di atas sidebar; judul halaman (mis. "Scan Plastik") ada di area konten sebagai heading tersendiri.
2. **Kartu dan kotak selalu tegak**, tidak pernah dimiringkan/dirotasi. (Doodle kecil boleh miring, kartu tidak.)
3. **Tanpa emoji di halaman Scan.** Gunakan ikon garis sederhana.
4. **Jangan menyebut AI, deep learning, atau "model menganalisis foto"** di teks yang dilihat pengguna. Tidak ada bagian "Bagaimana aplikasi ini bekerja?". Ganti dengan langkah pemakaian sederhana ("Cara pakai").
5. Simbol jenis plastik **sama di semua halaman**: angka kode besar dalam bingkai berwarna (lihat §3.2).
6. Ruang kosong di layar lebar diisi warna, ilustrasi, atau konten yang berguna.

## 3. Color Palette

### 3.1 Warna utama
| Token | Hex | Pemakaian |
|---|---|---|
| `leaf` | `#2F9E4F` | Primary, hero card, tab aktif, ikon aksen |
| `leafDark` | `#1F6E37` | Bayangan tombol, teks hijau tua |
| `mint` | `#E6F6EA` | Background semua halaman |
| `blob` | `#C9EBD2` | Blob dekoratif di background |
| `lime` | `#D4F06A` | Tombol utama (CTA), chip, aksen, border tips |
| `cream` | `#FFFAF0` | Kartu, sidebar, teks di atas hijau |
| `border` | `#D6ECDB` | Border kartu dan sidebar |
| `ink` | `#173A24` | Teks utama |
| `muted` | `#5D7A66` | Teks sekunder, tab tidak aktif |

Background halaman: `mint` + tekstur titik halus (`leaf` opacity ±12%, jarak ±22 px) + 2–3 blob `blob` organik di tepi layar.

### 3.2 Warna per jenis plastik
| Jenis | Kode | Latar kartu | Warna aksen (angka, bingkai, nama lengkap) |
|---|---|---|---|
| PET | 1 | `#DFF0FF` | `#2B7BC0` |
| HDPE | 2 | `#FFF1C9` | `#C58A00` |
| PP | 5 | `#FFE1DC` | `#D0533F` |
| PS | 6 | `#ECE3FF` | `#7552C4` |

**Simbol jenis plastik:** angka kode besar (Baloo 2, 800) di dalam bingkai rounded-square berwarna aksen (border 2.5 px, background cream). **Bukan** segitiga panah dan **bukan** glyph ♳ ♴ ♷ ♸ agar tampil konsisten di semua platform.

## 4. Typography (package `google_fonts`)
- Display/judul: **Baloo 2** (600–800)
- Body: **Nunito** (500–800)

| Gaya | Font | Size / line height (desktop) | Weight |
|---|---|---|---|
| H1 halaman | Baloo 2 | 40 / 44 | 800 |
| Judul banner/hero | Baloo 2 | 34 / 38 | 800 |
| Judul section | Baloo 2 | 24 | 700 |
| Judul kartu | Baloo 2 | 22 / 26 | 800 |
| Badge hasil (mis. "PET") | Baloo 2 | 56 | 800 |
| Label tombol utama | Baloo 2 | 18 | 800 |
| Body | Nunito | 15 / 22 | 600 |
| Caption | Nunito | 13 | 700 |
| Label navigasi | Nunito | 15 | 700 |

Satu kata kunci di judul besar boleh diberi warna `leaf` atau highlight `lime` (mis. "**4 jenis plastik**").

## 5. Components

### 5.1 Radius & bayangan
| Elemen | Radius |
|---|---|
| Hero/banner, frame pratinjau, sidebar | 32 |
| Kartu | 22 |
| Tombol | 20 |
| Input, ikon kotak | 16 |
| Chip/pill | 999 |

- Bayangan kartu: `0 8 24 -12 leafDark @ 27%`.
- Bayangan tombol mainan: solid `0 4 0 leafDark`.

### 5.2 Buttons
- **Primary:** tinggi 52, padding horizontal 28, bg `lime`, teks `ink` Baloo 2 18/800, bayangan solid `0 4 0 leafDark`. Ditekan: bayangan hilang, turun 4 px, scale 0.97 (100 ms). Hover (mouse): sedikit lebih terang.
- **Secondary:** tinggi 48, border 2 px `leaf`, bg `cream`, teks `leafDark` Nunito 15/700. Di atas hijau: border `cream` 40%, teks `cream`.
- **Link:** teks `leaf` Nunito 700 dengan ikon panah.

### 5.3 Cards
- **Kartu umum:** bg `cream`, border 2 px `border`, radius 22, padding 24. Boleh ada 1–2 doodle kecil (daun/sparkle) di sudut, tidak menutupi teks.
- **Hero card (Home):** bg `leaf`, radius 32, teks `cream`, blob dan doodle di dalamnya, Pliko di sisi kanan.
- **Kartu jenis plastik (Learn, gaya acuan):** bg pastel sesuai jenis, radius 22, padding 20.
  - Kiri atas: simbol kode (bingkai berwarna, §3.2).
  - Kanan atas: kode singkat (mis. "PET") Baloo 2 22/800 warna aksen.
  - Nama lengkap Baloo 2 18/700 warna aksen.
  - Paragraf penjelasan Nunito 14/600 `ink`.
  - Bawah: pill contoh (bg putih/cream, teks Nunito 13/700).
- **Kartu jenis plastik ringkas (Home):** versi kecil: simbol + kode + satu baris contoh.
- **Tips card:** bg `cream`, border 2 px `lime`, ikon bohlam dalam lingkaran `lime` 40 px.
- **Balon ucapan Pliko:** bg `cream`, border 2 px `border`, radius 22 dengan ekor ke arah maskot.
- **Chip:** pill tinggi 36, bg `cream`, border 2 px `lime`, Nunito 14/700.

### 5.4 Icons
- Ikon garis membulat, stroke 2.2 (`lucide_icons` atau `Icons.*_rounded`).
- Ikon dalam kotak/lingkaran berwarna (`mint` atau `lime`) ukuran 40–44.
- Di Scan: ikon garis saja, tanpa emoji.

### 5.5 Maskot & dekorasi
- Siapkan Pliko sebagai aset SVG/PNG transparan dalam beberapa pose: `wave`, `cheer`, `point`, `magnify`, `sad`, `thinking`.
- Maskot **tidak boleh menutupi foto, teks, atau tombol**, dan tidak boleh terpotong di tepi kartu.
- Doodle sebagai widget dekoratif di belakang konten (`Stack` + `Positioned`), dengan `IgnorePointer`.

## 6. Navigation (desktop)
- **Sidebar kiri mengambang**: lebar 232, jarak 16 dari tepi, radius 32, bg `cream`, border 2 px `border`, bayangan lembut.
- Atas sidebar: **logo saja** (lingkaran `leaf` 40 px dengan ikon daur ulang + teks "PlastikScan" Baloo 2 22/800). Tidak ada judul halaman di sini.
- Menu: Home, Scan, Result, Learn. Ikon garis + label Nunito 15/700.
  - Aktif: pill `leaf`, teks/ikon `cream`.
  - Tidak aktif: teks `muted`, hover bg `mint`.
- Bawah sidebar: Pliko melambai kecil + catatan "Tanpa login. Gambar tidak disimpan."
- Area konten di kanan sidebar, padding 32–40, lebar maksimum ±1040.
- Pindah halaman: fade 200 ms.

## 7. Page Layout (desktop)

### Home
- Header konten: "Halo!" kecil + H1 "Yuk kenali sampah plastikmu".
- **Dua kolom:**
  - Kiri (lebih lebar): hero card hijau "Foto sampah plastik, kami bantu kenali jenisnya" + tombol "Mulai Scan" (primary) dan "Pilih dari Galeri" (secondary di atas hijau), Pliko di kanan hero.
  - Kanan: section "Jenis yang bisa dikenali" grid 2×2 kartu ringkas PET/HDPE/PP/PS.
- Bawah: tips card lebar penuh + doodle pengisi.

### Scan
- H1 "Scan Plastik" di area konten.
- **Dua kolom:**
  - Kiri: frame pratinjau besar (radius 32, sudut putus-putus `leaf`). Kosong: ilustrasi + "Belum ada gambar". Terisi: foto + link "Ganti gambar".
  - Kanan: "Sudah pas? Pastikan objek terlihat jelas" → pill "Kamera" & "Galeri" → tombol utama "Klasifikasikan" (ikon sparkle garis, bukan emoji).
- **Tips foto di balon ucapan Pliko** dengan tiga baris berikon garis: cahaya terang (ikon matahari), satu objek (ikon kotak/fokus), tidak buram (ikon kamera/fokus).
- Tanpa emoji di seluruh halaman.

### Result
- H1 "Hasil Scan".
- **Kartu hasil (lebar penuh):** foto hasil scan **besar** di kiri; **Pliko bersorak di samping foto** (mengisi ruang, tidak menutupi foto); di kanan teks "Ini kemungkinan besar..." + badge besar "PET" dengan simbol kode + nama lengkap "Polyethylene Terephthalate".
- Pill "Tingkat keyakinan 92%" + catatan kecil "Ini prediksi, bukan jaminan pasti benar".
- Grid kartu info di bawah (2–3 kolom): "Apa itu PET?", "Karakteristik" (chip), "Daur Ulang" + catatan "Aturan bisa berbeda di tiap daerah".
- Tombol "Scan Lagi".
- Belum ada hasil: Pliko berpikir + "Belum ada hasil" + tombol ke Scan.

### Learn
- H1 "Belajar".
- **Banner** hijau: "Kenalan sama **4 jenis plastik** yuk!", teks dan Pliko **sejajar di tengah secara vertikal**; maskot tidak terlalu bawah dan tidak terpotong.
- **Grid 4 kartu jenis plastik** (gaya acuan §5.3), 4 kolom di desktop lebar, 2 kolom bila sempit:
  | Kode | Nama lengkap | Penjelasan singkat | Contoh (pill) |
  |---|---|---|---|
  | PET 1 | Polyethylene Terephthalate | Plastik bening dan ringan, umum untuk botol minuman sekali pakai. Mudah didaur ulang. | Botol air mineral, botol jus |
  | HDPE 2 | High-Density Polyethylene | Plastik tebal dan kuat, tahan bahan kimia. Termasuk yang paling aman dan mudah didaur ulang. | Botol sampo, galon susu |
  | PP 5 | Polypropylene | Tahan panas dan lentur, sering dipakai untuk wadah makanan. | Gelas plastik, tutup botol |
  | PS 6 | Polystyrene | Ringan dan rapuh, sulit didaur ulang. Sebaiknya dikurangi pemakaiannya. | Styrofoam, wadah makanan |
- **Kartu "Cara pakai"**: tiga langkah bernomor dengan ikon, dihubungkan jalur titik-titik: 1 "Foto sampah plastikmu", 2 "Tunggu sebentar", 3 "Lihat jenis & cara daur ulangnya".
- **Kartu "Keterbatasan"** (label kecil "Perlu diingat"): "Hasil bisa kurang tepat jika foto gelap atau buram."
- Semua konten harus muat tanpa bagian terpotong di bawah; halaman boleh scroll.

## 8. Interactions & States
- Tombol: scale 0.97 + bayangan hilang saat ditekan (100 ms); hover state hanya untuk mouse.
- Pindah halaman: fade 200 ms.
- Pilih gambar: `image_picker` (kamera & galeri) → tampil di pratinjau.
- Loading: Pliko bergoyang + "Lagi mengenali plastikmu…", tombol nonaktif.
- Error: kartu cream + Pliko sedih, "Ups, koneksi bermasalah" + tombol "Coba lagi".
- Hasil muncul: kartu hasil slide-up + konfeti kecil sekali.

## 9. Responsive (ringkas, untuk disesuaikan)
| Lebar | Navigasi | Layout |
|---|---|---|
| > 1024 px (desktop) | Sidebar kiri (§6) | Dua kolom, grid jenis plastik 4 kolom |
| 601–1024 px (tablet) | Sidebar ringkas (ikon saja) atau tetap sidebar | Dua kolom bila muat, grid 2 kolom |
| ≤ 600 px (mobile) | Saran: bottom navigation 4 tab seragam (ikon + label, tab aktif pill `leaf`; Scan tidak dibedakan sebagai lingkaran sendiri) | Satu kolom, padding 20, grid 2 kolom |

Aturan umum:
- Background `mint`, palet, font, radius, dan maskot sama di semua ukuran.
- Tidak boleh ada elemen terpotong, bertumpuk, atau horizontal overflow.
- Batasi lebar konten agar teks tidak terlalu melebar.

## 10. Technical Guidelines (Flutter)
- Flutter + Dart. Layout berdasarkan lebar dengan `LayoutBuilder`/`MediaQuery`.
- Buat `ThemeData` dari token §3–§4 (`ColorScheme`, `TextTheme` via `google_fonts`). Simpan token di satu file, mis. `lib/theme/app_tokens.dart`.
- Reusable widgets: `AppSidebar`, `PrimaryButton`, `SecondaryButton`, `AppCard`, `PlasticTypeCard`, `PlasticCodeBadge`, `TipsCard`, `SpeechBubble`, `AppChip`, `PlikoMascot(pose)`, `DoodleBackground`.
- Data jenis plastik dalam satu model (`PlasticType`: kode, angka, nama lengkap, penjelasan, contoh, warna latar, warna aksen) agar Home, Result, dan Learn konsisten.
- Gunakan `Expanded`, `Flexible`, `Wrap`, `ConstrainedBox`; hindari lebar tetap untuk konten.
- Uji di browser desktop (Chrome) dan emulator Android.
- Jangan ubah warna, tipografi, atau identitas visual tanpa alasan yang jelas.
