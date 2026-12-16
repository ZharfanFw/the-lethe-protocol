# Panduan Lengkap Game, Arsitektur Kode, dan Implementasi 4 Mata Kuliah

**Judul Game:** *The Lethe Protocol: Concord 2084*  
**Engine:** Godot Engine 4.7.2 (Forward+ / 2D Pixel Art)  
**Tujuan Dokumen:** Pegangan lengkap untuk memahami cara kerja seluruh kode game, alasan teknis di balik setiap keputusan, serta kelebihan dan kekurangannya di keempat mata kuliah Capstone Project.

---

## 1. Gambaran Besar Game & Cara Kerja Alur Utama

*The Lethe Protocol: Concord 2084* adalah game detektif 2D *top-down* berbasis cerita bercabang. Pemain mengendalikan **Arthur Vance** yang menyelidiki kasus dari satu lokasi ke lokasi lain, berdialog, mengumpulkan bukti, menggabungkan bukti di **ItemCombiner (`[C]`)**, dan membuka pintu ke babak berikutnya hingga mencapai salah satu dari **5 Ending**.

### Alur Eksekusi dari Awal Sampai Tamat
1. **Menu Utama (`main_menu.tscn`)** → pemain memilih *Mulai Investigasi* (slot baru) atau *Muat Simpanan* (`save_select.tscn`).
2. **Cutscene Prolog (`cutscene_player.tscn`)** → memutar slide gambar + teks dialog dengan efek CRT scanline.
3. **Chapter 1 (`chapter_1.tscn`)**: Apartemen Arthur (pilih minum/abaikan *The Tonic*) → Kantor Sub-Sektor 4 (interogasi Miller) → Gudang Sub-Sektor 4 (patroli Prescott). Wajib menggabungkan `EVID-102 + EVID-104` sebelum keluar.
4. **Chapter 2 (`chapter_2.tscn`)**: Van Taktis. Interaksi dengan Colin Ward memicu kematian Colin, lalu muncul 2 bukti baru (`EVID-203`, `EVID-204`). Wajib digabung untuk mendapatkan sandi brankas `1-2-0-9-4`.
5. **Chapter 3 (`chapter_3.tscn`)**: Sektor 0 (menghindari `ScannerDrone` & membuka brankas `DialLockUI` `1-2-0-9-4`) → Undercity (bertemu Garrick Shaw, pilihan tembak fosfor vs selamatkan Shaw). Wajib membentuk *Master Override Key* (`EVID-COMB-302`).
6. **Chapter 4 (`chapter_4.tscn`)**: Jika `suspicion_meter >= 75`, langsung disergap (**Ending 4**). Jika aman, lanjut ke Arsip Terlarang dengan atmosfer gelap + petir untuk menggabungkan `EVID-402 + EVID-403`.
7. **Chapter 5 (`chapter_5.tscn`)**: Terminal Inti *The Registry*. Pilihan akhir (`CH5_BRIEFING`) lalu `GameManager.determine_automatic_ending()` menentukan **Ending 1, 2, 3, 4, atau 5**.

---

## 2. Penjelasan Detail Tiap File Kode (Fungsi, Alasan, Kelebihan & Kekurangan)

### A. 5 Autoload Singleton (`godot/scripts/autoload/`)
*Autoload* adalah skrip yang otomatis dibuat Godot saat game dibuka dan **tetap hidup** meskipun scene/babak berganti.

#### 1. `GameManager.gd`
- **Fungsi:** Pusat data game yang aktif sepanjang permainan: menyimpan `current_chapter`, `memory_meter`, `suspicion_meter`, `collected_evidence`, `unlocked_deductions`, `story_flags`, membaca file JSON (`evidence_database.json` & `chapter_*_dialogue.json`), memicu efek `memory_flashback`, serta menentukan ending (`determine_automatic_ending()`).
- **Kenapa memakai cara ini:** Karena pemain berpindah-pindah antar 5 scene chapter dan banyak sub-map; data tidak boleh hilang saat `change_scene_to_file()` dipanggil.
- **Kelebihan:** Semua bagian game cukup memanggil `GameManager` tanpa oper-operan data antar scene yang rumit; mudah diserialisasi ke JSON saat Save/Load.
- **Kekurangan:** Jika proyek tumbuh jauh lebih besar (misal RPG puluhan jam), satu file `GameManager.gd` (567 baris) bisa menjadi terlalu gemuk (*God Object*) dan perlu dipecah ke modul inventaris/quest terpisah.

