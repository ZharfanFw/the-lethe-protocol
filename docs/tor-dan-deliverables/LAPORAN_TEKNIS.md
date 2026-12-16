# LAPORAN TEKNIS IMPLEMENTASI CAPSTONE PROJECT
## *THE LETHE PROTOCOL: CONCORD 2084*

---

**Disusun untuk Memenuhi Luaran Mata Kuliah Terintegrasi:**
1. Komputer Grafik
2. Narrative Game
3. Teknik Animasi
4. Pengolahan Data Multimedia

**Dosen Pengampu:** Dr. Rasim, M.T.

**Oleh Kelompok 5:**
- Harri Supriadi (2405547)
- Maula Mirza Ananda (2407087)
- Muhiban Fadlan Nursaid (2400382)
- Zahran Zaidan Saputra (2415429)
- Zharfan Faza Wibawa (2403995)

**PROGRAM STUDI ILMU KOMPUTER**  
**FAKULTAS PENDIDIKAN MATEMATIKA DAN ILMU PENGETAHUAN ALAM**  
**UNIVERSITAS PENDIDIKAN INDONESIA**  
**2026**

---

## DAFTAR ISI

- **BAB I PENDAHULUAN**
  - 1.1 Latar Belakang
  - 1.2 Rumusan Masalah
  - 1.3 Tujuan Proyek
  - 1.4 Ruang Lingkup dan Luaran
- **BAB II ARSITEKTUR SISTEM DAN PERANCANGAN**
  - 2.1 Lingkungan Pengembangan dan Pipeline 2D
  - 2.2 Struktur Modul dan 5 *Autoload Singleton*
  - 2.3 Arsitektur *Data-Driven* dan Pengontrol Babak
- **BAB III IMPLEMENTASI EMPAT MATA KULIAH TERINTEGRASI**
  - 3.1 Implementasi *Narrative Game* (Bobot 25%)
  - 3.2 Implementasi *Komputer Grafik* (Bobot 25%)
  - 3.3 Implementasi *Teknik Animasi* (Bobot 20%)
  - 3.4 Implementasi *Pengolahan Data Multimedia* (Bobot 15%)
- **BAB IV HASIL PENGUJIAN DAN EFISIENSI KOMPRESI ASET**
  - 4.1 Tabel Efisiensi Kompresi Gambar Cutscene (25 Berkas)
  - 4.2 Tabel Kompresi dan Inventarisasi Audio Final (17 Berkas)
  - 4.3 Rekapitulasi Efisiensi Total Aset Multimedia
  - 4.4 Verifikasi dan Pengujian Fungsional (*Headless Tests*)
- **BAB V KESIMPULAN DAN SARAN**
  - 5.1 Kesimpulan
  - 5.2 Saran Pengembangan Lanjutan
- **DAFTAR REFERENSI**
- **LAMPIRAN: PEMBAGIAN TUGAS ANGGOTA KELOMPOK**

---

## BAB I
## PENDAHULUAN

### 1.1 Latar Belakang
Pengembangan gim modern menuntut integrasi lintas disiplin antara desain narasi interaktif, pemrosesan grafika komputer, animasi karakter serta antarmuka, dan manajemen aset multimedia yang efisien. Untuk memadukan kompetensi keempat mata kuliah tersebut ke dalam satu produk perangkat lunak nyata, Kelompok 5 merancang dan membangun prototipe gim detektif naratif 2D *Pixel Art* berjudul ***The Lethe Protocol: Concord 2084***.

Gim ini mengangkat tema *Adventure Puzzle* dan pelestarian budaya lokal dalam balutan estetika *Cyberpunk Noir Nusantara*. Pemain mengendalikan Inspektur Arthur Vance yang menyelidiki peredaran rekaman lagu tidur tradisional terlarang di Kota Concord tahun 2084, sekaligus mengungkap kebenaran mengenai perampasan tanah adat dan penghapusan ingatan kolektif warga oleh birokrasi *The Registry*.

