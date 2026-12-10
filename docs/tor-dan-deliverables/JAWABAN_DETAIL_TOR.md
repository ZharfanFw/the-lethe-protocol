# Penjelasan Detail Pemenuhan TOR Capstone Project

**The Lethe Protocol: Concord 2084**  
*Pemetaan lengkap setiap poin & sub-poin pada [TOR_CAPSTONE.md](TOR_CAPSTONE.md) terhadap implementasi aktual di repositori.*

---

## A. Latar Belakang
Industri gim menuntut kolaborasi lintas disiplin antara desain narasi, grafika komputer, animasi, dan pengolahan data multimedia. Proyek ini mewujudkan integrasi keempat bidang tersebut dalam satu prototipe gim detektif 2D *Pixel Art* berjudul ***The Lethe Protocol: Concord 2084*** menggunakan **Godot Engine 4.7.2**.

---

## B. Tema
**Tema TOR:** *"Interactive Narrative Game for Education, Culture, Social Campaign, atau Entertainment"*  
**Implementasi:** Mengusung **Adventure Puzzle Game & Pelestarian Budaya Lokal** dalam balutan *Cyberpunk Noir Nusantara* — mengangkat nilai aksara Nusantara, kidung leluhur, dan kritik sosial perampasan tanah adat oleh rezim *The Registry* di Kota Concord tahun 2084.

---

## C. Tujuan
1. **Transformasi grafika komputer:** Diterapkan melalui translasi gerak karakter/NPC, rotasi prosedural kipas & radar, skalasi UI/efek, kamera 2D dinamis, pencahayaan, partikel, dan shader GLSL.
2. **Narasi interaktif bercabang:** 5 Chapter + Prolog dengan `23` titik pilihan dialog dan 2 meter psikologis (*Memory* & *Suspicion*) menuju 5 cabang ending.
3. **Animasi karakter & objek:** Animasi `idle_*`, `walk_*`, `scan` (aksi), rotasi prop, dan 5 prinsip animasi aktif di gameplay & UI.
4. **Pengolahan aset multimedia efisien:** Kompresi 25 gambar cutscene (`-93,5%`), seluruh BGM (5 berkas) dan SFX (12 berkas) ke Ogg Vorbis 44.1 kHz.
5. **Siap dipresentasikan:** Lengkap dengan *GDD.pdf*, *UML*, *Laporan Teknis*, *Publikasi*, *Speaker Notes*, *Kunci Jawaban*, dan 7 skrip pengujian otomatis.

---

## D. Luaran
1. **Produk Utama:**
   - Prototipe gim interaktif lengkap di `godot/` (`project.godot` → `main_menu.tscn`).
   - Durasi gameplay > 10 menit (Prolog + Chapter 1–5 + 5 Ending).
2. **Dokumen (`docs/tor-dan-deliverables/`):**
   - **GDD:** `GDD.pdf` & `GDD.md` (termasuk 5 tangkapan layar in-game di `screenshots/`).
   - **Storyboard:** Tercantum pada `Proposal Capstone Project Kelompok 5.md`.
   - **UML Sederhana:** `UML_DIAGRAMS.md` (Use Case Diagram, 2 Activity Diagram, Sequence Diagram).
   - **Laporan Teknis:** `LAPORAN_TEKNIS.md` (implementasi 4 mata kuliah + tabel efisiensi kompresi).
   - **Publikasi:** `PUBLIKASI.md` (draft artikel ilmiah format IMRaD).
3. **Media Pendukung:** Video Demo, Poster Proyek, dan Pitch Deck Final (dilengkapi panduan bicara di `docs/presentasi-dan-panduan/SPEAKER_NOTES_PRESENTASI.md`).

---

## E. Spesifikasi Teknis (Detail per Poin Kecil)

### 1. Narrative Game (Bobot 25%)
- **Premis Cerita:** Di Concord 2084, warga kehilangan ingatan masa lalu akibat suplemen *The Tonic* dan *Project Tabula Rasa*. Inspektur Arthur Vance menyelidiki kaset lagu tidur Nusantara ilegal dan menyadari dirinya sendiri adalah Kepala Arsitek Kognitif penanam *Protokol Jayabaya*.
- **Tokoh Utama:** **Inspektur Arthur Vance** (Unit V-09), didampingi **Detective Miles Prescott**, **Direktur Lucian Graves**, **Colin Ward (Sparrow)**, **Garrick Shaw**, dan **Miller (Tahanan 402)**.
- **Konflik:** Konflik batin antara kepatuhan terhadap birokrasi *The Registry* (menjaga *Suspicion* rendah) vs mengungkap pembunuhan ayahnya (**Edward Vance**) dan membebaskan ingatan warga (*Memory* tinggi).
- **Minimal 3 Ending (Terpenuhi: 5 Ending):** Dievaluasi di `GameManager.determine_automatic_ending()` (`godot/scripts/autoload/GameManager.gd`):
  - **Ending 1:** *Pengorbanan yang Membakar Kota* (`memory >= 70`, `40 <= suspicion < 75`).
  - **Ending 2:** *Kesepian Sang Pemimpin Bayangan* (`memory >= 70`, `suspicion < 40`).
  - **Ending 3:** *Membunuh Ayah untuk Kedua Kalinya* (`50 <= memory < 70`, `suspicion < 75`).
  - **Ending 4:** *Dihapus & Direkondisi Permanen* (`suspicion >= 75` — ambush Ch.4 / Ch.5).
  - **Ending 5:** *Alat yang Patuh* (`memory < 50`, `suspicion < 75`).
