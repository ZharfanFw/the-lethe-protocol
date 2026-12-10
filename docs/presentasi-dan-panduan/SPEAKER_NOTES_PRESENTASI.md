# Speaker Notes Presentasi & Panduan Codebase

**The Lethe Protocol: Concord 2084**  
Panduan bicara (*speaker notes*) untuk presentasi Capstone Kelompok 5 beserta penjelasan struktur *codebase* agar mudah dipahami dan siap menjawab pertanyaan dosen.

---

## 1. Speaker Notes per Mata Kuliah (Siap Baca saat Presentasi)

### A. Mata Kuliah *Narrative Game* (Bobot 25%)
> *"Dari sisi Narrative Game, kami membangun gim detektif 2D bertema Cyberpunk Noir Nusantara dengan struktur Prolog, 5 Chapter, dan 5 Ending yang benar-benar dipengaruhi keputusan pemain."*

**Poin Kunci yang Disampaikan:**
1. **Struktur Data-Driven (JSON):** Seluruh naskah dialog (`20` entri utama, `23` titik pilihan) dan `20` data bukti disimpan terpisah di `godot/data/dialogues/chapter_1..5_dialogue.json` dan `godot/data/evidence/evidence_database.json`, sehingga cerita mudah diubah tanpa membongkar kode.
2. **Dua Meter Tersembunyi (`Memory` & `Suspicion`):** Setiap pilihan moral di dialog menggeser ingatan Arthur (`memory_meter`) atau kecurigaan birokrasi/Prescott (`suspicion_meter`).
3. **Mekanik Deduksi & *Core Gate* (`[C]`):** Pemain tidak hanya membaca teks, tapi harus menggabungkan pasangan bukti di *Analisis Sintesis* (`item_combiner.gd`) berkapasitas **6 HP** (salah gabung `-10` poin / `1 HP`; jika habis muncul UI *Game Over* dengan *Try Again* ke awal chapter). Setiap chapter punya **1 deduksi inti wajib** agar tidak bisa asal lewat, sementara deduksi opsional memberi bonus memori (`+53%` total dari seluruh 7 kombinasi) untuk membuka ending memori tinggi (`>= 70%`).
4. **5 Cabang Ending Otomatis:** Dievaluasi di `GameManager.determine_automatic_ending()`:
   - **Ending 4** (*Suspicion >= 75*): disergap di awal Ch.4 atau terminal Ch.5.
   - **Ending 5** (*Memory < 50*): jadi pion patuh *The Registry*.
   - **Ending 2** (*Memory >= 70 & Suspicion < 40*): reformasi senyap dari balik bayang-bayang (*Best Ending*).
   - **Ending 1** (*Memory >= 70 & Suspicion 40–74*): kebenaran disiarkan, kota terbakar anarki.
   - **Ending 3** (*Memory 50–69*): menghancurkan kunci demi kedamaian palsu.

---

### B. Mata Kuliah *Komputer Grafik* (Bobot 25%)
> *"Dari sisi Komputer Grafik, kami menerapkan pipeline 2D pixel-art dengan shader GLSL kustom, pencahayaan dinamis 2D, dan grafika prosedural."*

**Poin Kunci yang Disampaikan:**
1. **Viewport & Pixel Crispness:** Resolusi dasar `640x360` (*window override* `1280x720`, stretch `canvas_items`, filter `nearest`) agar sprite *pixel art* tetap tajam saat diperbesar.
2. **Shader GLSL Kustom (`godot/assets/shaders/`):**
   - `crt_scanline.gdshader`: efek garis pindai monitor CRT (`sin` wave pada UV) + *radial vignette* pada cutscene.
   - `memory_glitch.gdshader`: membaca `hint_screen_texture`, memecah layar per pita horizontal (*tear*), memisahkan kanal RGB (*chromatic aberration*), dan memicu kilatan sian saat ingatan Arthur kembali.
3. **Pencahayaan 2D Dinamis:** Menggunakan `CanvasModulate` untuk nuansa gelap *noir* dipadukan `PointLight2D` pada titik fokus ruangan (apartemen, kantor Graves, pos & gudang Sub-Sektor 4), ditambah overlay kilatan petir di Chapter 4 (`CanvasLayer`).
4. **Grafika Prosedural:** Kipas/radar berputar (`RotatingProp._draw()` dengan `draw_circle`, `draw_line`, `draw_arc`), cincin & laser pemindai holografis (`Line2D` di `player.gd`), serta pratinjau foto tiap map di *Detective Notebook*.

---

### C. Mata Kuliah *Teknik Animasi* (Bobot 20%)
> *"Untuk Teknik Animasi, kami tidak hanya memakai sprite jalan 4 arah, tetapi menerapkan 5 prinsip animasi langsung di dalam pergerakan karakter, aksi, dan UI."*