### 1.2 Rumusan Masalah
1. Bagaimana merancang alur narasi interaktif bercabang yang melampaui batas minimal TOR (minimal 3 *ending* dan 10 *node* percabangan) dengan mekanik deduksi yang bermakna?
2. Bagaimana mengimplementasikan transformasi objek 2D (translasi, rotasi, skalasi), kamera, pencahayaan, partikel, dan *shader* kustom pada pipeline *pixel art* 2D secara optimal?
3. Bagaimana menerapkan animasi karakter (`idle`, `walk`, `action`) beserta minimal 5 prinsip animasi agar pergerakan karakter dan UI terasa responsif?
4. Bagaimana mengoptimalkan ukuran aset visual (*cutscene*) dan audio tanpa mengorbankan kualitas penyajian di dalam gim?

### 1.3 Tujuan Proyek
1. Menghasilkan prototipe gim naratif interaktif dengan durasi permainan lebih dari 10 menit (Prolog + Chapter 1–5 + 5 Ending).
2. Menerapkan konsep transformasi grafika komputer, sistem pencahayaan 2D, partikel, dan *shader* GLSL pada **Godot Engine 4.7.2**.
3. Mengimplementasikan animasi karakter, NPC, dan antarmuka dengan 5 prinsip animasi utama.
4. Melakukan kompresi dan manajemen aset multimedia secara terukur serta terdokumentasi (*before*, *after*, dan persentase efisiensi).

### 1.4 Ruang Lingkup dan Luaran
Proyek mencakup pembangunan gim desktop berbasis Godot Engine 4.7.2 (`godot/`), alat bantu kompresi CLI (`tools/compress_assets.sh`), skrip uji otomatis *headless* (`godot/tests/`), serta dokumentasi lengkap (*GDD*, *Storyboard* pada proposal, *UML*, *Laporan Teknis*, *Draft Publikasi*, dan *Pitch Deck*).

---

## BAB II
## ARSITEKTUR SISTEM DAN PERANCANGAN

### 2.1 Lingkungan Pengembangan dan Pipeline 2D
- **Engine:** Godot Engine v4.7.2 (`Forward+` / 2D rendering pipeline).
- **Resolusi & Skalasi:** Kanvas virtual `640x360` (*window override* `1280x720`) dengan mode *stretch* `canvas_items` dan filter tekstur `nearest` untuk menjaga ketajaman piksel *Pixel Art*.
- **Basis Kode:** Terdiri atas 16 skrip aktif di `godot/scripts/`, 5 skrip pengontrol chapter (`chapter_1.gd`–`chapter_5.gd` turunan `chapter_base.gd`), dan 38 berkas *scene* (`.tscn`).

### 2.2 Struktur Modul dan 5 *Autoload Singleton*
Seluruh status lintas-babak dan layanan global dikelola oleh lima *Autoload Singleton* di `godot/scripts/autoload/`:

1. **`GameManager.gd`:** Menyimpan variabel progres (`current_chapter`, `memory_meter`, `suspicion_meter`), inventaris penemuan (`collected_evidence`), daftar deduksi (`unlocked_deductions`), dossier (`unlocked_profiles`, `unlocked_notes`, `unlocked_maps`), `story_flags`, pemuat basis data JSON, serta evaluator ending otomatis (`determine_automatic_ending()`).
2. **`SaveManager.gd`:** Melakukan serialisasi dan deserialisasi 3 slot simpanan (`user://saves/slot_1..3.json`) mencakup koordinat berdiri pemain (`saved_player_position`), peta aktif (`saved_map_id`), meter psikologis, penemuan, dan flag cerita, termasuk migrasi penamaan item lama (`LEGACY_ITEM_MIGRATION`).
3. **`UIManager.gd`:** Orkestrator lapisan UI global (`FadeRect`, `TravelCurtain`, `PauseMenu`, overlay cutscene, *keycap* `[E]`, serta overlay shader `MemoryGlitchOverlay`).
4. **`AudioManager.gd`:** Pengelola audio terpusat dengan 1 pemutar BGM *looping* (`AudioStreamPlayer` bus `"BGM"`) dan *pool* 4 kanal `AudioStreamPlayer` (`SFX_POOL_SIZE = 4`, bus `"SFX"`) agar efek suara yang muncul bersamaan tidak saling memotong.
5. **`SettingsManager.gd`:** Persistensi preferensi volume (`Master`, `BGM`, `SFX`) dan mode tampilan layar penuh (*Fullscreen*).

