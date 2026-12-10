# Laporan Teknis Implementasi — *The Lethe Protocol: Concord 2084*

**Program Studi Ilmu Komputer, FPMIPA — Universitas Pendidikan Indonesia (2026)**  
**Kelompok 5:** Harri Supriadi (2405547), Maula Mirza Ananda (2407087), Muhiban Fadlan Nursaid (2400382), Zahran Zaidan Saputra (2415429), Zharfan Faza Wibawa (2403995)  
**Dosen Pengampu:** Dr. Rasim, M.T.

---

## 1. Gambaran Umum Arsitektur Sistem

*The Lethe Protocol: Concord 2084* dikembangkan menggunakan **Godot Engine 4.7.2** dengan pendekatan arsitektur modular *scene-driven* dan *data-driven*. Basis proyek memisahkan skrip inti pada 16 skrip aktif (`godot/scripts/`), 38 scene (`godot/scenes/`), dan skrip pengontrol tiap chapter (`chapter_1.gd`–`chapter_5.gd` turunan `chapter_base.gd`). Seluruh status lintas-chapter dikelola melalui lima *Autoload Singleton*:

1. **`GameManager.gd`:** Memegang variabel progres (`current_chapter`, `memory_meter`, `suspicion_meter`), inventaris penemuan (`collected_evidence`), daftar deduksi (`unlocked_deductions`), dossier (`unlocked_profiles`, `unlocked_notes`, `unlocked_maps`), `story_flags`, pemuat basis data JSON, serta evaluator ending otomatis (`determine_automatic_ending()`).
2. **`SaveManager.gd`:** Serialisasi dan deserialisasi 3 slot simpanan (`user://saves/slot_1..3.json`) mencakup koordinat pemain, peta aktif, meter psikologis, penemuan, dan flag cerita, termasuk migrasi penamaan item lama (`LEGACY_ITEM_MIGRATION`).
3. **`UIManager.gd`:** Orkestrator lapisan UI global (`FadeRect`, `TravelCurtain`, `PauseMenu`, overlay cutscene, *keycap* `[E]`, serta overlay shader `MemoryGlitchOverlay`).
4. **`AudioManager.gd`:** Pengelola audio terpusat dengan 1 pemutar BGM (*looping*) dan pool 4 kanal `AudioStreamPlayer` untuk SFX agar efek suara tumpang-tindih tetap jernih tanpa terpotong.
5. **`SettingsManager.gd`:** Persistensi preferensi volume audio dan tampilan layar.

---

## 2. Implementasi 4 Mata Kuliah Terintegrasi (Sesuai TOR Capstone)

### 2.1 *Narrative Game* (Bobot 25%)

Desain naratif dirancang non-linier bercabang dalam bingkai **Prolog + 5 Chapter + 5 Ending** berbasis berkas JSON terpisah (`chapter_1..5_dialogue.json` dengan 20 entri dialog utama dan 23 titik pilihan pemain, serta `evidence_database.json` berisi 20 bukti mentah dan 7 entri deduksi).

