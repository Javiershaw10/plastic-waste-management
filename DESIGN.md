# DESIGN.md — Plastik Scan (Flutter)

Acuan visual untuk folder `mobile/`. Layar referensi: **Home** (gaya ini berlaku untuk semua halaman). File mockup HTML (Home, Scan, Result, Learn) ada di `mobile/design/` sebagai gambar acuan, **bukan kode untuk disalin**.

## 1. Design Direction
Playful, modern, friendly. Bentuk membulat besar, kartu lembut, maskot botol plastik tersenyum, aksen "sparkle" kecil. Bahasa: Indonesia, santai ("Yuk", "ya!").

## 2. Color Palette
| Token | Hex | Pemakaian |
|---|---|---|
| leaf | `#2F9E4F` | Primary, hero card, tombol Scan tengah, tab aktif |
| leafDark | `#1F6E37` | Bayangan tombol, teks hijau tua |
| mint | `#E6F6EA` | Background semua halaman |
| lime | `#D4F06A` | Tombol utama (CTA), aksen, border tips |
| cream | `#FFFAF0` | Kartu, bottom nav, teks di atas hijau |
| ink | `#173A24` | Teks utama |
| muted | `#5D7A66` | Teks sekunder, tab tidak aktif |

Warna per jenis plastik (latar kartu / warna ikon):
| Jenis | Kode | Latar | Ikon |
|---|---|---|---|
| PET | ♳ 1 | `#DFF0FF` | `#2B7BC0` |
| HDPE | ♴ 2 | `#FFF1C9` | `#C58A00` |
| PP | ♷ 5 | `#FFE1DC` | `#D0533F` |
| PS | ♸ 6 | `#ECE3FF` | `#7552C4` |

## 3. Typography (package `google_fonts`)
- Display/judul: **Baloo 2** (700–800)
- Body: **Nunito** (500–800)

| Gaya | Font | Size / line height | Weight |
|---|---|---|---|
| H1 halaman | Baloo 2 | 30 / 34 | 800 |
| Judul kartu hero | Baloo 2 | 22 / 26 | 700 |
| Judul section | Baloo 2 | 19 | 700 |
| Label tombol utama | Baloo 2 | 20 | 800 |
| Body | Nunito | 15 | 600 |
| Caption | Nunito | 13 | 700 |
| Label tab | Nunito | 12 | 700 |


## 4. Components
### General Style
- **Radius:** Hero card 32, kartu 22, tombol 20, bottom navigation pill penuh (999).
- Gunakan bentuk membulat, bayangan lembut, dan spacing yang konsisten.
- Semua komponen harus menyesuaikan ukuran layar tanpa merusak proporsi desain.

### Buttons
- **Primary button:** Tinggi dasar 58 px, background lime, teks ink, bayangan solid `0 4 0 leafDark` (efek tombol mainan). Saat ditekan, bayangan hilang dan tombol turun 4 px.
- **Secondary button:** Tinggi dasar 48 px, outline 2 px cream 40% (di atas hijau) atau outline leaf (di atas mint).
- Pada desktop, tombol dapat menyesuaikan lebar konten dan memiliki hover state.
- Ukuran tombol tetap nyaman digunakan pada layar sentuh.

### Cards
- **Hero card:** Radius 32, background leaf.
- **Kartu jenis plastik:** Padding 16, ikon lingkaran 44 px dengan background cream berisi simbol daur ulang, nama (Baloo 2 20/800) dan contoh (Nunito 13).
- **Tips card:** Background cream, border 2 px lime, ikon bohlam dalam lingkaran lime 40 px.
- **Chip karakteristik:** Bentuk pill, background mint/cream, teks Nunito 13/700.

### Typography
- Display/judul: Baloo 2.
- Body: Nunito.
- Pertahankan hierarki ukuran dan ketebalan font yang telah ditentukan pada bagian Typography.
- Ukuran teks dapat menyesuaikan layar, tetapi tetap mudah dibaca.

### Spacing
- **Padding halaman:** Dasar 20 px horizontal pada mobile.
- **Jarak antar section:** Dasar 24 px.
- Padding dan jarak dapat bertambah pada tablet dan desktop agar layout lebih proporsional.

### Icons
- Gunakan ikon bergaya garis membulat dengan stroke 2.2.
- Gunakan `lucide_icons` atau `Icons.*_rounded`.
- Pertahankan ukuran dan gaya ikon yang konsisten.

### Responsive Components
- Card, tombol, dan komponen lainnya menyesuaikan lebar layar.
- Hindari ukuran lebar tetap yang menyebabkan overflow.
- Gunakan `Expanded`, `Flexible`, `Wrap`, atau `ConstrainedBox` jika diperlukan.
- Pada desktop, card dapat ditampilkan berdampingan dalam grid atau layout dua kolom.
- Hover state hanya digunakan pada perangkat yang mendukung interaksi mouse.


## 5. Navigation
Navigasi menyesuaikan ukuran layar.

- **Mobile (≤ 600 px):** Floating bottom navigation dengan empat tab: Home, Scan, Result, Learn.
- **Tablet (601–1024 px):** Navigasi horizontal di bagian atas halaman.
- **Desktop (> 1024 px):** Navigasi horizontal di header, di samping identitas aplikasi.
- Tab Scan tetap menjadi navigasi utama dengan tampilan yang lebih menonjol.
- Tab aktif menggunakan warna leaf, sedangkan tab tidak aktif menggunakan muted.
- Perpindahan halaman menggunakan transisi fade 200 ms.