**Poin Kunci yang Disampaikan:**
1. ***Squash & Stretch*:** Sprite Arthur memipih saat mulai melangkah `(1.1, 0.9)` dan memantul saat berhenti `(0.92, 1.08)` menggunakan `Tween.TRANS_BACK` (`player.gd`).
2. ***Anticipation*:** Saat menekan `[E]` (`play_action_scan()`), karakter melakukan kompresi singkat sebelum memancarkan efek pemindai holografis—tanpa mengubah arah hadap sprite.
3. ***Secondary Action*:** Efek *bobbing* langkah NPC patroli (`npc.gd`), rotasi kipas/radar, patroli drone sensor (`ScannerDrone`), serta partikel `CPUParticles2D` (hujan asam di gudang, abu fosfor & percikan api di Undercity).
4. ***Follow-Through & Overlapping Action*:** Efek ketik teks (*typewriter*) `DialogueBox`, animasi buka-tutup `DetectiveNotebook` & `ItemCombiner`, serta peluruhan eksponensial efek *glitch* memori.
5. ***Staging*:** Pengarahan mata pemain lewat kolam cahaya `PointLight2D`, prompt tombol `[E]` yang memantul, dan sprite khusus jenazah (`wafat.png`) Colin & Garrick.

---

### D. Mata Kuliah *Pengolahan Data Multimedia* (Bobot 15%)
> *"Pada aspek Pengolahan Data Multimedia, seluruh aset gambar cutscene dan audio kami kompresi dan ukur secara terkuantifikasi tanpa mengorbankan kualitas."*

**Poin Kunci yang Disampaikan:**
1. **Kompresi Gambar Cutscene (25 file → hemat 93,5%):**
   - `24` slide `.jpg` di-*downscale* dari `2752x1536` ke `1280x720` dengan filter **LANCZOS**, lalu dikompresi **lossy DCT Progressive JPEG** kualitas `85` (`51,2 MB → 3,2 MB`).
   - `1` slide `.png` (`chapter3-slide1.png`) di-*downscale* ke `1280x720`, dikuantisasi palet **256 warna (`FASTOCTREE`)** + ***Floyd-Steinberg dithering***, lalu dikompresi **lossless DEFLATE** (`2,0 MB → 257,9 KB`).
2. **Kompresi Audio (BGM & SFX):**
   - Semua audio mentah (`.mp3`, `.wav`, `.mpeg`) dikonversi ke **Ogg Vorbis (`libvorbis`) 44.1 kHz**, yaitu kompresi **lossy berbasis model psikoakustik (MDCT)**.
   - **5 BGM** (termasuk musik khusus Chapter 1–2 `bgm_chapter1_2.ogg` & Chapter 3 `bgm_investigation.ogg`) disetel **Stereo 112 kbps**; **SFX** (termasuk `sfx_text_blip.ogg` 40ms dan `sfx_walk.ogg`) disetel **Mono 80 kbps** + pemangkasan jeda senyap agar super ringan.
3. **Otomatisasi Script (`tools/compress_assets.sh`):**
   - Tersedia *CLI tool* siap pakai di `tools/compress_assets.sh` untuk mereplikasi proses kompresi (`--audio` via `ffmpeg libvorbis`, `--images` via ImageMagick `-strip -quality 82`, dan `--dry-run` untuk simulasi tanpa menimpa file).

---

## 2. Panduan Memahami *Codebase* (Peta Cepat)

Jika dosen bertanya *"Bagaimana arsitektur kodenya?"*, cukup ingat pembagian **5 folder utama** di dalam `godot/`:

1. **`scripts/autoload/` (5 Otak Utama yang Selalu Aktif Sepanjang Game):**
   - `GameManager.gd` → Menyimpan state game (`current_chapter`, `memory_meter`, `suspicion_meter`, `collected_evidence`, `story_flags`), membaca file JSON, dan menentukan Ending 1–5.
   - `SaveManager.gd` → Menyimpan & memuat 3 slot save ke file JSON (`user://saves/slot_1..3.json`).
   - `UIManager.gd` → Mengatur transisi layar hitam (`FadeRect`), efek *Memory Glitch*, dan `PauseMenu`.
   - `AudioManager.gd` → Memutar 1 BGM *looping* dan memiliki 4 kanal SFX agar suara efek tidak saling memotong.
   - `SettingsManager.gd` → Menyimpan pengaturan volume Master/BGM/SFX dan Fullscreen.

