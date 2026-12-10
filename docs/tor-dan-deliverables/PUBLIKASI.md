# Draft Publikasi Ilmiah — *The Lethe Protocol: Concord 2084*

---

## Judul

**Perancangan dan Optimasi Gim Detektif Naratif 2D *Pixel Art* dengan Sistem Sintesis Deduksi Berbasis Kondisi Psikologis (*The Lethe Protocol: Concord 2084*)**

**Penulis:**  
Harri Supriadi¹, Maula Mirza Ananda¹, Muhiban Fadlan Nursaid¹, Zahran Zaidan Saputra¹, Zharfan Faza Wibawa¹, Rasim¹  
¹Program Studi Ilmu Komputer, Fakultas Pendidikan Matematika dan Ilmu Pengetahuan Alam, Universitas Pendidikan Indonesia, Bandung, Indonesia

---

## Abstrak

Gim naratif bergenre investigasi kerap menghadapi tantangan menjaga keseimbangan antara kebebasan eksplorasi cerita, kejelasan logika deduksi pemain, serta efisiensi ukuran distribusi aset multimedia. Artikel ini memaparkan perancangan, implementasi, dan optimasi **The Lethe Protocol: Concord 2084**, sebuah gim detektif 2D *pixel art* bertema *Cyberpunk Noir Nusantara* yang dikembangkan menggunakan Godot Engine 4.7.2. Sistem gim memadukan empat aspek keilmuan: (1) pemodelan narasi bercabang berbasis JSON dengan dua meter tersembunyi (*Memory* dan *Suspicion*) serta mekanik **Analisis Sintesis (*Core Gate* 6 HP)** untuk mencegah kebuntuan maupun eksploitasi *brute-force*; (2) teknik grafika 2D meliputi shader GLSL `crt_scanline` dan `memory_glitch`, pencahayaan dinamis `CanvasModulate` + `PointLight2D`, dan prop vektor prosedural; (3) penerapan lima prinsip animasi (*Squash & Stretch*, *Anticipation*, *Secondary Action*, *Follow-Through*, dan *Staging*); serta (4) optimasi data multimedia menggunakan *downscaling* LANCZOS + JPEG progresif / kuantisasi palet PNG untuk slide cutscene serta pengkodean Ogg Vorbis 44.1 kHz untuk aset audio. Hasil pengukuran menunjukkan bahwa metode optimasi memangkas total ukuran aset cutscene dan audio dari `83.586,9 KB` (`81,63 MiB`) menjadi `13.766,8 KB` (`13,44 MiB`), menghasilkan efisiensi total **83,5%** tanpa mengorbankan keterbacaan visual pada resolusi dasar `640x360`, serta memastikan kelima cabang ending dapat dicapai dan tervalidasi melalui tujuh skrip uji otomatis *headless*.

**Kata Kunci:** *gim detektif naratif, pixel art, Analisis Sintesis, shader GLSL, kompresi multimedia, Godot Engine.*

---

## 1. Pendahuluan

Dalam pengembangan gim independen berfokus narasi (*narrative-driven adventure*), keterlibatan pemain sangat ditentukan oleh seberapa bermakna setiap keputusan moral dan penemuan forensik terhadap perkembangan cerita. Banyak gim detektif digital masih mengandalkan struktur linier sederhana atau membiarkan pemain menebak kombinasi bukti tanpa penalti, sehingga mengurangi ketegangan deduktif (*investigative agency*). Di sisi lain, aset ilustrasi bergaya *pixel art* maupun rekaman audio berdurasi panjang sering kali menyebabkan pembengkakan ukuran berkas distribusi apabila tidak melalui proses pemrosesan data multimedia yang terukur.