- **Pelacakan Moral Ganda (*Dual Hidden Meters*):** Setiap keputusan penyelidikan di apartemen (`CH1_TONIC`), ruang interogasi Miller (`EVID-102`), gudang (`EVID-105`), kantor Graves (`EVID-202`), alibi van (`CH3_ALIBI`), konfrontasi Undercity (`EVID-303`), hingga briefing fajar (`CH5_BRIEFING`) menggeser dua variabel tersembunyi: `memory_meter` (kelengkapan ingatan akan kebenaran) dan `suspicion_meter` (kewaspadaan birokrasi/Prescott).
- **Analisis Sintesis & *Core Gate* (`item_combiner.gd`):** Fitur gabung bukti (`[C]`) memiliki integritas **6 HP (`60` poin, penalti `-10`)**. Setiap chapter memiliki tepat **1 deduksi inti wajib** (`ch1_core_combined` via `EVID-COMB-102`, `ch2_core_combined` via `EVID-COMB-202`, `ch3_core_combined` via `EVID-COMB-302`, dan `ch4_evidence_combined` via `EVID-COMB-401`) yang divalidasi oleh `ExitTrigger` sebelum perpindahan chapter, sementara deduksi opsional menyumbang bonus memori total hingga **+53%**.
- **Lokalisasi Kosakata & Keterbacaan:** Terminologi dibuat konsisten dan mudah dicerna pemain (*ampul* → *kapsul*, *tanah ulayat* → *tanah adat*, *neurotoksin* → *racun saraf*, *failsafe* → *pengaman otomatis*, serta pengenalan kontekstual istilah *Tabula Rasa* saat pertama muncul di Chapter 1).
- **Resolusi 5 Ending Otomatis:** `GameManager.determine_automatic_ending()` mengevaluasi secara berurutan:
  1. `suspicion >= 75` → **Ending 4** (terpicu lebih awal sebagai penyergapan saat memasuki Ch.4 atau di Ch.5),
  2. `memory < 50` → **Ending 5** (*Alat yang Patuh*),
  3. `memory >= 70` dan `suspicion < 40` → **Ending 2** (*Kesepian Sang Pemimpin Bayangan*),
  4. `memory >= 70` (dengan `40 <= suspicion < 75`) → **Ending 1** (*Pengorbanan yang Membakar Kota*),
  5. `50 <= memory < 70` (dengan `suspicion < 75`) → **Ending 3** (*Membunuh Ayah untuk Kedua Kalinya*).

### 2.2 *Komputer Grafik* (Bobot 25%)

Pipeline grafis 2D memadukan estetika **Pixel Art Cyberpunk Noir** pada viewport virtual `640x360` (*window override* `1280x720`, filter tekstur `nearest`) dengan teknik pemrosesan GPU/2D:

- **Shader CRT Scanline & Vignette (`godot/assets/shaders/crt_scanline.gdshader`):** Menggunakan *fragment shader* berbasis koordinat UV dan fungsi periodik $\sin(uv.y \cdot \text{scanline\_density} \cdot \pi + \text{TIME} \cdot \text{flicker\_speed})$ serta *radial vignette* berbasis kuadrat jarak pusat (`dot(centered, centered)`) untuk nuansa monitor distopia pada `cutscene_player.tscn`.
- **Shader Memory Glitch (`godot/assets/shaders/memory_glitch.gdshader`):** Memanfaatkan `hint_screen_texture` dengan fungsi pseudo-acak diskrit per pita horizontal (`band = floor(uv.y * 26.0)`), pergeseran koordinat robekan horizontal (`tear`), pemisahan kanal RGB (*chromatic aberration split*), dan kilatan statik sian. Shader diaktifkan secara reaktif saat sinyal `memory_flashback` dipancarkan oleh `GameManager` dan diturunkan intensitasnya melalui interpolasi `Tween.TRANS_EXPO`.
- **Sistem Pencahayaan 2D Dinamis:** Kombinasi node `CanvasModulate` untuk penentuan warna atmosfer gelap (*noir*) dan `PointLight2D` pada titik fokus ruangan/TKP (cermin apartemen, lampu meja kerja, ruang interogasi, neon ventilasi gudang, lampu terminal Graves) pada scene `apartment_vance.tscn`, `indoor_office.tscn`, `sub_sector_4.tscn`, dan `sub_sector_4_warehouse.tscn`.
- **Grafika Prosedural & Pratinjau Peta Dinamis:** `RotatingProp._draw()` menggambar bilah kipas dan cincin radar dengan primitif vektor (`draw_circle`, `draw_line`, `draw_arc`), `player.gd` membentuk efek pemindai holografis dengan `Line2D`, sementara `detective_notebook.gd` memuat dan mempratinjau tekstur peta aktual per lokasi (`apartment_vance.png`, `subsector4_office.png`, `subsector4_warehouse.png`, `indoor_office.png`, `ch2_tactical_van.png`, `ch3_sector0.png`, `ch3_undercity.png`) secara proporsional di panel kanan. Pada Chapter 4, overlay petir diletakkan pada `CanvasLayer` (`layer = 0`) agar pencahayaan kilat berada tepat di atas peta dunia tanpa menutupi kotak dialog UI.

### 2.3 *Teknik Animasi* (Bobot 20%)

Implementasi gerak memanfaatkan kombinasi `AnimatedSprite2D`, `Tween`, `CPUParticles2D`, dan transformasi skrip untuk menerapkan lima prinsip animasi utama:

1. ***Squash & Stretch* (`player.gd`):** Saat mulai berjalan dari kondisi diam, skala sprite berdenyut ke `(1.1, 0.9)`, lalu memantul saat berhenti `(0.92, 1.08)` dan kembali ke skala normal dengan kurva `Tween.TRANS_BACK` + `EASE_OUT`.
2. ***Anticipation* (`play_action_scan` pada `player.gd`):** Saat menekan `[E]`, Arthur mempertahankan arah hadap *idle* aktif (mencegah kedipan *facing* ke depan) namun melakukan kompresi antisipasi singkat `(1.12, 0.88)` → regangan `(0.94, 1.07)` sebelum memancarkan gelombang ring & laser pemindai holografis.
3. ***Secondary Action*:** Ayunan langkah patroli `npc.gd` (`sin(_walk_bob_t)` vertikal pada `NPCPrescottWarehouse` maupun `Chapter5Controller`), rotasi berkelanjutan turbin `rotating_prop.gd`, kerucut patroli `ScannerDrone`, serta sistem partikel `CPUParticles2D` (`AcidRainParticles` di gudang Sub-Sektor 4, `PhosphorAshParticles` dan `UndercitySparks` di Undercity).
4. ***Follow-Through & Overlapping Action*:** Efek ketik teks pada `DialogueBox`, pembesaran skala panel `DetectiveNotebook` dan `ItemCombiner`, transisi kurva eksponensial *memory glitch*, serta kilatan petir ganda (`0.16` → `0.0` → `0.10` → `0.0` alpha) pada malam badai Chapter 4.
5. ***Staging*:** Pengarahan fokus visual pemain melalui kolam cahaya `PointLight2D`, kemunculan prompt tombol biru `[E]`, pemosisian prop `EndingTerminal` langsung di meja kerja Ch.5, serta penggunaan sprite jenazah khusus (`wafat.png`) bagi Colin di van taktis dan Garrick di Undercity.

### 2.4 *Pengolahan Data Multimedia* (Bobot 15%)

Seluruh aset visual cutscene berukuran tinggi dan aset audio mentah dikompresi tanpa merusak keterbacaan visual ataupun kejernihan audio, menggunakan **Python Pillow (PIL)** dan **FFmpeg (libvorbis)**:

- **Pipeline Kompresi Visual Cutscene (`godot/assets/cutscenes/`):**
  - **24 berkas `.jpg` (Kompresi *Lossy* — DCT + Progressive JPEG):** Resolusi diturunkan (*downscale*) dari `2752x1536` menjadi `1280x720` (rasio 16:9 presisi, filter interpolasi **`Image.Resampling.LANCZOS`** untuk menjaga ketajaman tepi). Gambar kemudian dikodekan ulang menggunakan **kompresi *lossy* berbasis *Discrete Cosine Transform* (DCT)**, *chroma subsampling*, kuantisasi koefisien frekuensi tinggi, dan pengkodean entropi Huffman dalam format **Progressive JPEG** kualitas `85` (`optimize=True`). Pemilihan *lossy* JPEG sangat efektif memangkas ukuran hingga >90% karena ilustrasi cutscene kaya gradasi warna dan pencahayaan.
  - **1 berkas `.png` (`chapter3-slide1.png` — *Lossy Palette Quantization* + *Lossless DEFLATE*):** Resolusi diturunkan dari `1672x941` menjadi `1280x720` (`LANCZOS`), lalu dilakukan reduksi palet adaptif menjadi **256 warna** (`FASTOCTREE`, tahap *lossy* terkontrol) dengan ***Floyd-Steinberg dithering*** untuk menjaga kehalusan gradien, sebelum dikompresi secara ***lossless* menggunakan algoritma DEFLATE** (kombinasi LZ77 + Huffman pada kontainer PNG, `optimize=True`).