#### 2. `SaveManager.gd`
- **Fungsi:** Menyimpan dan memuat progres pemain ke 3 slot file JSON (`user://saves/slot_1.json` s.d. `slot_3.json`), termasuk koordinat berdiri pemain (`saved_player_position`), peta aktif (`saved_map_id`), meter psikologis, dan flag cerita.
- **Kenapa memakai cara ini:** Format JSON mudah dibaca manusia saat debugging dan aman untuk migrasi data item lama (`LEGACY_ITEM_MIGRATION`).
- **Kelebihan:** Ringan, transparan (bisa dicek langsung isi JSON-nya), dan langsung mendukung 3 slot save independen.
- **Kekurangan:** File JSON bisa diedit manual oleh pemain (*cheat*), tidak cocok jika game membutuhkan sistem anti-tamper/enkripsi ketat.

#### 3. `UIManager.gd`
- **Fungsi:** Mengatur lapisan antarmuka global (`FadeRect` untuk transisi gelap, `PauseMenu`, overlay cutscene, dan `MemoryGlitchOverlay` berbasis `memory_glitch.gdshader`).
- **Kenapa memakai cara ini:** Efek transisi layar dan glitch memori harus tetap berjalan mulus meskipun scene di belakangnya sedang berganti.
- **Kelebihan:** Mengurangi duplikasi node UI transisi dan glitch di setiap scene chapter.
- **Kekurangan:** Karena berada di layer paling atas (`CanvasLayer`), pengaturannya harus hati-hati agar tidak memblokir klik/input UI lain saat sedang tidak aktif.

#### 4. `AudioManager.gd`
- **Fungsi:** Mengelola pemutaran 1 BGM *looping* (`AudioStreamPlayer` bus `"BGM"`) dan **4 kanal pool SFX** (`SFX_POOL_SIZE = 4`, bus `"SFX"`), serta menyimpan cache stream audio (`_stream_cache`).
- **Kenapa memakai cara ini:** Jika hanya memakai 1 pemutar SFX, suara langkah kaki (`sfx_walk.ogg`) akan memotong suara klik UI atau ketikan dialog (`sfx_text_blip.ogg`). Dengan *pool* 4 pemutar bergantian (`_sfx_cursor`), suara yang bersamaan tetap terdengar utuh.
- **Kelebihan:** Tidak ada suara terpotong, BGM tidak restart jika pindah ke scene yang memakai BGM sama, dan `AudioStreamOggVorbis` otomatis diset `loop = true`.
- **Kekurangan:** Jika lebih dari 4 SFX dipicu tepat dalam milidetik yang sama, kanal paling lama akan tertimpa.

#### 5. `SettingsManager.gd`
- **Fungsi:** Mengatur dan menyimpan pengaturan volume (`Master`, `BGM`, `SFX`) serta mode `Fullscreen` ke file konfigurasi lokal agar tetap tersimpan saat game dibuka ulang.
- **Kenapa memakai cara ini:** Memisahkan preferensi perangkat/pengguna dari progres cerita (`SaveManager`).
- **Kelebihan:** Mengubah volume di menu pengaturan langsung memengaruhi semua chapter dan menu tanpa perlu atur ulang.
- **Kekurangan:** Belum menyediakan pengaturan resolusi kustom atau remapping tombol keyboard.

---

### B. Sistem Dunia, Karakter, & Interaksi (`godot/scripts/` & `godot/scenes/common/`)

#### 1. `world.gd`
- **Fungsi:** Mengelola perpindahan antar sub-map dalam satu chapter lewat `_load_map(map_id, spawn_pos)` (misal di Chapter 1 antara `ch1_apartment`, `ch1_subsector4`, dan `ch1_warehouse`), memindahkan node `Player`, serta menyambungkan sinyal `DetectiveNotebook` (`[Tab]`) dan `ItemCombiner` (`[C]`).
- **Kenapa memakai cara ini:** Satu chapter punya beberapa ruangan tanpa harus menduplikasi HUD, Player, Notebook, dan Combiner di tiap scene ruangan.
- **Kelebihan:** State player, notebook, dan combiner di chapter tersebut tetap terjaga saat keluar-masuk ruangan.
- **Kekurangan:** Setiap ruangan baru harus didaftarkan di konstanta `MAPS` di `world.gd`.