Untuk menjawab kebutuhan tersebut sekaligus mengintegrasikan empat kajian inti Ilmu Komputer—yakni *Narrative Game*, *Komputer Grafik*, *Teknik Animasi*, dan *Pengolahan Data Multimedia*—dikembangkanlah **The Lethe Protocol: Concord 2084**. Gim ini mengangkat latar distopia futuristik berpadu identitas budaya Nusantara tahun 2084, di mana seorang inspektur amnesia bernama Arthur Vance harus mengungkap konspirasi penghapusan memori massal (*Project Tabula Rasa*) sepanjang Prolog hingga 5 Chapter menuju 5 kemungkinan resolusi akhir (*ending*).

---

## 2. Metodologi Pengembangan

Pengembangan sistem mengikuti pendekatan *modular data-driven* pada **Godot Engine 4.7.2** dengan kanvas 16:9 dasar `640x360` (`window override 1280x720`, *stretch mode* `canvas_items`, dan filter tekstur `nearest`).

1. **Arsitektur Narasi & Sintesis Deduksi:** Seluruh teks dialog (20 entri dialog & 23 titik pilihan) dan 20 data bukti mentah dipisahkan dalam format JSON (`chapter_1..5_dialogue.json` dan `evidence_database.json`). Pemain dipandu oleh *Detective Notebook* (`Penemuan`, `Catatan`, `Profil`, `Peta`) serta mekanik *Analisis Sintesis* (`ItemCombiner`) berkapasitas 6 HP (`60` poin, penalti `-10` tiap kesalahan). Setiap chapter menerapkan gerbang kombinasi inti wajib (*Core Gate*: `EVID-COMB-102`, `202`, `302`, dan `401`) agar pemain memahami kaitan sebab-akibat cerita sebelum berpindah lokasi, sedangkan kombinasi opsional memperbesar peluang pencapaian ambang memori ≥ 70%.
2. **Pipeline Komputer Grafik & Teknik Animasi:** Atmosfer *noir* dibentuk melalui pencahayaan `CanvasModulate` dan `PointLight2D`, dua shader GLSL kustom (`crt_scanline.gdshader` dan `memory_glitch.gdshader` berbasis `hint_screen_texture`), sistem partikel `CPUParticles2D` (*acid rain*, *phosphor ash*, *undercity sparks*), serta rotasi prosedural `RotatingProp`. Prinsip animasi diimplementasikan lewat *Squash & Stretch* gerakan karakter, *Anticipation* aksi pemindai `[E]` (`play_action_scan`) tanpa perubahan arah sprite yang mengganggu visual, serta bobbing patroli NPC dan drone sensor (`ScannerDrone`).
3. **Optimasi Data Multimedia:** Kompresi gambar cutscene menerapkan `Image.Resampling.LANCZOS` menuju target `1280x720` dengan *Progressive JPEG* kualitas `85` (`optimize=True`) untuk 24 slide `.jpg` serta kuantisasi palet 256 warna *FASTOCTREE* dengan *Floyd-Steinberg dithering* untuk 1 slide `.png`. Seluruh aset audio (4 BGM dan 11 SFX) dikonversi menjadi **Ogg Vorbis 44.1 kHz** pada *bitrate* `112 kbps` stereo (BGM) dan `80 kbps` mono (SFX).

---

## 3. Hasil dan Pembahasan

### 3.1 Validasi Alur Narasi dan Ketercapaian 5 Ending

Evaluasi logika cabang ending pada `GameManager.determine_automatic_ending()` memetakan kombinasi dua variabel psikologis (`memory_meter` dan `suspicion_meter`) menjadi lima akhir cerita yang kontras:
- **Ending 4 (*Dihapus & Direkondisi Permanen*):** `suspicion >= 75` (terpicu lebih awal sebagai penyergapan di Chapter 4 maupun terminal Chapter 5).
- **Ending 5 (*Alat yang Patuh*):** `suspicion < 75` dan `memory < 50`.
- **Ending 2 (*Kesepian Sang Pemimpin Bayangan*):** `suspicion < 40` dan `memory >= 70`.
- **Ending 1 (*Pengorbanan yang Membakar Kota*):** `40 <= suspicion < 75` dan `memory >= 70`.
- **Ending 3 (*Membunuh Ayah untuk Kedua Kalinya*):** `suspicion < 75` dan `50 <= memory < 70`.