- **Minimal 10 Node Percabangan (Terpenuhi: 23 Titik Pilihan):** Tersebar di `godot/data/dialogues/chapter_1..5_dialogue.json` (Ch.1: 14, Ch.2: 2, Ch.3: 5, Ch.5: 2), ditambah `7` resep sintesis di `item_combiner.gd` (*Core Gate* wajib tiap chapter + opsional).

### 2. Komputer Grafik (Bobot 25%)
- **Transformasi Objek:**
  - **Translasi:** Pergerakan 4 arah `Player` (`player.gd`, `velocity * speed`), patroli NPC (`npc.gd`: `NPCPrescottWarehouse`, Prescott Ch.5), dan patroli `ScannerDrone` (`scanner_drone.gd`: `patrol_start.lerp(patrol_end, _progress)`).
  - **Rotasi:** Diimplementasikan secara prosedural di `godot/scripts/common/rotating_prop.gd` (`rotation_degrees = fmod(rotation_degrees + rotation_speed_deg * delta, 360.0)`) untuk kipas ventilasi (`ExhaustFanWest`, `ExhaustFanEast` di `sub_sector_4.tscn`) dan radar (`SecurityRadarHub` di `ch3_sector0.tscn`).
  - **Skalasi:** Efek elastis `animated_sprite.scale` di `player.gd`, skala prop item `Sprite2D` di `interactable.gd` & `chapter_4.gd`, skala buka/tutup `DetectiveNotebook` dan `ItemCombiner`, serta efek zoom/memancar ring scan (`fx.scale` `0.3 → 1.45`).
- **Camera System:** `Camera2D` (`zoom 0.85`) di `player.gd` (`set_map_bounds`) dengan mode *follow + smoothing* untuk map luas (`sub_sector_4.tscn`, `sub_sector_4_warehouse.tscn`) dan mode statis terpusat untuk ruang interior (`apartment_vance.tscn`, `indoor_office.tscn`).
- **Particle System (`CPUParticles2D`):**
  - `AcidRainParticles` di `sub_sector_4_warehouse.tscn` (hujan asam).
  - `PhosphorAshParticles` dan `UndercitySparks` di `ch3_undercity.tscn` (abu fosfor & percikan listrik).
- **Lighting (`CanvasModulate` + `PointLight2D`):**
  - `apartment_vance.tscn`: `NoirModulate` + `MirrorNeonLight` & `DeskLampLight`.
  - `sub_sector_4.tscn`: `SubSectorModulate` + `InterrogationLight` & `DeskLight`.
  - `sub_sector_4_warehouse.tscn`: `WarehouseModulate` + `VentNeonLight` & `GeneratorLight`.
  - `indoor_office.tscn`: `OfficeNoirModulate` + `ExecutiveDeskLight` & `ArchiveTerminalLight`.
  - Plus kilatan petir dinamis (`_lightning_rect` pada `CanvasLayer`) di `chapter_4.gd`.
- **Shader Sederhana (`.gdshader`):**
  - `godot/assets/shaders/crt_scanline.gdshader` pada `cutscene_player.tscn` (gelombang `sin` scanline + vignette).
  - `godot/assets/shaders/memory_glitch.gdshader` pada `UIManager.gd` (`MemoryGlitchOverlay` menggunakan `hint_screen_texture`, robekan pita horizontal, dan pemisahan kanal RGB).
- **2D Rendering Pipeline:** Kanvas `640x360` (*window override* `1280x720`), `canvas_items`, dan filter `nearest` (`project.godot`).