2. **`scenes/chapters/` (`chapter_base.gd` + `chapter_1..5.gd`):**
   - `chapter_base.gd` adalah induk semua chapter: mengatur BGM sesuai chapter (apartemen vs kantor/investigasi, Ch.4–5 *tension*), mengecek *Core Gate* (kombinasi bukti wajib sebelum keluar chapter), dan mengecek apakah `suspicion >= 75` untuk memicu **Ending 4** di Ch.4.
   - **`chapter_1.gd` (Apartemen Arthur → Kantor Sub-Sektor 4 → Gudang):**
     - Mengatur transisi BGM dari musik apartemen ke musik investigasi saat masuk kantor.
     - Memuat NPC Miller & Prescott, termasuk **patroli Prescott** bolak-balik di area gudang.
     - Menyediakan bukti awal (`EVID-102`, `EVID-103`, `EVID-104`, `EVID-105`) dan mengunci pintu keluar sampai kombinasi wajib `EVID-102 + EVID-104` selesai.
   - **`chapter_2.gd` (Van Taktis & Kematian Colin):**
     - Menampilkan dialog interogasi awal dengan Colin Ward dan laporan ke Komandan Graves.
     - Setelah event kematian Colin, sprite Colin berubah ke pose wafat dan **memunculkan 2 bukti baru** (`EVID-203`, `EVID-204`) beserta pratinjau gambarnya agar pemain sadar ada petunjuk baru.
     - Pintu keluar terbuka setelah kombinasi wajib `EVID-203 + EVID-204` menghasilkan sandi `1-2-0-9-4`.
   - **`chapter_3.gd` (Sektor 0 & Undercity):**
     - Memuat **Scanner Drone** yang berpatroli (jika menabrak/terdeteksi, memengaruhi alur/dialog) dan **Dial Lock** (`1-2-0-9-4`) untuk membuka brankas berisi `EVID-301` dan `EVID-302`.
     - Di area Undercity, pemain bertemu **Garrick Shaw** (pilihan tembak fosfor vs selamatkan Shaw yang sangat memengaruhi *Memory* & *Suspicion*) dan mengolah `EVID-303` hingga membentuk *Master Override Key* (`EVID-COMB-302`).
   - **`chapter_4.gd` (Arsip Terlarang):**
     - Jika `suspicion >= 75` saat masuk chapter ini, langsung memicu *ambush* **Ending 4**.
     - Mengatur atmosfer ketegangan (BGM *tension*, efek petir/glitches), pencarian `EVID-402` & `EVID-403`, serta kombinasi wajib `EVID-COMB-401`.
   - **`chapter_5.gd` (Terminal Inti The Registry):**
     - Mengatur konfrontasi akhir di Terminal Inti, pilihan dialog penutup (`CH5_BRIEFING`), lalu memanggil `GameManager.determine_automatic_ending()` untuk memutar cutscene **Ending 1, 2, 3, 4, atau 5**.

3. **`scripts/` (Mekanik Gameplay & UI):**
   - `player.gd` → Gerak **WASD**, animasi *Squash & Stretch*, suara langkah (`sfx_walk.ogg`), dan animasi scan `[E]`.
   - `world.gd` → Mengganti sub-map ruangan (`_load_map`) dan memindahkan node `Player` ke map aktif.
   - `dialogue_box.gd` → Menampilkan teks bertahap (*typewriter*) + suara ketik `sfx_text_blip.ogg` + tombol pilihan bercabang.
   - `detective_notebook.gd` → Buku catatan `[Tab]` dengan 4 tab (`Penemuan`, `Catatan`, `Profil`, `Peta` berpratinjau foto tiap lokasi).
   - `item_combiner.gd` → Mesin sintesis `[C]` berkapasitas 6 HP dengan UI *Game Over* (`Try Again` ke awal chapter tanpa cutscene / `Main Menu`).

4. **`data/`:** File JSON mentah untuk dialog (`dialogues/*.json`) dan daftar bukti/resep (`evidence/evidence_database.json`).
5. **`tests/`:** 7 skrip pengujian otomatis *headless* (`smoke_test.tscn`, `test_ch1_to_ch2.tscn`, dst.) untuk memastikan alur dari Menu sampai Ending berjalan bebas *error*.

---

## 3. Simulasi Tanya-Jawab Dosen (Cheat Sheet)

- **T: Kenapa pakai Godot dan memisahkan dialog/bukti ke JSON?**  
  *J:* Agar logika kode (*GDScript*) terpisah dari konten cerita (*data-driven*), memudahkan penulisan 5 chapter + 23 cabang dialog tanpa risiko merusak skrip utama.
- **T: Bagaimana mencegah pemain asal menebak kombinasi bukti (*brute-force*)?**  
  *J:* `ItemCombiner` memiliki batas integritas **6 HP** (salah gabung `-1 HP`); jika habis, muncul layar *Game Over* yang mengembalikan pemain ke awal chapter. Selain itu, deskripsi bukti saling memberi petunjuk tematik tanpa membocorkan pasangan secara gamblang.
- **T: Apa bedanya kompresi gambar `.jpg` dan `.png` di proyek ini?**  
  *J:* Slide cutscene `.jpg` memakai kompresi *lossy* DCT Progressive JPEG (ukuran turun ~93,8% karena banyak gradasi warna), sedangkan `chapter3-slide1.png` memakai *downscale* LANCZOS + kuantisasi 256 warna + kompresi *lossless* DEFLATE PNG.
- **T: Bagaimana cara menguji bahwa kelima ending benar-benar bisa dicapai?**  
  *J:* Selain *playtest* manual, kami membuat 7 skrip uji otomatis *headless* di `godot/tests/` yang memverifikasi alur Ch.1–Ch.5, *Core Gate*, *Dial Lock* `12094`, dan evaluasi kelima ending.