#### 2. `player.gd`
- **Fungsi:** Mengatur gerak 4 arah **WASD**, animasi `idle_*` dan `walk_*`, suara langkah `sfx_walk.ogg` (interval `0.34s`), efek *Squash & Stretch* via `Tween`, fungsi `play_action_scan()` + `_spawn_holo_scan_effect()`, serta batas `Camera2D`.
- **Kenapa memakai cara ini:** Memakai `CharacterBody2D` + `move_and_slide()` agar tabrakan dengan tembok/meja terasa mulus; gerak dikunci hanya ke `WASD` supaya tidak bentrok dengan tombol panah menu/dialog; efek scan dibuat dengan `Line2D` + `Tween` sambil mempertahankan sprite `idle_*` aktif agar karakter tidak berkedip menghadap depan saat berinteraksi dari samping/belakang.
- **Kelebihan:** Responsif, bebas bug arah hadap saat scan, dan efek holografis bisa disesuaikan warna/durasinya langsung lewat kode.
- **Kekurangan:** Efek scan mengandalkan vektor `Line2D` sederhana, bukan animasi *frame-by-frame* tangan.

#### 3. `npc.gd`, `interactable.gd`, `exit_trigger.gd`
- **`npc.gd`:** Mengatur dialog NPC dan mode patroli (dipakai untuk `NPCPrescottWarehouse` di gudang Ch.1 dan Prescott Ch.5) lengkap dengan ayunan langkah (`sin(_walk_bob_t)`).
- **`interactable.gd`:** Node serbaguna untuk benda bukti/meja. Menampilkan keycap biru `[E]` dengan efek pop *Squash & Stretch* + `Tween.TRANS_BACK` saat pemain mendekat, dan memicu `player.play_action_scan()` saat ditekan.
- **`exit_trigger.gd`:** Gerbang pindah ruangan/chapter yang memeriksa syarat *Core Gate* (misalnya kombinasi bukti wajib sudah selesai) sebelum mengizinkan pemain lanjut.
- **Kelebihan:** Desain modular (*reusable component*)—cukup taruh `interactable.tscn` di scene mana pun dan isi properti di Inspector tanpa menulis skrip baru per barang bukti.
- **Kekurangan:** Ketergantungan pada nama ID dialog/bukti di Inspector menuntut ketelitian agar tidak salah ketik ID JSON.

---

### C. Sistem UI, Dialog, & Puzzle (`godot/scripts/`)

#### 1. `dialogue_box.gd`
- **Fungsi:** Menampilkan kotak dialog bertahap (*typewriter* `0.025s`/karakter), memutar `sfx_text_blip.ogg`, serta menampilkan tombol pilihan bercabang (`choice_container`).
- **Kenapa memakai cara ini:** Membaca langsung struktur JSON dari `chapter_*_dialogue.json` sehingga penulis cerita bisa mengubah naskah atau menambah pilihan tanpa menyentuh kode GDScript.
- **Kelebihan:** Pemisahan tegas antara konten cerita (JSON) dan logika tampilan (GDScript).
- **Kekurangan:** Pilihan bercabang dan dampaknya (`memory` / `suspicion`) harus tetap dijaga konsistensinya antara JSON dan flag cerita.

#### 2. `detective_notebook.gd`
- **Fungsi:** Buku catatan `[Tab]`/`[N]` dengan animasi buka-tutup dari tengah (`scale 0.12 -> 1.0`, `Tween.TRANS_BACK` `0.26s`) dan 4 tab: **Penemuan**, **Catatan**, **Profil**, dan **Peta** (menampilkan foto peta lokasi di panel kanan).
- **Kenapa memakai cara ini:** Mengumpulkan semua informasi investigasi di satu tempat agar pemain tidak lupa petunjuk antar babak.
- **Kelebihan:** Tampilan 2 halaman terasa seperti buku catatan detektif fisik dan langsung terhubung ke `GameManager`.
- **Kekurangan:** Tata letak manual berbasis `Control`/`NinePatchRect` membutuhkan penyesuaian skala (`book_base_scale`) untuk menjaga proporsi di berbagai ukuran jendela.