### 2.3 Arsitektur *Data-Driven* dan Pengontrol Babak
- **Pemisahan Konten & Logika:** Seluruh dialog (`godot/data/dialogues/chapter_1..5_dialogue.json`) dan daftar barang bukti (`godot/data/evidence/evidence_database.json`) disimpan dalam format JSON sehingga perubahan naskah dan lokalisasi kosakata tidak mengganggu logika GDScript.
- **Pewarisan Pengontrol Babak (`chapter_base.gd`):** Kelas induk `ChapterController` menangani inisialisasi BGM per chapter (`BGM_CHAPTER1_2` untuk Ch.1 apartemen, `BGM_INVESTIGATION` untuk kantor/Ch.2–3, `BGM_TENSION` untuk Ch.4–5), *fade-in* layar, serta pengecekan *ambush* `suspicion_meter >= 75` untuk **Ending 4**.
- **Manajemen Sub-Map (`world.gd`):** Mengganti ruangan aktif dalam satu chapter (`_load_map`) sambil mempertahankan state `Player`, `DetectiveNotebook`, dan `ItemCombiner`.

---

## BAB III
## IMPLEMENTASI EMPAT MATA KULIAH TERINTEGRASI

### 3.1 Implementasi *Narrative Game* (Bobot 25%)
Desain naratif dirancang non-linier bercabang dalam bingkai **Prolog + 5 Chapter + 5 Ending** berbasis JSON (`20` entri dialog utama, `23` titik pilihan pemain, `20` bukti mentah, dan `7` entri deduksi).

- **Pelacakan Moral Ganda (*Dual Hidden Meters*):** Setiap keputusan di apartemen (`CH1_TONIC`), ruang interogasi Miller (`EVID-102`), gudang (`EVID-105`), kantor Graves (`EVID-202`), alibi van (`CH3_ALIBI`), konfrontasi Undercity (`EVID-303`), dan briefing fajar (`CH5_BRIEFING`) mengubah dua variabel tersembunyi: `memory_meter` (pemulihan ingatan akan kebenaran) dan `suspicion_meter` (kecurigaan birokrasi/Prescott).
- **Analisis Sintesis & *Core Gate* (`item_combiner.gd` & `exit_trigger.gd`):** Fitur gabung bukti (`[C]`) memiliki integritas **6 HP** (`max_hp = 60`, penalti salah `-10`). Jika HP habis, muncul layar *Game Over* (*Try Again* mengulang awal chapter tanpa cutscene, atau *Main Menu*). Tiap chapter memiliki **1 deduksi inti wajib** (`ch1_core_combined` via `EVID-COMB-102`, `ch2_core_combined` via `EVID-COMB-202`, `ch3_core_combined` via `EVID-COMB-302`, dan `ch4_evidence_combined` via `EVID-COMB-401`) sebelum gerbang keluar terbuka, sementara deduksi opsional menyumbang bonus memori hingga **+53%**.
- **Lokalisasi Kosakata & Keterbacaan:** Istilah disederhanakan agar mudah dipahami pemain (*ampul* → *kapsul*, *tanah ulayat* → *tanah adat*, *neurotoksin* → *racun saraf*, *failsafe* → *pengaman otomatis*, serta penjelasan kontekstual *Tabula Rasa* saat pertama muncul di Chapter 1).
- **Resolusi 5 Ending Otomatis (`GameManager.determine_automatic_ending()`):**
  1. `suspicion_meter >= 75` → **Ending 4** (*Dihapus & Direkondisi Permanen* — penyergapan di Ch.4/Ch.5).
  2. `memory_meter < 50` → **Ending 5** (*Alat yang Patuh*).
  3. `memory_meter >= 70` dan `suspicion_meter < 40` → **Ending 2** (*Kesepian Sang Pemimpin Bayangan*).
  4. `memory_meter >= 70` (`40 <= suspicion_meter < 75`) → **Ending 1** (*Pengorbanan yang Membakar Kota*).
  5. `50 <= memory_meter < 70` (`suspicion_meter < 75`) → **Ending 3** (*Membunuh Ayah untuk Kedua Kalinya*).