## 6. Page Layout
**Home** — "Halo! 👋" + H1 "Yuk kenali sampah plastikmu" → hero card hijau (teks "Foto sampah plastik, kami bantu kenali jenisnya", maskot, tombol "Mulai Scan", "Pilih dari Galeri") → "Jenis yang bisa dikenali" grid 2×2 (PET/HDPE/PP/PS) → tips card → catatan "Tanpa login. Gambar tidak disimpan."

**Scan** — judul "Scan Plastik" → frame pratinjau besar (radius 32) dengan sudut putus-putus hijau → "Sudah pas? Pastikan objek terlihat jelas" → dua pill "Kamera" & "Galeri" → tombol utama "Klasifikasikan ✨" → tips foto dalam tiga kartu berikon: cahaya terang, satu objek, dan tidak buram → link "Ganti gambar". Kosong: ilustrasi + "Belum ada gambar".

**Result** — kartu perayaan: pratinjau foto yang cukup besar + maskot, "Ini kemungkinan besar..." + badge besar "PET ♳" + nama lengkap → pill "Keyakinan model 92%" + "Ini prediksi, bukan jaminan pasti benar" → kartu "Apa itu PET?" → kartu "Karakteristik" (chip) → kartu "Daur Ulang ♻️" + "Aturan bisa berbeda di tiap daerah" → tombol "Scan Lagi". Belum ada hasil: ajakan ke Scan.

**Learn** — banner "Kenalan sama 4 jenis plastik yuk!" + maskot → 4 kartu besar berwarna (kode, nama, nama lengkap, contoh) → kartu "Bagaimana aplikasi ini bekerja?" → kartu "Keterbatasan".

**Responsive Layout**
- Mobile: Konten disusun vertikal dengan padding horizontal 20 px.
- Tablet: Konten dapat menggunakan dua kolom jika sesuai dengan kebutuhan halaman.
- Desktop: Gunakan layout yang lebih luas, misalnya dua kolom untuk bagian Home dan Result.
- Lebar konten utama dibatasi agar teks dan card tidak terlalu melebar.
- Gunakan grid responsif untuk kartu jenis plastik dan informasi.
- Semua halaman harus tetap memiliki konsistensi warna, tipografi, radius, dan komponen.

## 7. Interactions
- Tombol: scale 0.97 + bayangan hilang saat ditekan (100 ms).
- Pindah tab: fade 200 ms, tab Scan sedikit "bounce".
- Upload/pilih gambar: `image_picker` (kamera & galeri), lalu tampil di pratinjau.
- Loading klasifikasi: maskot bergoyang + teks "Lagi mengenali plastikmu…", tombol nonaktif.
- Error: kartu cream dengan maskot sedih, "Ups, koneksi bermasalah" + tombol "Coba lagi".
- Hasil muncul: kartu badge slide-up + konfeti kecil sekali.

## 8. Responsive Design
Aplikasi harus memiliki layout responsif untuk smartphone, tablet, dan desktop. Desain harus menyesuaikan ukuran layar, bukan sekadar memperbesar tampilan mobile.

### Breakpoints
- **Mobile (≤ 600 px):** Layout satu kolom, konten vertikal, bottom navigation.
- **Tablet (601–1024 px):** Konten lebih luas, dapat menggunakan dua kolom, navigasi horizontal di bagian atas.
- **Desktop (> 1024 px):** Area konten yang lebih luas, navigasi horizontal pada header, dan susunan elemen yang fleksibel.

### Layout Rules
- Background mint tetap digunakan di seluruh ukuran layar.
- Konten utama menggunakan batas lebar maksimum agar tetap nyaman dibaca.
- Home dapat menggunakan dua kolom pada desktop, misalnya hero section di kiri dan informasi jenis plastik di kanan.
- Scan menggunakan area pratinjau gambar yang lebih besar pada desktop.
- Result dapat menampilkan gambar hasil dan informasi klasifikasi secara berdampingan.
- Learn menggunakan grid kartu yang jumlah kolomnya menyesuaikan lebar layar.
- Ukuran teks, gambar, tombol, card, dan spacing harus menyesuaikan layar.
- Navigasi harus mudah digunakan melalui sentuhan maupun mouse.
- Tidak boleh ada elemen terpotong, bertumpuk, atau menyebabkan horizontal overflow.

### Grid Rules
| Ukuran layar | Grid jenis plastik |
|---|---|
| Mobile | 2 kolom |
| Tablet | 3 kolom |
| Desktop | 4 kolom |

Seluruh halaman Home, Scan, Result, dan Learn harus mendukung ketiga ukuran layar.

## 9. Technical Guidelines
- Framework: Flutter menggunakan Dart.
- Gunakan `LayoutBuilder` atau `MediaQuery` untuk menentukan layout berdasarkan lebar layar.
- Gunakan widget responsif seperti `Expanded`, `Flexible`, `Wrap`, dan `ConstrainedBox` jika diperlukan.
- Hindari penggunaan ukuran tetap untuk elemen yang seharusnya menyesuaikan layar.
- Pisahkan komponen UI yang digunakan berulang agar konsisten.
- Gunakan Google Fonts untuk Baloo 2 dan Nunito.
- Gunakan pendekatan reusable widgets untuk card, button, chip, dan navigation.
- Pastikan aplikasi dapat dijalankan dan diuji pada emulator Android serta browser desktop.
- Jangan mengubah warna, tipografi, dan identitas visual yang telah ditentukan tanpa alasan yang jelas.