#### 3. `item_combiner.gd`
- **Fungsi:** Mesin *Analisis Sintesis* (`[C]`) tempat pemain menggabungkan 2 bukti dari daftar penemuan. Memiliki **6 HP** (`max_hp = 60`, `wrong_combine_penalty = 10`). Jika HP habis, memunculkan layar **Game Over** dengan tombol *Try Again* (mengulang awal chapter tanpa mengulang cutscene) dan *Main Menu*.
- **Kenapa memakai cara ini:** Mencegah pemain asal menebak semua pasangan item (*brute-force*) dan memberi ketegangan logika deduksi.
- **Kelebihan:** Animasi *Anticipation + Follow Through* pada ikon hasil sintesis membuat momen keberhasilan terasa memuaskan.
- **Kekurangan:** Daftar resep kombinasi masih terpusat di skrip sehingga penambahan resep baru butuh sinkronisasi dengan `evidence_database.json`.

#### 4. `dial_lock_ui.gd`, `scanner_drone.gd`, & `rotating_prop.gd`
- **`dial_lock_ui.gd`:** Puzzle brankas 5 digit (`TARGET_CODE = [1, 2, 0, 9, 4]`) di Chapter 3 Sektor 0 yang membuka akses ke artefak ayah Arthur dan kaset mikro.
- **`scanner_drone.gd`:** Musuh patroli di Sektor 0 yang bergerak dengan interpolasi linier `patrol_start.lerp(patrol_end, _progress)` beserta area deteksi `Area2D`.
- **`rotating_prop.gd`:** Menggambar bilah kipas dan radar secara prosedural di `_draw()` (`draw_circle`, `draw_line`, `draw_arc`) dan memutarnya setiap frame (`rotation_degrees`).
- **Kelebihan:** Ringan karena tidak perlu membuat file gambar sprite frame-by-frame untuk kipas, radar, atau drone.
- **Kekurangan:** Tampilan prosedural bersifat geometris sederhana, bukan pixel art detail buatan tangan.

---

### D. Pengontrol Babak (`godot/scenes/chapters/`)
- **`chapter_base.gd` (`ChapterController`):** Induk untuk `chapter_1.gd` sampai `chapter_5.gd`. Mengatur BGM otomatis sesuai chapter (`BGM_CHAPTER1_2` di Ch.1 apartemen, `BGM_INVESTIGATION` di kantor/Ch.2–3, `BGM_TENSION` di Ch.4–5), fade-in layar, dan pengecekan otomatis `suspicion_meter >= 75` untuk memicu **Ending 4** saat masuk Chapter 4.
- **Kelebihan:** Mengurangi duplikasi logika BGM, HUD, dan cek Game Over di kelima file chapter.
- **Kekurangan:** Logika khusus tiap chapter (seperti munculnya 2 bukti setelah Colin wafat di `chapter_2.gd`, kilatan petir di `chapter_4.gd`, atau patroli Prescott di `chapter_1.gd` & `chapter_5.gd`) tetap harus ditangani di masing-masing skrip anak.

---

### E. Shader GLSL & Alat Kompresi (`godot/assets/shaders/` & `tools/`)
- **`memory_glitch.gdshader`:** Membaca tekstur layar (`hint_screen_texture`), membagi layar menjadi 26 pita horizontal (`floor(uv.y * 26.0)`), menggeser pita acak, memisahkan kanal RGB (*chromatic aberration*), dan menambahkan kilatan statik sian.
- **`crt_scanline.gdshader`:** Menghasilkan garis scanline periodik (`sin`) dan penggelapan pinggiran layar (*vignette*) pada `cutscene_player.tscn`.
- **`tools/compress_assets.sh`:** Script Bash untuk mengonversi audio mentah ke Ogg Vorbis (`ffmpeg -c:a libvorbis -q:a 4`) dan gambar cutscene ke JPEG (`magick -strip -quality 82`), lengkap dengan mode simulasi `--dry-run` serta ringkasan ukuran awal vs akhir.

---