### 3. Teknik Animasi (Bobot 20%)
- **Idle Animation:** `idle_down`, `idle_up`, `idle_left`, `idle_right` pada `AnimatedSprite2D` di `player.gd` (`_play_idle_animation()`) dan `npc.gd` (`_reset_patrol_idle()`).
- **Walk Animation:** `walk_down`, `walk_up`, `walk_left`, `walk_right` di `player.gd` (`_play_walk_animation()`) saat input `WASD` aktif, serta animasi jalan + *bobbing* vertikal `sin(_walk_bob_t)` untuk patroli Prescott di `npc.gd` dan `chapter_5.gd`.
- **Action Animation:** `play_action_scan()` di `player.gd` dipicu otomatis dari `interactable.gd` saat menekan `[E]`, memancarkan gelombang ring & laser holografis (`_spawn_holo_scan_effect()`) sambil mempertahankan arah hadap karakter.
- **5 Prinsip Animasi:**
  1. **Squash and Stretch:** `player.gd` saat mulai bergerak `(1.1, 0.9)`, berhenti `(0.92, 1.08)`, saat scan `(1.12, 0.88) → (0.94, 1.07)`, serta prompt keycap `[E]` di `interactable.gd` `(0.55, 1.38) → (1.15, 0.86) → (1, 1)`.
  2. **Anticipation:** Kompresi singkat sebelum gelombang scan meluncur di `player.gd` (`play_action_scan`) dan skala mengecil `(0.25, 0.25)` sebelum ikon hasil sintesis membesar di `item_combiner.gd`.
  3. **Follow Through:** Overshoot elastis `Tween.TRANS_BACK` pada akhir animasi `player.gd`, ikon hasil `item_combiner.gd`, dan prompt `[E]` `interactable.gd`, serta peluruhan eksponensial `memory_glitch` di `UIManager.gd`.
  4. **Timing:** Durasi presisi pada tiap interaksi (`0.06s–0.12s` squash, `0.20s–0.26s` buka/tutup `DetectiveNotebook`, `0.34s` interval langkah `sfx_walk.ogg`, `0.025s/karakter` *typewriter* `DialogueBox`).
  5. **Ease In Ease Out:** Penerapan `Tween.EASE_IN`, `Tween.EASE_OUT`, `Tween.TRANS_CUBIC`, `Tween.TRANS_QUAD`, dan `Tween.TRANS_EXPO` pada `detective_notebook.gd`, `item_combiner.gd`, `player.gd`, dan `UIManager.gd`.

### 4. Pengolahan Data Multimedia (Bobot 15%)
- **Optimasi Gambar & Kompresi:**
  - **24 Cutscene `.jpg`:** *Downscale* `LANCZOS` (`2752x1536 → 1280x720`) + **kompresi *lossy* DCT Progressive JPEG** Q=85 (`51.213,3 KB → 3.194,6 KB`, **-93,8%**).
  - **1 Cutscene `.png` (`chapter3-slide1.png`):** *Downscale* `LANCZOS` (`1672x941 → 1280x720`) + kuantisasi palet **256 warna (`FASTOCTREE`)** + *Floyd-Steinberg dithering* + **kompresi *lossless* DEFLATE** (`2.040,7 KB → 257,9 KB`, **-87,4%**).
- **Optimasi Audio (Ogg Vorbis `libvorbis` 44.1 kHz — *Lossy* Psikoakustik MDCT):**
  - **5 BGM** (Stereo 112 kbps): `bgm_main_menu.ogg`, `bgm_chapter1_2.ogg`, `bgm_investigation.ogg`, `bgm_tension.ogg`, `bgm_ending.ogg`.
  - **12 SFX** (Mono 80 kbps + *trim* senyap): `sfx_ui_click.ogg`, `sfx_text_blip.ogg` (potongan pulsa 40ms), `sfx_walk.ogg`, `sfx_evidence_get.ogg`, `sfx_notebook_open/close.ogg`, `sfx_combiner_open/close.ogg`, `sfx_combine_success/fail.ogg`, `sfx_door.ogg`, `sfx_scan.ogg`.
- **Manajemen Aset Multimedia:** Terstruktur per kategori di `godot/assets/{audio/bgm, audio/sfx, cutscenes, items, map, shaders, wallpaper}` dan dikelola terpusat oleh `AudioManager.gd` + `GameManager.gd`.
- **Otomatisasi Kompresi (`tools/compress_assets.sh`):** Script Bash siap pakai untuk menjalankan ulang kompresi audio (`ffmpeg -c:a libvorbis -q:a 4` dari `.wav`/`.mp3` ke `.ogg`) dan gambar cutscene (`magick -strip -quality 82` ke `.jpg`), lengkap dengan mode `--dry-run`, `--audio`, `--images`, dan `--all`.
- **Pelaporan Metrik (Before, After, Efisiensi %):** Tercantum lengkap per berkas pada tabel Bagian 3 di `docs/tor-dan-deliverables/LAPORAN_TEKNIS.md` (total awal 25 cutscene `53.253,9 KB` → `3.452,4 KB`, efisiensi **93,5%**).

---

## F. Metode Pelaksanaan & G. Format Kelompok
- **Tahap 1–4:** Dijalankan berurutan dari Pra-Produksi (*Proposal*), Produksi (*Alpha*), Pengujian (`7` skrip uji *headless* Godot di `godot/tests/` + playtest manual), hingga Finalisasi (*Release Candidate* & dokumentasi).
- **Kelompok 5 (5 Mahasiswa):** Harri Supriadi (2405547), Maula Mirza Ananda (2407087), Muhiban Fadlan Nursaid (2400382), Zahran Zaidan Saputra (2415429), Zharfan Faza Wibawa (2403995).
