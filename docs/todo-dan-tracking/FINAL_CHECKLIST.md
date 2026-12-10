# Checklist & Spesifikasi Detail Finalisasi — The Lethe Protocol: Concord 2084

Dokumen ini adalah panduan kerja **satu-per-satu** untuk tim hingga build final minggu depan.  
Gunakan checkbox `[ ]` / `[x]` untuk melacak progres. Semua path file, ID item, dan nama script mengacu langsung pada kondisi codebase saat ini.

---

## Ringkasan Progres per Aspek TOR

| Aspek TOR | Bobot | Sudah Ada (`[x]`) | Belum Ada (`[ ]`) |
| :--- | :---: | :--- | :--- |
| **1. Narrative Game** | 25% | Premis, tokoh, 5 chapter, 23 pilihan dialog, Core Gate 6 HP, 5 ending terverifikasi | Playtest manual final oleh pengguna |
| **2. Komputer Grafik** | 25% | Translasi, skalasi, `Camera2D`, Rotasi aktif (`RotatingProp`), `CPUParticles2D`, `CanvasModulate`+`PointLight2D`, Shader (`crt_scanline` + `memory_glitch`), Pratinjau Peta per-map | — |
| **3. Teknik Animasi** | 20% | `idle_*`, `walk_*` 4-arah, `play_action_scan()`, patroli NPC, 5 prinsip animasi (*Timing*, *Ease In/Out*, *Squash & Stretch*, *Anticipation*, *Follow Through* + *Staging*) | — |
| **4. Pengolahan Multimedia** | 15% | **28/28 ikon bukti**, **4 BGM + 11 SFX `.ogg` (`-66,0%`)**, **25 slide cutscene (`52,01 MiB → 3,37 MiB`, `-93,5%`)**, tabel efisiensi lengkap | — |
| **5. Dokumen & Publikasi** | 15% | Proposal (+ Storyboard), [GDD.pdf](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/GDD.pdf) (synced), [UML_DIAGRAMS.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/UML_DIAGRAMS.md), [LAPORAN_TEKNIS.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/LAPORAN_TEKNIS.md), [PUBLIKASI.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/PUBLIKASI.md) | Video Demo (5–10 mnt), Poster Proyek, Pitch Deck Final |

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
Seluruh **4 BGM + 11 SFX** (`15` file `.ogg` terkompresi, reduksi total **66,0%**: `30.333,0 KB → 10.314,4 KB`) **sudah terpasang** di [AudioManager.gd](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/godot/scripts/autoload/AudioManager.gd) dan terhubung ke menu, cutscene, chapter, notebook, combiner, dialog typewriter, pintu, dan scan.

### B.1 Daftar File Audio
- [x] `godot/assets/audio/bgm/bgm_main_menu.ogg` (`4.195,2 KB`)
- [x] `godot/assets/audio/bgm/bgm_investigation.ogg` (`2.287,4 KB`)
- [x] `godot/assets/audio/bgm/bgm_tension.ogg` (`2.426,5 KB`)
- [x] `godot/assets/audio/bgm/bgm_ending.ogg` (`1.272,6 KB`)
- [x] `godot/assets/audio/sfx/sfx_ui_click.ogg` (`5,5 KB`)
- [x] `godot/assets/audio/sfx/sfx_text_blip.ogg` (`3,8 KB`) — diputar saat animasi ketik `dialogue_box.gd`.
- [x] `godot/assets/audio/sfx/sfx_evidence_get.ogg` (`15,5 KB`)
- [x] `godot/assets/audio/sfx/sfx_combine_success.ogg` (`15,9 KB`)
- [x] `godot/assets/audio/sfx/sfx_combine_fail.ogg` (`17,5 KB`)
- [x] `godot/assets/audio/sfx/sfx_notebook_open.ogg` & `sfx_notebook_close.ogg` (`17,0 KB` & `19,3 KB`)
- [x] `godot/assets/audio/sfx/sfx_combiner_open.ogg` & `sfx_combiner_close.ogg` (`10,3 KB` & `8,9 KB`)
- [x] `godot/assets/audio/sfx/sfx_door.ogg` (`11,5 KB`)
- [x] `godot/assets/audio/sfx/sfx_scan.ogg` (`7,3 KB`)

### B.2 Pemasangan Audio di Script
- [x] `main_menu.gd` & `save_select.gd` (`BGM_MAIN_MENU`, `SFX_UI_CLICK`)
- [x] `chapter_base.gd` & `cutscene_player.gd` (`BGM_INVESTIGATION` / `BGM_TENSION` / `BGM_ENDING`)
- [x] `ending_screen.gd` (`BGM_ENDING`)
- [x] `GameManager.gd`, `item_combiner.gd`, `detective_notebook.gd`, `dialogue_box.gd`, `interactable.gd`, `exit_trigger.gd`, `map_door.gd` (`SFX_*`)