## 3. Penjelasan Teknis & Pemetaan 4 Mata Kuliah

| Mata Kuliah | Konsep yang Diterapkan | Kenapa Memakai Cara Ini | Kelebihan | Kekurangan |
| :--- | :--- | :--- | :--- | :--- |
| **Narrative Game (25%)** | Prolog + 5 Chapter, `23` titik pilihan dialog (JSON), `ItemCombiner` 6 HP, 2 meter rahasia (*Memory* & *Suspicion*), 5 Ending | Memisahkan konten dialog/bukti ke JSON agar mudah diedit, serta membatasi brute-force dengan 6 HP | Cerita bercabang terasa bermakna; 5 ending teruji otomatis | Penulisan flag di JSON harus sangat teliti agar tidak ada cabang buntu |
| **Komputer Grafik (25%)** | Translasi (`player`, `ScannerDrone`), Rotasi prosedural (`rotating_prop.gd`), Skalasi (scan/UI), `Camera2D`, `CanvasModulate` + `PointLight2D`, `CPUParticles2D`, 2 shader GLSL | Menggunakan pipeline 2D `640x360` filter `nearest` agar pixel art tajam dan efek atmosfer (lampu, glitch, hujan asam) berjalan real-time | Ringan di GPU, suasana noir konsisten, efek visual dinamis | Pencahayaan 2D & shader menambah kompleksitas urutan `CanvasLayer` |
| **Teknik Animasi (20%)** | `idle_*`, `walk_*`, `play_action_scan()`, patroli bobbing, dan 5 prinsip animasi (*Squash & Stretch*, *Anticipation*, *Follow Through*, *Timing*, *Ease In/Out*) | Memadukan sprite frame-by-frame untuk jalan/idle dengan `Tween` prosedural untuk kelenturan UI dan aksi scan | Gerakan terasa hidup, responsif, dan bebas bug arah hadap saat scan | Sebagian besar efek elastis bergantung pada kurva `Tween`, bukan animasi frame tambahan |
| **Pengolahan Data Multimedia (15%)** | Downscale `LANCZOS` + DCT Progressive JPEG (24 cutscene), PNG 256 warna + DEFLATE (`chapter3-slide1.png`), Ogg Vorbis 44.1 kHz (5 BGM Stereo 112k + 12 SFX Mono 80k), `tools/compress_assets.sh` | Cutscene dan audio mentah memakan puluhan MB; JPEG & Vorbis memangkas ukuran drastis tanpa merusak kualitas di layar 1280x720 | Hemat **93,5%** pada 25 cutscene (`53,25 MB -> 3,45 MB`); audio ringan (`11,32 MiB`) | Kompresi *lossy* tidak boleh dijalankan berulang-ulang pada file hasil kompresi karena menurunkan mutu |

### 3.1 Detail Teknis — *Narrative Game* (Bobot 25%)
- **Penyimpanan Data Terpisah (*Data-Driven JSON*):** Seluruh percakapan disimpan di `godot/data/dialogues/chapter_1..5_dialogue.json` (total `20` entri dialog utama dengan `23` titik pilihan bercabang: Ch.1 = 14, Ch.2 = 2, Ch.3 = 5, Ch.5 = 2), sementara daftar `20` bukti mentah + `7` hasil deduksi tersimpan di `godot/data/evidence/evidence_database.json`.
- **Mesin Dialog (`dialogue_box.gd`):** Menggunakan antrean `dialogue_queue` (`Array[Dictionary]`) dan *state* `is_typing` / `waiting_for_choice`. Efek *typewriter* memakai `Tween` dengan kecepatan `0.025s` per karakter dan memutar `sfx_text_blip.ogg`.
- **Mekanik *Analisis Sintesis* & *Core Gate* (`item_combiner.gd` & `exit_trigger.gd`):**
  - Pemain memiliki `max_hp = 60` (`wrong_combine_penalty = 10`, setara **6 HP**). Salah menggabung mengurangi 1 HP; jika mencapai `0`, sinyal `investigation_failed` memunculkan layar *Game Over* (*Try Again* mengulang chapter tanpa cutscene, atau *Main Menu*).
  - Setiap chapter mengunci gerbang keluar hingga **1 deduksi wajib** selesai (`ch1_core_combined` via `EVID-COMB-102`, `ch2_core_combined` via `EVID-COMB-202`, `ch3_core_combined` via `EVID-COMB-302`, dan `ch4_evidence_combined` via `EVID-COMB-401`). Deduksi opsional memberi bonus memori total hingga `+53%`.