### 3.2 Implementasi *Komputer Grafik* (Bobot 25%)
- **Transformasi Objek 2D:**
  - **Translasi:** Pergerakan 4 arah `Player` (`player.gd`, `velocity * speed`), patroli NPC (`npc.gd`: `NPCPrescottWarehouse`, Prescott Ch.5), dan interpolasi linier `ScannerDrone` (`patrol_start.lerp(patrol_end, _progress)`).
  - **Rotasi Prosedural:** `rotating_prop.gd` memutar kipas ventilasi (`ExhaustFanWest`, `ExhaustFanEast`) dan radar (`SecurityRadarHub`) dengan `rotation_degrees = fmod(rotation_degrees + rotation_speed_deg * delta, 360.0)` serta menggambar bilah vektor di `_draw()` (`draw_circle`, `draw_line`, `draw_arc`).
  - **Skalasi:** Gelombang cincin pemindai (`_spawn_holo_scan_effect`) membesar `0.3 → 1.45`, disertai skala buka-tutup `DetectiveNotebook` (`0.12 → 1.0`) dan `ItemCombiner`.
- **Sistem Kamera (`Camera2D`):** Kamera `zoom = 0.85` di `player.gd` menggunakan mode *follow + smoothing* pada map luas (`sub_sector_4`, `sub_sector_4_warehouse`) dan mode statis terpusat pada ruang interior (`apartment_vance`, `indoor_office`).
- **Pencahayaan 2D & Sistem Partikel:** Kombinasi `CanvasModulate` + `PointLight2D` di seluruh interior/gudang, kilatan petir dinamis pada `CanvasLayer` di `chapter_4.gd`, serta `CPUParticles2D` (`AcidRainParticles`, `PhosphorAshParticles`, `UndercitySparks`).
- **Shader GLSL Kustom:**
  - `crt_scanline.gdshader` pada `cutscene_player.tscn`: Gelombang sinus `sin(uv.y * scanline_density * PI + TIME * flicker_speed)` dan *radial vignette* `dot(centered, centered)`.
  - `memory_glitch.gdshader` pada `UIManager.gd`: Memanfaatkan `hint_screen_texture`, pembagian `26` pita horizontal (`floor(uv.y * 26.0)`), pergeseran pita acak (`tear`), pemisahan kanal RGB (*chromatic aberration*), dan kilatan statik sian.

### 3.3 Implementasi *Teknik Animasi* (Bobot 20%)
- **Animasi Karakter & NPC (`AnimatedSprite2D`):**
  - *Idle* (`idle_down/up/left/right`) dan *Walk* (`walk_down/up/left/right`) di `player.gd`.
  - *Action Scan* (`play_action_scan()`) saat menekan `[E]`: mempertahankan arah hadap `last_direction` (bebas kedipan menghadap depan) dan memancarkan laser/cincin holografis.
  - Patroli NPC dengan ayunan langkah vertikal `sin(_walk_bob_t)` (`npc.gd`, `chapter_5.gd`) serta sprite wafat khusus (`wafat.png`) bagi Colin (Ch.2) dan Garrick (Ch.3).