- **Pipeline Kompresi Audio (`godot/assets/audio/`):**
  - Seluruh aset audio (**5 BGM + 12 SFX**) dikonversi menggunakan **FFmpeg (`libvorbis`)** ke format **Ogg Vorbis 44.1 kHz**. Ogg Vorbis menerapkan **kompresi *lossy* berbasis model psikoakustik (*Modified Discrete Cosine Transform* / MDCT)** yang membuang komponen frekuensi yang tidak tertangkap oleh pendengaran manusia.
  - **BGM (Stereo, 44.1 kHz, 112 kbps):** Mempertahankan 2 kanal stereo untuk kedalaman atmosfer musik latar (`bgm_main_menu`, `bgm_chapter1_2` khusus Chapter 1–2, `bgm_investigation` untuk Prolog & Chapter 3, `bgm_tension` untuk Chapter 4–5, dan `bgm_ending`).
  - **SFX (Mono, 44.1 kHz, 80 kbps):** Dikonversi ke 1 kanal (*mono downmix*) karena efek suara UI, langkah kaki (`sfx_walk.ogg`), pemindaian (`sfx_scan.ogg`), dan ketikan (`sfx_text_blip.ogg`) tidak memerlukan pemisahan stereo, disertai pemangkasan jeda senyap (*trimming*) dan *fade* halus agar ukuran berkas sangat ringan.

---

## 3. Tabel Efisiensi Kompresi Aset (Data Terukur Aktual)

### 3.1 Kompresi Gambar Cutscene (25 Berkas)

| Nama Berkas | Dimensi Awal → Akhir | Ukuran Awal | Ukuran Akhir | Reduksi |
| :--- | :---: | ---: | ---: | ---: |
| `chapter1-slide1.jpg` | `2752x1536` → `1280x720` | 1.876,3 KB | 103,0 KB | 94,5% |
| `chapter1-slide2.jpg` | `2752x1536` → `1280x720` | 2.439,2 KB | 177,4 KB | 92,7% |
| `chapter1-slide3.jpg` | `2752x1536` → `1280x720` | 1.933,9 KB | 103,7 KB | 94,6% |
| `chapter2-slide1.jpg` | `2752x1536` → `1280x720` | 2.058,6 KB | 126,8 KB | 93,8% |
| `chapter2-slide2.jpg` | `2752x1536` → `1280x720` | 2.164,4 KB | 143,5 KB | 93,4% |
| `chapter2-slide3.jpg` | `2752x1536` → `1280x720` | 2.099,9 KB | 135,1 KB | 93,6% |
| `chapter3-slide1.png` | `1672x941` → `1280x720` | 2.040,7 KB | 257,9 KB | 87,4% |
| `chapter3-slide2.jpg` | `2752x1536` → `1280x720` | 2.224,7 KB | 144,3 KB | 93,5% |
| `chapter4-slide1.jpg` | `2752x1536` → `1280x720` | 2.229,9 KB | 141,4 KB | 93,7% |
| `chapter4-slide2.jpg` | `2752x1536` → `1280x720` | 2.265,0 KB | 149,0 KB | 93,4% |
| `chapter5-slide1.jpg` | `2752x1536` → `1280x720` | 2.316,8 KB | 153,1 KB | 93,4% |
| `ending1-slide1.jpg` | `2752x1536` → `1280x720` | 3.168,9 KB | 267,0 KB | 91,6% |
| `ending1-slide2.jpg` | `2752x1536` → `1280x720` | 2.148,6 KB | 134,9 KB | 93,7% |
| `ending2-slide1.jpg` | `2752x1536` → `1280x720` | 1.874,7 KB | 96,5 KB | 94,9% |
| `ending2-slide2.jpg` | `2752x1536` → `1280x720` | 1.683,8 KB | 79,7 KB | 95,3% |
| `ending3-slide1.jpg` | `2752x1536` → `1280x720` | 2.043,9 KB | 120,9 KB | 94,1% |
| `ending3-slide2.jpg` | `2752x1536` → `1280x720` | 1.645,1 KB | 64,5 KB | 96,1% |
| `ending4-slide1.jpg` | `2752x1536` → `1280x720` | 2.339,6 KB | 157,6 KB | 93,3% |
| `ending4-slide2.jpg` | `2752x1536` → `1280x720` | 2.093,1 KB | 125,0 KB | 94,0% |
| `ending5-slide1.jpg` | `2752x1536` → `1280x720` | 2.171,2 KB | 135,7 KB | 93,7% |
| `ending5-slide2.jpg` | `2752x1536` → `1280x720` | 1.868,4 KB | 102,1 KB | 94,5% |
| `prolog-slide1.jpg` | `2752x1536` → `1280x720` | 2.226,3 KB | 139,9 KB | 93,7% |
| `prolog-slide2.jpg` | `2752x1536` → `1280x720` | 2.393,0 KB | 159,6 KB | 93,3% |
| `prolog-slide3.jpg` | `2752x1536` → `1280x720` | 2.057,5 KB | 122,5 KB | 94,0% |
| `prolog-slide4.jpg` | `2752x1536` → `1280x720` | 1.890,3 KB | 111,4 KB | 94,1% |
| **Subtotal Cutscene (25 file)** | **`1280x720` konsisten** | **53.253,9 KB** | **3.452,4 KB** | **93,5%** |