- **Evaluator 5 Ending (`GameManager.determine_automatic_ending()`):** Mengevaluasi `suspicion_meter` dan `memory_meter` secara berurutan:
  1. `suspicion_meter >= 75` → **Ending 4** (*Dihapus & Direkondisi Permanen*, bisa menyergap di Ch.4 atau Ch.5).
  2. `memory_meter < 50` → **Ending 5** (*Alat yang Patuh*).
  3. `memory_meter >= 70` dan `suspicion_meter < 40` → **Ending 2** (*Kesepian Sang Pemimpin Bayangan*).
  4. `memory_meter >= 70` (dengan `40 <= suspicion_meter < 75`) → **Ending 1** (*Pengorbanan yang Membakar Kota*).
  5. `50 <= memory_meter < 70` (dengan `suspicion_meter < 75`) → **Ending 3** (*Membunuh Ayah untuk Kedua Kalinya*).

### 3.2 Detail Teknis — *Komputer Grafik* (Bobot 25%)
- **Pipeline Rendering 2D (`project.godot`):** Kanvas virtual `640x360` dengan *window override* `1280x720`, stretch mode `canvas_items`, dan texture filter `nearest` agar piksel *pixel art* tetap tajam tanpa interpolasi buram.
- **Transformasi Objek 2D:**
  - **Translasi:** `player.gd` menghitung `velocity * speed` pada `CharacterBody2D.move_and_slide()`; `scanner_drone.gd` memakai interpolasi linier `patrol_start.lerp(patrol_end, _progress)` untuk patroli bolak-balik.
  - **Rotasi Prosedural:** `rotating_prop.gd` memutar sudut setiap frame (`rotation_degrees = fmod(rotation_degrees + rotation_speed_deg * delta, 360.0)`) dan menggambar bilah kipas serta radar secara matematis menggunakan `draw_circle()`, `draw_line()`, dan `draw_arc()` di `_draw()`.
  - **Skalasi:** Gelombang cincin pemindai (`_spawn_holo_scan_effect` di `player.gd`) membesar dari `Vector2(0.3, 0.3)` ke `Vector2(1.45, 1.45)`, serta skala buka-tutup UI di `detective_notebook.gd` (`0.12 -> 1.0`) dan `item_combiner.gd`.
- **Kamera, Pencahayaan, & Partikel:**
  - `Camera2D` (`zoom = 0.85`) di `player.gd` memiliki mode *follow + smoothing* untuk map besar (`sub_sector_4`, `sub_sector_4_warehouse`) dan mode statis terpusat untuk ruang kecil (`apartment_vance`, `indoor_office`).
  - Pencahayaan memakai kombinasi `CanvasModulate` (warna dasar gelap *noir*) dan `PointLight2D` pada lampu meja/neon/terminal, serta `CPUParticles2D` untuk hujan asam (`AcidRainParticles`) dan abu/percikan listrik (`PhosphorAshParticles`, `UndercitySparks`).
- **Shader GLSL Kustom:**
  - `memory_glitch.gdshader`: Membaca framebuffer layar via `hint_screen_texture`, memecah layar menjadi `26` pita horizontal (`floor(uv.y * 26.0)`), menggeser pita acak (`tear`), memisahkan kanal R/G/B (`rgb_offset = 0.012 * glitch_strength`), dan menambah garis statik sian.
  - `crt_scanline.gdshader`: Menghitung gelombang periodik `sin(uv.y * scanline_density * PI + TIME * flicker_speed)` untuk garis scanline dan `dot(centered, centered)` untuk vignette radial pada cutscene.

### 3.3 Detail Teknis — *Teknik Animasi* (Bobot 20%)
- **Animasi Karakter & NPC (`AnimatedSprite2D`):**
  - `player.gd`: Animasi `idle_down/up/left/right` dan `walk_down/up/left/right` berdasarkan arah gerak WASD.
  - `play_action_scan()`: Mempertahankan sprite `idle_*` sesuai arah hadap terakhir (`last_direction`) agar tidak berkedip menghadap depan, sambil menjalankan animasi skala + laser `Line2D`.
  - Patroli `npc.gd` & `chapter_5.gd`: Menggunakan fungsi gelombang `sin(_walk_bob_t)` untuk ayunan vertikal langkah NPC, serta pose khusus `wafat.png` untuk Colin dan Garrick.