- **Penerapan 5 Prinsip Animasi:**
  1. ***Squash & Stretch*:** Skala sprite `player.gd` saat mulai jalan `(1.10, 0.90)` → berhenti `(0.92, 1.08)`, serta prompt `[E]` di `interactable.gd` `(0.55, 1.38) → (1.15, 0.86) → (1, 1)`.
  2. ***Anticipation*:** Kompresi singkat `(1.12, 0.88)` selama `0.06s` sebelum gelombang scan meluncur (`player.gd`), dan ikon hasil mengecil `(0.25, 0.25)` sebelum membesar (`item_combiner.gd`).
  3. ***Follow Through*:** Overshoot elastis `Tween.TRANS_BACK` + `EASE_OUT` saat kembali ke ukuran normal (`player.gd`, `detective_notebook.gd` `0.26s`, `item_combiner.gd` `0.18s`) dan peluruhan eksponensial `memory_glitch` (`0.55s`).
  4. ***Timing*:** Durasi presisi (`0.06s–0.12s` squash, `0.34s` interval langkah `sfx_walk.ogg`, `0.025s`/karakter teks `DialogueBox`).
  5. ***Ease In Ease Out*:** Kurva `TRANS_CUBIC`, `TRANS_QUAD`, `TRANS_EXPO`, dan `TRANS_BACK` dengan `EASE_IN`/`EASE_OUT` di UI, transisi layar, dan efek scan.

### 3.4 Implementasi *Pengolahan Data Multimedia* (Bobot 15%)
- **Optimasi Gambar Cutscene (`godot/assets/cutscenes/`):**
  - **24 berkas `.jpg`:** *Downscale* dari `2752x1536` ke `1280x720` memakai filter `Image.Resampling.LANCZOS`, lalu dikompresi **lossy DCT Progressive JPEG** kualitas `85` (chroma subsampling + kuantisasi frekuensi tinggi + entropy coding Huffman).
  - **1 berkas `.png` (`chapter3-slide1.png`):** *Downscale* `LANCZOS` (`1672x941 → 1280x720`), kuantisasi palet **256 warna (`FASTOCTREE`)** + *Floyd-Steinberg dithering*, lalu kompresi **lossless DEFLATE**.
- **Optimasi Audio (`godot/assets/audio/`):**
  - Seluruh aset audio (**5 BGM + 12 SFX**) menggunakan format **Ogg Vorbis (`libvorbis`) 44.1 kHz**, yaitu kompresi **lossy berbasis model psikoakustik (*Modified Discrete Cosine Transform* / MDCT)** yang membuang komponen frekuensi di luar ambang pendengaran manusia.
  - **BGM (Stereo, 112 kbps):** Menjaga kedalaman ruang musik latar per babak.
  - **SFX (Mono, 80 kbps + pemangkasan jeda senyap):** Efek suara UI, langkah kaki, pemindaian, dan ketikan teks dikonversi ke 1 kanal mono agar sangat ringan.
- **Otomatisasi Script (`tools/compress_assets.sh`):** Script Bash siap pakai dengan opsi `--audio` (`ffmpeg -c:a libvorbis -q:a 4`), `--images` (`magick -strip -quality 82`), `--all`, dan `--dry-run`, lengkap dengan kalkulasi rangkuman ukuran awal vs akhir.

---

## BAB IV
## HASIL PENGUJIAN DAN EFISIENSI KOMPRESI ASET

### 4.1 Tabel Efisiensi Kompresi Gambar Cutscene (25 Berkas)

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

### 4.2 Tabel Kompresi dan Inventarisasi Audio Final (17 Berkas)

