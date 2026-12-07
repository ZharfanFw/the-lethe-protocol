# Checklist & Spesifikasi Detail Finalisasi — The Lethe Protocol: Concord 2084

Dokumen ini adalah panduan kerja **satu-per-satu** untuk tim hingga build final minggu depan.  
Gunakan checkbox `[ ]` / `[x]` untuk melacak progres. Semua path file, ID item, dan nama script mengacu langsung pada kondisi codebase saat ini.

---

## Ringkasan Progres per Aspek TOR

| Aspek TOR | Bobot | Sudah Ada (`[x]`) | Belum Ada (`[ ]`) |
| :--- | :---: | :--- | :--- |
| **1. Narrative Game** | 25% | Premis, tokoh, 5 chapter, >10 cabang dialog, 5 ending | Playtest penuh ≥ 10 menit, verifikasi map Ch.4 (`ch4_office_top`) |
| **2. Komputer Grafik** | 25% | Translasi, skalasi, `Camera2D` | Rotasi di gameplay aktif, Particle (`CPUParticles2D`), Lighting 2D (`PointLight2D` + `CanvasModulate`), Shader (`.gdshader`) |
| **3. Teknik Animasi** | 20% | `idle_*`, `walk_*` 4-arah, Tween UI (*Timing*, *Ease In/Out*) | Action animation (`scan`) dipicu saat `[E]`, penerapan eksplisit *Squash & Stretch*, *Anticipation*, *Follow Through* |
| **4. Pengolahan Multimedia** | 15% | 25 slide cutscene (53 MB), **28/28 ikon item bukti (`48x48`)** | Semua file audio BGM & SFX, kompresi cutscene (53 MB → < 5 MB), tabel laporan efisiensi (%) |
| **5. Dokumen & Publikasi** | 15% | Proposal, GDD (perlu sync), Slide Progress | Storyboard, UML, Laporan Teknis, Publikasi, Video Demo (5–10 mnt), Poster Proyek, Pitch Deck Final |

---

## BAGIAN A — ASET GAMBAR ITEM & BUKTI (`godot/assets/items/`)