- **5 Prinsip Animasi (Parameter Nyata):**
  1. **Squash & Stretch:** Mulai jalan `(1.10, 0.90)` → berhenti `(0.92, 1.08)` di `player.gd`; prompt `[E]` `(0.55, 1.38) -> (1.15, 0.86) -> (1, 1)` di `interactable.gd`.
  2. **Anticipation:** Kompresi singkat `(1.12, 0.88)` selama `0.06s` sebelum sinar scan meluncur (`player.gd`); ikon hasil mengecil ke `(0.25, 0.25)` sebelum membesar (`item_combiner.gd`).
  3. **Follow Through:** Overshoot elastis memakai `Tween.TRANS_BACK` + `Tween.EASE_OUT` pada karakter (`0.10s–0.12s`), buka buku catatan (`0.26s`), dan ikon hasil (`0.18s`), serta peluruhan eksponensial `memory_glitch` (`0.55s`).
  4. **Timing:** Jeda terukur di setiap aksi (`0.06s–0.12s` squash, `0.34s` interval langkah kaki `sfx_walk.ogg`, `0.025s`/karakter teks dialog).
  5. **Ease In Ease Out:** Kombinasi `TRANS_QUAD`, `TRANS_CUBIC`, `TRANS_EXPO`, dan `TRANS_BACK` dengan `EASE_IN` / `EASE_OUT` di seluruh transisi UI dan kamera.

### 3.4 Detail Teknis — *Pengolahan Data Multimedia* (Bobot 15%)
- **Optimasi Gambar Cutscene (`25` berkas):**
  - `24` slide `.jpg`: *Downscale* dari `2752x1536` ke `1280x720` memakai filter `LANCZOS`, lalu dikompresi **lossy DCT Progressive JPEG** (Q=85, chroma subsampling + Huffman coding). Total ukuran turun dari `51.213,3 KB` → `3.194,6 KB` (**-93,8%**).
  - `1` slide `.png` (`chapter3-slide1.png`): *Downscale* `LANCZOS` (`1672x941 → 1280x720`), kuantisasi palet **256 warna (`FASTOCTREE`)** + *Floyd-Steinberg dithering*, lalu kompresi **lossless DEFLATE** (`2.040,7 KB → 257,9 KB`, **-87,4%**).
  - Total 25 cutscene: `53.253,9 KB` → `3.452,4 KB` (**efisiensi 93,5%**).
- **Optimasi Audio (`17` berkas `.ogg` final di `godot/assets/audio/`):**
  - Menggunakan **Ogg Vorbis (`libvorbis`, 44.1 kHz)** yaitu kompresi **lossy berbasis model psikoakustik (MDCT)** yang membuang frekuensi di luar ambang pendengaran manusia.
  - **5 BGM Stereo (112 kbps):** `bgm_main_menu.ogg`, `bgm_chapter1_2.ogg`, `bgm_investigation.ogg`, `bgm_tension.ogg`, `bgm_ending.ogg` (total `11.456,7 KB` / `11,19 MiB`).
  - **12 SFX Mono (80 kbps + pemangkasan jeda senyap):** `sfx_ui_click`, `sfx_text_blip` (potongan pulsa 40ms, `3,8 KB`), `sfx_walk`, `sfx_evidence_get`, `sfx_notebook_open/close`, `sfx_combiner_open/close`, `sfx_combine_success/fail`, `sfx_door`, `sfx_scan` (total `139,8 KB`).
- **Otomatisasi Script (`tools/compress_assets.sh`):** Menjalankan `ffmpeg -c:a libvorbis -q:a 4` (`--audio`) dan `magick -strip -quality 82` (`--images`), lengkap dengan mode simulasi `--dry-run` dan laporan total penghematan otomatis.

---

## 4. Pemenuhan Poin TOR Lengkap (`TOR_CAPSTONE.md`)