| Nama Berkas Output | Kategori & Spesifikasi Encoding | Ukuran Awal | Ukuran Akhir | Reduksi |
| :--- | :--- | ---: | ---: | ---: |
| `bgm_main_menu.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 12.753,8 KB | 4.195,2 KB | 67,1% |
| `bgm_chapter1_2.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k (Ch.1 Apartemen) | *Ditambahkan akhir* | 1.275,0 KB | - |
| `bgm_investigation.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 5.779,5 KB | 2.287,4 KB | 60,4% |
| `bgm_tension.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 5.574,8 KB | 2.426,5 KB | 56,5% |
| `bgm_ending.ogg` | BGM — Ogg Vorbis 44.1 kHz Stereo 112k | 3.376,3 KB | 1.272,6 KB | 62,3% |
| `sfx_ui_click.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 197,0 KB | 5,5 KB | 97,2% |
| `sfx_text_blip.ogg` | SFX — Trim pulsa 40ms + Vorbis Mono 80k | 554,3 KB | 3,8 KB | 99,3% |
| `sfx_walk.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | *Ditambahkan akhir* | 7,2 KB | - |
| `sfx_evidence_get.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 284,1 KB | 15,5 KB | 94,5% |
| `sfx_notebook_open.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 294,2 KB | 17,0 KB | 94,2% |
| `sfx_notebook_close.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 370,4 KB | 19,3 KB | 94,8% |
| `sfx_combiner_open.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 213,3 KB | 10,3 KB | 95,2% |
| `sfx_combiner_close.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 179,9 KB | 8,9 KB | 95,0% |
| `sfx_combine_success.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 247,9 KB | 15,9 KB | 93,6% |
| `sfx_combine_fail.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 36,7 KB | 17,5 KB | 52,3% |
| `sfx_door.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 327,2 KB | 11,5 KB | 96,5% |
| `sfx_scan.ogg` | SFX — Ogg Vorbis 44.1 kHz Mono 80k | 143,5 KB | 7,3 KB | 94,9% |
| **Total Audio Terukur Awal (15 file)** | **4 BGM + 11 SFX** | **30.333,0 KB** | **10.314,4 KB** | **66,0%** |
| **Total Audio Final Terpasang (17 file)** | **5 BGM (`11.456,7 KB`) + 12 SFX (`139,8 KB`)** | - | **11.596,5 KB (11,32 MiB)** | - |

### 4.3 Rekapitulasi Efisiensi Total Aset Multimedia (Batch Terukur Awal)

| Kelompok Aset | Jumlah Berkas | Total Ukuran Awal | Total Ukuran Akhir | Total Penghematan |
| :--- | :---: | ---: | ---: | :---: |
| Gambar Cutscene (JPG + PNG) | 25 | 53.253,9 KB (52,01 MiB) | 3.452,4 KB (3,37 MiB) | **93,5%** |
| Audio Terukur Awal (BGM + SFX OGG) | 15 | 30.333,0 KB (29,62 MiB) | 10.314,4 KB (10,07 MiB) | **66,0%** |
| **TOTAL GABUNGAN TERUKUR** | **40 berkas** | **83.586,9 KB (81,63 MiB)** | **13.766,8 KB (13,44 MiB)** | **83,5%** |

### 4.4 Verifikasi dan Pengujian Fungsional (*Headless Tests*)
Seluruh alur permainan diverifikasi menggunakan tujuh skrip pengujian otomatis di `godot/tests/`:
- `smoke_test.gd` (uji 15 scene utama, Save/Load, Settings, dan BGM/SFX), `test_interaction.gd`, `test_chapter1_extended.gd`, `test_ch1_to_ch2.gd`, `test_ch2_colin_cutscene.gd`, `test_ch2_to_ch3.gd`, dan `test_ch4_ch5.gd`.
- Pengujian memastikan tidak ada kebocoran node/resource (*exit code 0*), validasi *Core Gate* (`ch1..ch3_core_combined`, `ch4_evidence_combined`), kemunculan tertunda bukti Colin, puzzle `DialLockUI` (`1-2-0-9-4`), serta ketercapaian kelima cabang ending.

---

## BAB V
## KESIMPULAN DAN SARAN