**Status saat ini:**  
**28/28 item** (`2` kaset lama di `wallpaper/` + `26` item baru di `godot/assets/items/`, semua `48x48 px` RGBA PNG) **sudah lengkap** dan terhubung otomatis di [GameManager.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/autoload/GameManager.gd#L307-L315) serta [item_combiner.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/item_combiner.gd#L98-L107).

**Standar Teknis Pembuatan Ikon Item (Konsisten dengan `Kaset.png` & `Kaset2.png`):**
- **Format:** `.png` (8-bit RGBA, latar belakang transparan)
- **Resolusi:** **`48x48 px`** (pixel-art crisp, outline hitam `1px`, nearest filter)
- **Lokasi simpan:** `godot/assets/items/<id_item>.png` (contoh: `godot/assets/items/lencana.png`, `godot/assets/items/EVID-103.png`)
- **Palet Warna:** Latar/bodi gelap (`#1a212c` / `#303a48`) dengan highlight baja (`#9caac2`) dan aksen neon cyan (`#00f0ff`), hijau fosfor (`#39ff6e`), emas (`#ffd500`), atau merah bara (`#ff4422`) agar kontras di UI Notebook & Combiner yang berwarna biru gelap.

### A.1 Item yang Sudah Ada (Lengkap 28/28)
- [x] `EVID-101` — **Kaset Analog Miller** (`godot/assets/wallpaper/Kaset2.png`, `48x48 px`)
- [x] `EVID-302` — **Kaset Mikro Rekaman Arthur** (`godot/assets/wallpaper/Kaset.png`, `48x48 px`)
- [x] `lencana` — **Lencana Unit V-09** (`godot/assets/items/lencana.png`, `48x48 px`)
- [x] `EVID-103` — **Puntung Kretek Black Clove** (`godot/assets/items/EVID-103.png`, `48x48 px`)
- [x] `EVID-104` — **Coretan Hex Ventilasi** (`godot/assets/items/EVID-104.png`, `48x48 px`)

### A.2 Item Prolog & Identitas (2 Item — Selesai)
- [x] `EVID-001` — **Lempengan Ukiran Kayu Ayah** (`godot/assets/items/EVID-001.png`, `48x48 px`)
- [x] `EVID-002` — **Tembang Leluhur (Kidung)** (`godot/assets/items/EVID-002.png`, `48x48 px`)

### A.3 Bukti Chapter 1 — Apartemen & Sub-Sektor 4 (2 Item — Selesai)
- [x] `EVID-102` — **Testimoni Miller** (`godot/assets/items/EVID-102.png`, `48x48 px`)
- [x] `EVID-105` — **Peta Rute Dok & Catatan Thur** (`godot/assets/items/EVID-105.png`, `48x48 px`)

### A.4 Bukti Chapter 2 — Menara Lt. 80 & Van Taktis Dok Whitehall (5 Item — Selesai)
- [x] `EVID-201` — **Log Vance-Cipher Rev3** (`godot/assets/items/EVID-201.png`, `48x48 px`)
- [x] `EVID-202` — **Token Otoritas Penyerbuan** (`godot/assets/items/EVID-202.png`, `48x48 px`)
- [x] `EVID-203` — **Testimoni Colin Ward** (`godot/assets/items/EVID-203.png`, `48x48 px`)
- [x] `EVID-204` — **Goresan Darah Laci 884-B** (`godot/assets/items/EVID-204.png`, `48x48 px`)
- [x] `EVID-205` — **Residu Neurotoksin Hidrolik** (`godot/assets/items/EVID-205.png`, `48x48 px`)

### A.5 Bukti Chapter 3 — Arsip Sektor 0 & Undercity (3 Item — Selesai)
- [x] `EVID-301` — **Ukiran Kayu Edward Vance (Dead Drop #1)** (`godot/assets/items/EVID-301.png`, `48x48 px`)
- [x] `EVID-303` — **Tabung Titanium (Dead Drop #2)** (`godot/assets/items/EVID-303.png`, `48x48 px`)
- [x] `EVID-304` — **Rokok Kretek Garrick Shaw** (`godot/assets/items/EVID-304.png`, `48x48 px`)

### A.6 Bukti Chapter 4 — Infiltrasi Kantor Graves Lt. 80 (4 Item — Selesai)
- [x] `EVID-401` — **Berkas Project Tabula Rasa** (`godot/assets/items/EVID-401.png`, `48x48 px`)
- [x] `EVID-402` — **Buku Besar Rekening Graves** (`godot/assets/items/EVID-402.png`, `48x48 px`)
- [x] `EVID-403` — **Rekaman Satelit Eksekusi Edward** (`godot/assets/items/EVID-403.png`, `48x48 px`)
- [x] `EVID-404` — **The Master Override Key** (`godot/assets/items/EVID-404.png`, `48x48 px`)

### A.7 Item Hasil Sintesis `ItemCombiner` (7 Item — Selesai)
- [x] `EVID-COMB-101` — **Rute Selundupan Colin** (`godot/assets/items/EVID-COMB-101.png`, `48x48 px`)
- [x] `EVID-COMB-102` — **Dekripsi Identitas Sparrow** (`godot/assets/items/EVID-COMB-102.png`, `48x48 px`)
- [x] `EVID-COMB-201` — **Protokol Jayabaya Rancangan Arthur** (`godot/assets/items/EVID-COMB-201.png`, `48x48 px`)
- [x] `EVID-COMB-202` — **Brankas Rahasia Sektor 0** (`godot/assets/items/EVID-COMB-202.png`, `48x48 px`)
- [x] `EVID-COMB-301` — **Kunci Enkripsi Ukiran Edward** (`godot/assets/items/EVID-COMB-301.png`, `48x48 px`)
- [x] `EVID-COMB-302` — **Blueprint Master Override Key** (`godot/assets/items/EVID-COMB-302.png`, `48x48 px`)
- [x] `EVID-COMB-401` — **Motif Tirani The Registry** (`godot/assets/items/EVID-COMB-401.png`, `48x48 px`)

### A.8 Integrasi Kode Ikon Item (Selesai)
- [x] Update [GameManager.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/autoload/GameManager.gd#L307-L315) agar memuat `res://assets/items/<ev_id>.png` secara otomatis jika file ada (`ResourceLoader.exists(...)`).
- [x] Update [item_combiner.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/item_combiner.gd#L98-L107) agar `_resolve_item_icons()` otomatis memuat ikon `res://assets/items/<id>.png` untuk `inventory` dan `recipes`.

---

## BAGIAN B — ASET AUDIO & INTEGRASI (`godot/assets/audio/`)

**Status saat ini:**  
Folder `godot/assets/audio/` **belum ada**, dan `AudioManager.play_bgm()` / `AudioManager.play_sfx()` belum dipanggil di mana pun.

**Standar Teknis:**
- **BGM:** Format `.ogg` (Ogg Vorbis, 96–128 kbps, stereo, loop aktif) agar ukuran file kecil namun jernih.
- **SFX:** Format `.ogg` atau `.wav` pendek (< 1–2 detik, mono untuk SFX UI agar hemat ukuran).

### B.1 Daftar File Audio yang Harus Dibuat
- [ ] `godot/assets/audio/bgm/bgm_main_menu.ogg` — *Karakter:* Synthpad gelap, ambient hujan/kota cyberpunk noir yang tenang dan misterius (durasi loop 60–90 detik).
- [ ] `godot/assets/audio/bgm/bgm_investigation.ogg` — *Karakter:* Bassline pelan, piano/rhodes noir bernuansa investigasi melankolis untuk Chapter 1–3.
- [ ] `godot/assets/audio/bgm/bgm_tension.ogg` — *Karakter:* Pulse synth cepat, nada tegang & mencekam untuk infiltrasi Chapter 4–5 dan konfrontasi Lucian Graves.
- [ ] `godot/assets/audio/bgm/bgm_ending.ogg` — *Karakter:* Ambient emosional / reflektif untuk layar Ending 1–5.
- [ ] `godot/assets/audio/sfx/sfx_ui_click.ogg` — Bunyi klik tombol cyberpunk singkat & tajam (untuk menu, tab notebook, tombol combiner).
- [ ] `godot/assets/audio/sfx/sfx_text_blip.ogg` — Bunyi ketikan digital halus berdurasi sangat pendek (~30–50ms) untuk efek typewriter di `dialogue_box.gd`.
- [ ] `godot/assets/audio/sfx/sfx_evidence_get.ogg` — Bunyi chime/notifikasi futuristik positif saat mendapat bukti baru.
- [ ] `godot/assets/audio/sfx/sfx_combine_success.ogg` — Bunyi konfirmasi sintesis berhasil (nada naik harmonis).
- [ ] `godot/assets/audio/sfx/sfx_combine_fail.ogg` — Bunyi error buzzer lembut + efek penurunan HP saat salah menggabungkan bukti.
- [ ] `godot/assets/audio/sfx/sfx_notebook_open.ogg` — Bunyi kertas/hologram terbuka cepat saat menekan `[Tab]`.
- [ ] `godot/assets/audio/sfx/sfx_door.ogg` — Bunyi pintu geser hidrolik / pintu besi saat pindah map.

### B.2 Pemasangan Audio di Script
- [ ] [main_menu.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/menu/main_menu.gd) — panggil `AudioManager.play_bgm("res://assets/audio/bgm/bgm_main_menu.ogg")` di `_ready()`.
- [ ] [chapter_1.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/chapters/chapter_1/chapter_1.gd), [chapter_2.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/chapters/chapter_2/chapter_2.gd), [chapter_3.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/chapters/chapter_3/chapter_3.gd) — panggil `AudioManager.play_bgm("...bgm_investigation.ogg")`.
- [ ] [chapter_4.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/chapters/chapter_4/chapter_4.gd), [chapter_5.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/chapters/chapter_5/chapter_5.gd) — panggil `AudioManager.play_bgm("...bgm_tension.ogg")`.
- [ ] [ending_screen.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/endings/ending_screen.gd) — panggil `AudioManager.play_bgm("...bgm_ending.ogg")`.
- [ ] [dialogue_box.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/dialogue_box.gd) — panggil `sfx_text_blip` tiap beberapa karakter ketik dan `sfx_ui_click` saat memilih opsi.
- [ ] [item_combiner.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/item_combiner.gd) — panggil `sfx_combine_success` dan `sfx_combine_fail`.
- [ ] [detective_notebook.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/detective_notebook.gd) — panggil `sfx_notebook_open` saat buka/tutup.
- [ ] [world.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/world.gd) — panggil `sfx_door` saat transisi pintu antar map.

---

## BAGIAN C — OPTIMASI GAMBAR CUTSCENE (`godot/assets/cutscenes/`)

**Status saat ini:**  
Ada **25 file** di `godot/assets/cutscenes/` dengan total ukuran **53 MB** (~1.7–3.2 MB per file).

- [ ] **Catat Ukuran Awal (Before):** Rekam ukuran tiap file & total `53 MB` sebelum dikompres.
- [ ] **Resize & Kompresi:**
  - Resize seluruh 25 gambar dari resolusi raksasa menjadi **`1280x720 px`** (rasio 16:9 sesuai window override).
  - Kompres ke format `.webp` (quality `82%`) atau `.jpg` terkompresi (target **80–150 KB per file**, total seluruh folder **< 4 MB**).
- [ ] **Update Referensi Path (jika ekstensi berubah ke `.webp`):**
  - [cutscene_player.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/cutscenes/cutscene_player.gd#L17-L215)
  - [ending_screen.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/endings/ending_screen.gd#L17-L21)
  - [dial_lock_ui.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/puzzle/dial_lock_ui.gd#L8)
  - [chapter_3_dialogue.json](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/data/dialogues/chapter_3_dialogue.json#L116)
- [ ] **Catat Ukuran Akhir (After) & Efisiensi (%):** Hitung selisih ukuran untuk tabel di Laporan Teknis.

---

## BAGIAN D — KOMPUTER GRAFIK (Rotasi, Particle, Lighting, Shader)

**Status saat ini:** Translasi, skalasi, `Camera2D`, **Rotasi aktif**, **Particle (`CPUParticles2D`)**, **Lighting 2D (`CanvasModulate` + `PointLight2D`)**, dan **Shader (`crt_scanline.gdshader`)** sudah diimplementasikan.

- [x] **D.1 Transformasi Rotasi di Gameplay Aktif:**
  - Diimplementasikan melalui [rotating_prop.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/common/rotating_prop.gd) (`RotatingProp`):
    - 2 kipas ventilasi berputar (`ExhaustFanWest`, `ExhaustFanEast`) di [sub_sector_4.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/sub_sector_4.tscn).
    - 1 hub radar keamanan berputar (`SecurityRadarHub`) di [ch3_sector0.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/ch3_sector0.tscn).
- [x] **D.2 Particle System (`CPUParticles2D`):**
  - `AcidRainParticles` (hujan asam) di [sub_sector_4.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/sub_sector_4.tscn).
  - `DockRainParticles` (hujan dermaga) di [ch2_tactical_van.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/ch2_tactical_van.tscn).
  - `UndercitySparks` (percikan/partikel neon melayang) di [ch3_undercity.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/ch3_undercity.tscn).
- [x] **D.3 Lighting 2D (`CanvasModulate` + `PointLight2D`):**
  - [apartment_vance.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/apartment_vance.tscn): `NoirModulate` + `MirrorNeonLight` & `DeskLampLight`.
  - [sub_sector_4.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/sub_sector_4.tscn): `SubSectorModulate` + `InterrogationLight`, `VanBeaconLight`, & `WarehouseNeonLight`.
  - [indoor_office.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/maps/indoor_office.tscn): `OfficeNoirModulate` + `ExecutiveDeskLight` & `ArchiveTerminalLight`.
- [x] **D.4 Shader Sederhana (`.gdshader`):**
  - Dibuat [crt_scanline.gdshader](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/assets/shaders/crt_scanline.gdshader) (efek CRT scanline + vignette halus) dan dipasang pada `ShaderLayer/CRTScanlineOverlay` di [cutscene_player.tscn](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/cutscenes/cutscene_player.tscn).

---

## BAGIAN E — TEKNIK ANIMASI (Action Animation & 5 Prinsip)

**Status saat ini:** `idle_*`, `walk_*`, `scan` (action), dan **5 prinsip animasi** sudah diimplementasikan dan diverifikasi.

- [x] **E.1 Aktifkan Action Animation (`scan`):**
  - Diimplementasikan `play_action_scan()` di [player.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/player.gd) dan dipanggil otomatis dari [interactable.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/common/interactable.gd) saat pemain menekan `[E]`.
- [x] **E.2 Terapkan & Catat 5 Prinsip Animasi:**
  - [x] **Timing:** Durasi transisi UI (`0.2s–0.32s`) dan FPS animasi jalan karakter.
  - [x] **Ease In Ease Out:** `Tween.TRANS_CUBIC` / `Tween.EASE_OUT` / `EASE_IN` di `detective_notebook.gd`, `item_combiner.gd`, dan `player.gd`.
  - [x] **Squash and Stretch:** Tween skala elastis pada keycap `[E]` ([interactable.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scenes/common/interactable.gd)), karakter saat mulai/berhenti bergerak ([player.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/player.gd)), dan slot item ([item_combiner.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/item_combiner.gd)).
  - [x] **Anticipation:** Gerak *squash* singkat sebelum animasi `scan` di [player.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/player.gd) dan animasi persiapan ikon hasil di [item_combiner.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/item_combiner.gd).
  - [x] **Follow Through:** Overshoot `Tween.TRANS_BACK` pada ikon hasil sintesis ([item_combiner.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/item_combiner.gd)), prompt `[E]`, dan animasi panah dialog.

---

## BAGIAN F — GAMEPLAY & BUILD FINAL

- [ ] **F.1 Verifikasi Map Chapter 4 (`ch4_office_top`):**
  - Pastikan apakah `ch4_office_top` di [world.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/world.gd#L49) perlu scene map khusus atau cukup memakai `indoor_office.tscn` dengan seluruh interactable `EVID-401..404` & konfrontasi Graves berjalan tanpa error.
- [ ] **F.2 Playtest End-to-End (≥ 10 Menit):**
  - Uji alur lengkap: `Main Menu` → `Save Slot` → `Prolog` → `Chapter 1` → `Chapter 2` → `Chapter 3` → `Chapter 4` → `Chapter 5` → minimal 3 rute **Ending** berbeda.
  - Pastikan semua fitur jalan: dialog bercabang, `DetectiveNotebook`, `ItemCombiner`, `PauseMenu`, `Save/Load`.
- [ ] **F.3 Export Build Final (Release Candidate):**
  - Export game melalui Godot (`Project -> Export`) ke format `.x86_64` (Linux) dan/atau `.exe` (Windows) dan uji jalankan langsung file build tersebut.

---

## BAGIAN G — DOKUMEN & MEDIA PENDUKUNG (`docs/`)

- [ ] **G.1 Storyboard** (`docs/STORYBOARD.pdf` atau `.md`) — Panel visual alur cerita dari Prolog, Chapter 1–5, hingga Ending.
- [ ] **G.2 UML Sederhana** (`docs/UML_DIAGRAMS.md` / `.png`) — **Use Case Diagram** (Pemain ↔ Sistem Dialog, Investigasi, Kombinasi Bukti, Save/Load) & **Activity Diagram** (siklus investigasi & percabangan ending).
- [ ] **G.3 Laporan Teknis** (`docs/LAPORAN_TEKNIS.md` / `.pdf`) — Penjelasan implementasi 4 mata kuliah + **Tabel Optimasi Aset Multimedia** (ukuran sebelum, sesudah, efisiensi `%`).
- [ ] **G.4 Update GDD** ([GDD.pdf](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/GDD.pdf)) — Sinkronkan dengan fitur final (`ItemCombiner`, tanpa `AffinePuzzle`, 5 chapter & 5 ending).
- [ ] **G.5 Video Demo (5–10 Menit)** — Format `.mp4` (H.264, 720p/1080p) menampilkan gameplay lengkap, audio, efek grafik/animasi, kombinasi bukti, dan cabang ending.
- [ ] **G.6 Poster Proyek** — Desain poster pameran (PNG/PDF) berisi judul, premis, screenshot, highlight 4 mata kuliah, dan daftar anggota kelompok.
- [ ] **G.7 Pitch Deck Final** — Finalisasi dari [PRESENTASI_PROGRESS.html](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/PRESENTASI_PROGRESS.html) dengan hasil akhir, demo, dan data efisiensi aset.
- [ ] **G.8 Publikasi** — Draft artikel/publikasi sesuai format yang diminta mata kuliah.