| Poin TOR | Kriteria / Syarat di TOR | Implementasi Aktual di Proyek |
| :--- | :--- | :--- |
| **A. Latar Belakang** | Kolaborasi 4 bidang dalam prototipe game naratif interaktif | Terintegrasi dalam *The Lethe Protocol: Concord 2084* di Godot 4.7.2 |
| **B. Tema** | *Interactive Narrative Game for Education, Culture, Social Campaign, or Entertainment* | *Adventure Puzzle & Pelestarian Budaya Lokal* (Cyberpunk Noir Nusantara, isu tanah adat & aksara Nusantara) |
| **C. Tujuan (1–5)** | Transformasi grafika, narasi bercabang, animasi karakter/objek, aset multimedia efisien, siap presentasi | Seluruh 5 tujuan terpenuhi penuh dan teruji |
| **D.1 Produk Utama** | Prototipe game naratif interaktif, minimal 10 menit gameplay | Prolog + Chapter 1–5 + 5 Ending (`>10` menit gameplay) di `godot/` |
| **D.2 Dokumen** | GDD, Storyboard, UML sederhana, Laporan Teknis, Publikasi | `GDD.pdf` & `GDD.md`, Storyboard di `Proposal Capstone Project Kelompok 5.md`, `UML_DIAGRAMS.md`, `LAPORAN_TEKNIS.md`, `PUBLIKASI.md` |
| **D.3 Media Pendukung** | Video Demo 5–10 menit, Poster Proyek, Pitch Deck | Pitch Deck (`presentasi_final.html` & `presentasi_final.pdf`) + `SPEAKER_NOTES_PPT.md` + `SPEAKER_NOTES_PRESENTASI.md` |
| **E.1–E.4 Teknis** | Narrative (25%), Grafika (25%), Animasi (20%), Multimedia (15%) | Terpenuhi melebihi batas minimal (5 ending, 23 cabang, 2 shader, 5 prinsip animasi, efisiensi cutscene 93,5%) |
| **F. Metode Pelaksanaan** | Tahap 1 Pra-Produksi, Tahap 2 Produksi, Tahap 3 Pengujian, Tahap 4 Finalisasi | Proposal selesai, build lengkap, 7 uji otomatis *headless* (`godot/tests/`), build final & presentasi |
| **G. Format Kelompok** | 4–5 mahasiswa (Kelompok 5) | Harri Supriadi, Maula Mirza Ananda, Muhiban Fadlan Nursaid, Zahran Zaidan Saputra, Zharfan Faza Wibawa |

---

## 5. Ringkasan Kelebihan & Kekurangan Arsitektur Keseluruhan

### Kelebihan Utama Proyek
1. **Teruji Secara Otomatis:** Memiliki 7 skrip pengujian *headless* di `godot/tests/` (`smoke_test.gd` s.d. `test_ch4_ch5.gd`) yang memastikan tidak ada scene rusak, save/load aman, dan semua 5 ending bisa dicapai.
2. **Modular & Data-Driven:** Dialog dan basis data bukti dipisah ke JSON, sehingga revisi teks maupun penyederhanaan kosakata dapat dilakukan cepat tanpa merusak logika kode.
3. **Integrasi 4 Mata Kuliah Nyata:** Setiap mata kuliah tidak berdiri sendiri sebagai tempelan, melainkan saling terhubung (misalnya interaksi bukti memicu animasi scan + SFX Ogg Vorbis + glitch shader + perubahan meter narasi).

### Kekurangan / Keterbatasan yang Perlu Diketahui Saat Tanya Jawab
1. **Single-Player Offline & Simpanan JSON Polos:** File save di `user://saves/` belum dienkripsi karena fokus utama adalah prototipe desktop dan kemudahan debugging.
2. **Skalabilitas `GameManager`:** Jika jumlah chapter ditambah jauh melebihi 5 chapter, logika flag dan meter di `GameManager.gd` sebaiknya dipecah menjadi beberapa manajer terpisah.
3. **Ketergantungan ID String:** Hubungan antara `interactable.gd`, file dialog JSON, dan `evidence_database.json` mengandalkan kecocokan string ID (`EVID-102`, `ch1_core_combined`), sehingga butuh pengujian rutin setiap kali ada ID baru.