---

## BAGIAN C — OPTIMASI GAMBAR CUTSCENE (`godot/assets/cutscenes/`)

**Status saat ini:**  
Seluruh **25 file** (`24` `.jpg` + `1` `.png`, total awal `53.253,9 KB` / `52,01 MiB`) **sudah dikompresi** menjadi resolusi **`1280x720`** dengan total akhir **`3.452,4 KB` (`3,37 MiB`)** atau efisiensi **93,5%**. Path tetap memakai nama berkas asli sehingga zero broken reference.

- [x] **Catat Ukuran Awal (Before):** Tercatat per berkas di [LAPORAN_TEKNIS.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/LAPORAN_TEKNIS.md).
- [x] **Resize & Kompresi:** Seluruh 24 `.jpg` ke `1280x720` Progressive JPEG Q=85 (`-93,8%`) + `chapter3-slide1.png` ke `1280x720` 256-color optimize (`-87,4%`).
- [x] **Verifikasi Referensi Path:** Nama & ekstensi berkas dipertahankan dan sudah di-reimport di Godot.
- [x] **Catat Ukuran Akhir (After) & Efisiensi (%):** Tercantum lengkap di [LAPORAN_TEKNIS.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/LAPORAN_TEKNIS.md) dan [PUBLIKASI.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/PUBLIKASI.md).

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

- [x] **F.1 Verifikasi Map Chapter 4 (`ch4_office_top`):** Sudah terverifikasi berjalan mulus di `indoor_office.tscn` dengan prop `EVID-401..404`, overlay petir `CanvasLayer`, pengecekan ambush Ending 4, dan uji headless `test_ch4_ch5.gd`.
- [x] **F.2 Uji Alur Terintegrasi Otomatis (7 Test Headless):** `smoke_test`, `test_interaction`, `test_chapter1_extended`, `test_ch1_to_ch2`, `test_ch2_colin_cutscene`, `test_ch2_to_ch3`, dan `test_ch4_ch5` lulus penuh. *(Playtest manual end-to-end ≥ 10 menit telah dikonfirmasi oleh pengguna.)*
- [ ] **F.3 Export Build Final (Release Candidate):** Export game melalui Godot (`Project -> Export`) ke format `.x86_64` (Linux) dan/atau `.exe` (Windows) dan uji jalankan langsung file build tersebut.

---

## BAGIAN G — DOKUMEN & MEDIA PENDUKUNG (`docs/`)

- [x] **G.1 Storyboard** — Sudah tersedia di [Proposal Capstone Project Kelompok 5.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/Proposal%20Capstone%20Project%20Kelompok%205.md) *(storyboard terpisah tidak diperlukan sesuai konfirmasi pengguna)*.
- [x] **G.2 UML Sederhana** ([UML_DIAGRAMS.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/UML_DIAGRAMS.md)) — Use Case Diagram, 2 Activity Diagram, & Sequence Diagram.
- [x] **G.3 Laporan Teknis** ([LAPORAN_TEKNIS.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/LAPORAN_TEKNIS.md)) — Penjelasan implementasi 4 mata kuliah + Tabel Efisiensi Kompresi Aset (cutscene `-93,5%` & audio `-65,4%`).
- [x] **G.4 Update GDD** ([GDD.pdf](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/GDD.pdf) & [GDD.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/GDD.md)) — Tersinkronisasi dengan tab `Penemuan`, `ItemCombiner` 6 HP, Core Gate, Peta per-lokasi, tanpa `AffinePuzzle`, audio 4 BGM + 11 SFX, dan 5 ending.
- [ ] **G.5 Video Demo (5–10 Menit)** — Format `.mp4` (H.264, 720p/1080p) menampilkan gameplay lengkap, audio, efek grafik/animasi, kombinasi bukti, dan cabang ending.
- [ ] **G.6 Poster Proyek** — Desain poster pameran (PNG/PDF) berisi judul, premis, screenshot, highlight 4 mata kuliah, dan daftar anggota kelompok.
- [ ] **G.7 Pitch Deck Final** — Finalisasi dari [PRESENTASI_PROGRESS.html](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/PRESENTASI_PROGRESS.html) dengan hasil akhir, demo, dan data efisiensi aset.
- [x] **G.8 Publikasi** ([PUBLIKASI.md](file:///home/zharfanfw/documents/kuliah/semester5/capstone-project/docs/PUBLIKASI.md)) — Draft artikel ilmiah lengkap format IMRaD siap disesuaikan ke template jurnal/prosiding.