### 5.1 Kesimpulan
1. Seluruh spesifikasi teknis TOR dari empat mata kuliah (*Narrative Game*, *Komputer Grafik*, *Teknik Animasi*, dan *Pengolahan Data Multimedia*) telah berhasil diintegrasikan ke dalam satu prototipe gim utuh ***The Lethe Protocol: Concord 2084***.
2. Gim memiliki **Prolog + 5 Chapter**, **23 titik pilihan dialog**, **7 kombinasi bukti** dengan batas **6 HP**, serta **5 cabang ending** yang seluruhnya dapat dicapai dan tervalidasi melalui pengujian otomatis.
3. Optimasi aset multimedia berhasil menghemat ruang penyimpanan hingga **93,5%** pada 25 gambar *cutscene* dan menjaga total ukuran 17 berkas audio `.ogg` tetap ringan (`11,32 MiB`) tanpa menurunkan kualitas penyajian.

### 5.2 Saran Pengembangan Lanjutan
1. Menambahkan enkripsi atau *checksum* ringan pada berkas simpanan `user://saves/slot_*.json` apabila gim dirilis ke publik agar tidak mudah dimodifikasi secara manual.
2. Menyediakan opsi *remapping* tombol kontrol dan variasi resolusi jendela tambahan pada `SettingsManager.gd` untuk meningkatkan aksesibilitas perangkat.
3. Melakukan ekspor *Release Candidate* ke format biner target (*Windows `.exe` / Linux `.x86_64`*) untuk distribusi di luar editor Godot.

---

## DAFTAR REFERENSI

1. Godot Engine Contributors. (2025). *Godot Engine Documentation (4.x): 2D Rendering, Shaders, Animation, and Audio Streams*. Tersedia di: https://docs.godotengine.org/
2. Thomas, F., & Johnston, O. (1981). *The Illusion of Life: Disney Animation*. New York: Hyperion. (Acuan 12 Prinsip Animasi: *Squash & Stretch*, *Anticipation*, *Follow Through*, *Timing*, *Ease In Ease Out*).
3. Wallace, G. K. (1992). "The JPEG Still Picture Compression Standard." *IEEE Transactions on Consumer Electronics*, 38(1), xviii–xxxiv. (Acuan kompresi *lossy* DCT pada citra JPEG).
4. Xiph.Org Foundation. (2020). *Vorbis I Specification*. Tersedia di: https://xiph.org/vorbis/doc/Vorbis_I_spec.html (Acuan kompresi audio psikoakustik MDCT Ogg Vorbis).
5. FFmpeg Developers. (2025). *FFmpeg Documentation: libvorbis Audio Encoder*. Tersedia di: https://ffmpeg.org/ffmpeg-codecs.html#libvorbis
6. ImageMagick Studio LLC. (2025). *ImageMagick Command-Line Tools Documentation*. Tersedia di: https://imagemagick.org/script/command-line-options.php
7. Program Studi Ilmu Komputer, FPMIPA UPI. (2026). *Terms of Reference (TOR) Capstone Project Terintegrasi*. Bandung: Universitas Pendidikan Indonesia.

---

## LAMPIRAN
## PEMBAGIAN TUGAS ANGGOTA KELOMPOK 5

> *Catatan: Silakan isi rincian peran, mata kuliah terkait, dan kontribusi masing-masing anggota di bawah ini.*

| No | Nama Anggota | NIM | Peran / Mata Kuliah | Rincian Tugas dan Kontribusi |
| :-: | :--- | :---: | :--- | :--- |
| 1 | Harri Supriadi | 2405547 | `[Isi Peran / Mata Kuliah]` | `[Isi rincian tugas dan kontribusi di sini]` |
| 2 | Maula Mirza Ananda | 2407087 | `[Isi Peran / Mata Kuliah]` | `[Isi rincian tugas dan kontribusi di sini]` |
| 3 | Muhiban Fadlan Nursaid | 2400382 | `[Isi Peran / Mata Kuliah]` | `[Isi rincian tugas dan kontribusi di sini]` |
| 4 | Zahran Zaidan Saputra | 2415429 | `[Isi Peran / Mata Kuliah]` | `[Isi rincian tugas dan kontribusi di sini]` |
| 5 | Zharfan Faza Wibawa | 2403995 | `[Isi Peran / Mata Kuliah]` | `[Isi rincian tugas dan kontribusi di sini]` |