### 3.2 Kompresi Audio BGM & SFX (15 Berkas)

| Nama Berkas Output | Kategori & Spesifikasi Encoding | Ukuran Awal | Ukuran Akhir | Reduksi |
| :--- | :--- | ---: | ---: | ---: |
| `bgm_main_menu.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 12.753,8 KB | 4.195,2 KB | 67,1% |
| `bgm_investigation.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 5.779,5 KB | 2.287,4 KB | 60,4% |
| `bgm_tension.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 5.574,8 KB | 2.426,5 KB | 56,5% |
| `bgm_ending.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 3.376,3 KB | 1.272,6 KB | 62,3% |
| `sfx_ui_click.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 197,0 KB | 5,5 KB | 97,2% |
| `sfx_text_blip.ogg` | SFX — Trim pulsa 40ms + Vorbis Mono 80k | 554,3 KB | 3,8 KB | 99,3% |
| `sfx_evidence_get.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 284,1 KB | 15,5 KB | 94,5% |
| `sfx_notebook_open.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 294,2 KB | 17,0 KB | 94,2% |
| `sfx_notebook_close.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 370,4 KB | 19,3 KB | 94,8% |
| `sfx_combiner_open.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 213,3 KB | 10,3 KB | 95,2% |
| `sfx_combiner_close.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 179,9 KB | 8,9 KB | 95,0% |
| `sfx_combine_success.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 247,9 KB | 15,9 KB | 93,6% |
| `sfx_combine_fail.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 36,7 KB | 17,5 KB | 52,3% |
| `sfx_door.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 327,2 KB | 11,5 KB | 96,5% |
| `sfx_scan.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 143,5 KB | 7,3 KB | 94,9% |
| **Subtotal Audio (15 file)** | **4 BGM + 11 SFX** | **30.333,0 KB** | **10.314,4 KB** | **66,0%** |

### 3.3 Rekapitulasi Efisiensi Total Aset Cutscene & Audio

| Kelompok Aset | Jumlah Berkas | Total Ukuran Awal | Total Ukuran Akhir | Total Penghematan |
| :--- | :---: | ---: | ---: | :---: |
| Gambar Cutscene (JPG + PNG) | 25 | 53.253,9 KB (52,01 MiB) | 3.452,4 KB (3,37 MiB) | **93,5%** |
| Audio (BGM + SFX OGG) | 15 | 30.333,0 KB (29,62 MiB) | 10.314,4 KB (10,07 MiB) | **66,0%** |
| **TOTAL GABUNGAN** | **40 berkas** | **83.586,9 KB (81,63 MiB)** | **13.766,8 KB (13,44 MiB)** | **83,5%** |

---

## 4. Verifikasi & Pengujian Fungsional

Seluruh alur permainan diverifikasi secara otomatis menggunakan tujuh skrip pengujian *headless* Godot (`godot/tests/`):
- `smoke_test.gd`, `test_interaction.gd`, `test_chapter1_extended.gd`, `test_ch1_to_ch2.gd`, `test_ch2_colin_cutscene.gd`, `test_ch2_to_ch3.gd`, dan `test_ch4_ch5.gd`.
- Pengujian memastikan tidak ada kebocoran node/resource (*exit code 0*), verifikasi kunci gerbang sintesis (`ch1..ch3_core_combined`, `ch4_evidence_combined`), kemunculan tertunda bukti Colin, puzzle `DialLockUI` (`1-2-0-9-4`), serta ketercapaian kelima cabang ending.