Hasil tujuh rangkaian uji otomatis *headless* Godot (`smoke_test`, `test_interaction`, `test_chapter1_extended`, `test_ch1_to_ch2`, `test_ch2_colin_cutscene`, `test_ch2_to_ch3`, dan `test_ch4_ch5`) berjalan dengan status *exit code 0* tanpa kegagalan, membuktikan seluruh penguncian *Core Gate*, penundaan penemuan forensik Chapter 2, *Dial Lock* 5 digit (`1-2-0-9-4`) di Sektor 0, dan evaluasi kelima ending berjalan sesuai spesifikasi.

### 3.2 Efisiensi Kompresi Aset Multimedia

Tabel berikut merangkum hasil pengukuran langsung sebelum dan sesudah kompresi pada seluruh 40 berkas multimedia utama (*cutscene* dan audio):

| Kelompok Aset | Jumlah Berkas | Metode Optimasi | Ukuran Awal | Ukuran Akhir | Penghematan |
| :--- | :---: | :--- | ---: | ---: | :---: |
| Cutscene JPG (`prolog`, `ch1..5`, `ending1..5`) | 24 | Downscale `2752x1536` → `1280x720`, Progressive JPEG Q=85 | 51.213,3 KB | 3.194,6 KB | **93,8%** |
| Cutscene PNG (`chapter3-slide1.png`) | 1 | Downscale `1672x941` → `1280x720`, Kuantisasi 256 warna + Optimize | 2.040,7 KB | 257,9 KB | **87,4%** |
| Musik Latar (BGM) | 4 | Ogg Vorbis 44.1 kHz Stereo, 112 kbps | 27.484,4 KB | 10.181,7 KB | **63,0%** |
| Efek Suara (SFX) | 11 | Trim pulsa + Ogg Vorbis 44.1 kHz Mono, 80 kbps | 2.848,6 KB | 132,7 KB | **95,3%** |
| **Total Aset Teroptimasi** | **40** | **Pipeline Gabungan Gambar + Audio** | **83.586,9 KB** | **13.766,8 KB** | **83,5%** |

*(Catatan: penjumlahan KB disajikan per pembulatan ke 1 desimal dari ukuran byte eksak masing-masing berkas.)*

Penghematan **93,5%** pada kelompok cutscene (`53.253,9 KB` → `3.452,4 KB`) dan **66,0%** pada kelompok audio (`30.333,0 KB` → `10.314,4 KB`) menurunkan beban memori saat *runtime* serta mempercepat waktu pemuatan adegan secara signifikan.

---

## 4. Kesimpulan

Implementasi **The Lethe Protocol: Concord 2084** berhasil memadukan struktur cerita detektif bercabang dengan kendali ekonomi deduksi (*Analisis Sintesis* 6 HP dan *Core Gate*), grafika 2D *pixel art* bershader GLSL, lima prinsip animasi interaktif, serta optimasi data multimedia yang memangkas total jejak penyimpanan aset cutscene dan audio sebesar **83,5%**. Pengembangan selanjutnya dapat melakukan pengujian pengguna berskala luas guna mengukur persepsi pemain terhadap variasi pilihan moral.

---

## Daftar Pustaka

1. Godot Engine Documentation. (2026). *Godot 4.x 2D Shaders, CanvasModulate, and AudioStreamPlayer Best Practices*. https://docs.godotengine.org/
2. Johnston, O., & Thomas, F. (1981). *The Illusion of Life: Disney Animation*. Abbeville Press.
3. Crawford, C. (2012). *Chris Crawford on Interactive Storytelling* (2nd ed.). New Riders.
4. Salomon, D. (2007). *Data Compression: The Complete Reference* (4th ed.). Springer-Verlag London.
5. Kelompok 5 Capstone Project. (2026). *Proposal & Game Design Document: The Lethe Protocol: Concord 2084*. Program Studi Ilmu Komputer, FPMIPA Universitas Pendidikan Indonesia.
