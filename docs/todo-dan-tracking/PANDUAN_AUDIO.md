# Panduan Kebutuhan Audio (BGM & SFX) — The Lethe Protocol: Concord 2084

Dokumen ini berisi daftar lengkap **BGM** dan **SFX** yang dibutuhkan untuk game *The Lethe Protocol: Concord 2084* (tema *Pixel Art Cyberpunk Noir Nusantara*).

---

## 1. Struktur Folder & Standar Teknis

Simpan seluruh file audio final di dalam folder berikut:
- `godot/assets/audio/bgm/` → untuk musik latar (*Background Music*)
- `godot/assets/audio/sfx/` → untuk efek suara (*Sound Effects*)

### Spesifikasi Format Target (untuk Godot 4)
| Kategori | Format | Channel | Sample Rate | Bitrate Target | Loop |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **BGM** | `.ogg` (Ogg Vorbis) | Stereo | `44.1 kHz` | `96–128 kbps` | **Aktif (Loop)** |
| **SFX** | `.ogg` (Ogg Vorbis) | Mono | `44.1 kHz` | `64–96 kbps` | Tidak Loop |

> **Tips Export & Kompresi:**
> - Simpan file mentah (`.wav` / `.mp3`) sebelum dikonversi ke `.ogg`, lalu catat ukuran sebelum & sesudah konversi untuk laporan efisiensi multimedia.
> - Di Godot, untuk file BGM `.ogg`, pastikan opsi **Loop** dicentang pada tab *Import* lalu klik *Reimport*.

---

## 2. Daftar BGM (`godot/assets/audio/bgm/`)

- [x] **`bgm_main_menu.ogg`** — *Main Menu & Layar Pilih Save*
  - **Durasi:** `60–90 detik` (seamless loop)
  - **Nuansa & Instrumen:** Synthpad gelap cyberpunk noir, rintik hujan samar, nada tenang, dingin, dan misterius.
  - **Diputar di:** `main_menu.gd`, `save_select.gd`.

- [x] **`bgm_investigation.ogg`** — *Eksplorasi & Investigasi (Chapter 1–3)*
  - **Durasi:** `60–90 detik` (seamless loop)
  - **Nuansa & Instrumen:** Bassline pelan, piano/Rhodes elektrik bergaya detektif noir melankolis, tempo lambat–sedang (`~75–90 BPM`).
  - **Diputar di:** `chapter_base.gd` (`chapter_1`, `chapter_2`, `chapter_3`), `cutscene_player.gd`.

- [x] **`bgm_tension.ogg`** — *Infiltrasi & Konfrontasi (Chapter 4–5)*
  - **Durasi:** `60–90 detik` (seamless loop)
  - **Nuansa & Instrumen:** Pulse synth berdetak cepat, sub-bass menekan, suasana penyusupan berisiko tinggi (`~110–125 BPM`).
  - **Diputar di:** `chapter_base.gd` (`chapter_4`, `chapter_5`), `cutscene_player.gd`.

- [x] **`bgm_ending.ogg`** — *Layar Penutup / Ending 1–5*
  - **Durasi:** `45–75 detik` (seamless loop)
  - **Nuansa & Instrumen:** Ambient emosional, lembut, dan reflektif (pad hangat + piano/string tipis) sebagai penutup cerita.
  - **Diputar di:** `ending_screen.gd`, `cutscene_player.gd`.

---

## 3. Daftar SFX (`godot/assets/audio/sfx/`)

- [x] **`sfx_ui_click.ogg`** (`~0.08 detik`)
  - **Kegunaan:** Klik tombol menu, memilih opsi cabang dialog, pindah tab di *Detective Notebook*, pilih slot di *Item Combiner*.
  - **Karakter Suara:** Klik digital/mekanis pendek, bersih, dan tidak terlalu keras.

- [x] **`sfx_text_blip.ogg`** (`~0.04 detik`, 44.1 kHz mono 80k)
  - **Kegunaan:** Efek suara ketikan (*typewriter*) tiap 2 karakter di `dialogue_box.gd`.
  - **Karakter Suara:** Blip/tick digital sangat pendek dan halus (frekuensi sedang agar tidak membuat telinga lelah saat dialog panjang).

- [x] **`sfx_evidence_get.ogg`** (`~0.40 detik`)
  - **Kegunaan:** Saat pemain mengambil penemuan/barang bukti baru (`GameManager.add_evidence`).
  - **Karakter Suara:** Chime futuristik bernada positif/misterius (2–3 nada naik singkat).

- [x] **`sfx_notebook_open.ogg` & `sfx_notebook_close.ogg`** (`~0.25 detik`)
  - **Kegunaan:** Saat membuka atau menutup *Detective Notebook* (`[Tab]`).
  - **Karakter Suara:** Perpaduan desiran halaman kertas cepat dengan suara aktivasi hologram tipis.

- [x] **`sfx_combiner_open.ogg` & `sfx_combiner_close.ogg`** (`~0.25 detik`)
  - **Kegunaan:** Saat membuka atau menutup *Item Combiner* (`[C]`).
  - **Karakter Suara:** Bunyi boot/aktivasi modul forensik elektronik.

- [x] **`sfx_combine_success.ogg`** (`~0.60 detik`)
  - **Kegunaan:** Saat 2 penemuan berhasil digabungkan di *Item Combiner* menjadi deduksi baru.
  - **Karakter Suara:** Suara konfirmasi digital harmonis dengan nada naik.

- [x] **`sfx_combine_fail.ogg`** (`~0.35 detik`)
  - **Kegunaan:** Saat gagal menggabungkan 2 penemuan (kombinasi salah dan HP berkurang).
  - **Karakter Suara:** Buzzer error bernada rendah dan pendek.

- [x] **`sfx_door.ogg`** (`~0.50 detik`)
  - **Kegunaan:** Saat berpindah ruangan/map lewat pintu (`MapDoor` / `ExitTrigger`).
  - **Karakter Suara:** Bunyi pintu besi/hidrolik bergeser dan menutup.

- [x] **`sfx_scan.ogg`** (`~0.40 detik`)
  - **Kegunaan:** Saat Arthur menekan `[E]` untuk memeriksa penemuan atau terminal.
  - **Karakter Suara:** Bunyi *sweep* pemindai biometrik/scanner elektronik pendek.
