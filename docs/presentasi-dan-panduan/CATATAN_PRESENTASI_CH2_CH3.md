# Catatan Presentasi Teknis: Chapter 2 & Chapter 3

**Proyek:** *The Lethe Protocol: Concord 2084* (Godot Engine 4.7.2)  
**Cakupan:** Pembedahan implementasi aktual **Chapter 2 (*Dok Whitehall Bawah*)** & **Chapter 3 (*Sektor 0 & Undercity*)** beserta pemetaannya ke 3 mata kuliah (*Perancangan Narrative Game*, *Grafika Komputer*, dan *Teknik Animasi*) sebagai panduan bicara saat demo *live*.

---

## Ringkasan Alur Chapter 2 & Chapter 3

1. **Chapter 2 — *Dok Whitehall Bawah*** (`chapter_2.tscn`, `chapter_2.gd`)
   - **Map 1 (`indoor` / `indoor_office.tscn`):** Arthur menginspeksi Terminal Kuantum di Kantor Direktur Lucian Graves Lt. 80 (`EVID-201`: log peretasan *Deep Vault* memakai algoritma `VANCE-CIPHER_REV3` berlatensi `0.040s` berbasis aksara Nusantara), lalu melapor ke `NPCLucian` (`EVID-202`) untuk memperoleh **Token Otoritas Penyerbuan**.
   - **Map 2 (`ch2_dock` / `ch2_tactical_van.tscn`):** Penyerbuan dok menangkap buronan **Sparrow** yang ternyata adalah **Colin Ward** (`NPCColin`), sahabat masa kecil Arthur. Dalam bilik kedap suara van taktis (`EVID-203` + overlay cutscene `chapter_2`), Colin mengungkap bahwa **Arthur ("Thur")** adalah *Kepala Arsitek Kognitif* perancang *The Lethe Protocol* yang menanam pintu belakang **Protokol Jayabaya** bersandi aksara mendiang ayahnya (**Edward Vance**).
   - **Konflik & Titik Balik:** Sebelum Colin selesai bicara, sistem pengaman otomatis Graves menyuntikkan racun saraf hidrolik ke kerah Colin. Dengan sisa napasnya, Colin membisikkan fragmen sandi (`12-09`, generasi ke-4) dan menggoreskan pesan darah `SEKTOR 0 // LACI 884-B` di kaca van. Setelah Arthur memeriksa kaca van (`EVID-204`) dan kerah racun (`EVID-205`), **Detective Miles Prescott** membuka pintu van (`CH3_ALIBI`) untuk menginterogasi alibi Arthur.
   - **Gerbang Keluar Ch.2 (`ExitTrigger`):** Mensyaratkan `colin_sparrow_met`, `evid_204_collected`, `evid_205_collected`, `ch3_alibi_cleared`, dan **Core Gate** `ch2_core_combined` (`EVID-203 + EVID-204 -> EVID-COMB-202`).

2. **Chapter 3 — *Sektor 0 & Undercity*** (`chapter_3.tscn`, `chapter_3.gd`)
   - **Map 1 (`ch3_sector0` / `ch3_sector0.tscn`):** Arthur menyusup ke Bunker Arsip Sektor 0 yang dijaga `ScannerDrone1` & `ScannerDrone2` (kecepatan, skala sensor, dan jumlah drone aktif ditentukan langsung oleh pilihan alibi `CH3_ALIBI` di akhir Ch.2). Jika tersorot sensor, Arthur dikembalikan ke titik masuk `Vector2(70, 286)`.
   - **Puzzle `DialLockUI` (`dial_lock_ui.gd`):** Arthur membuka `Locker884BTrigger` menggunakan kombinasi 5 digit `1-2-0-9-4` dari deduksi `EVID-COMB-202`. Laci terbuka dengan cutscene `chapter3-slide1.png` dan memberikan *Dead Drop #1*: `EVID-301` (Ukiran Kayu Edward Vance) & `EVID-302` (Kaset Mikro Rekaman Suara Arthur).
   - **Map 2 (`ch3_undercity` / `ch3_undercity.tscn`):** Arthur turun ke Stasiun Maglev Tua Undercity dan berhadapan dengan **Komandan Garrick Shaw** (`NPCGarrick`) serta `TacticalOfficer` (`EVID-303`). Pemain menentukan nasib Shaw—menyelamatkannya lewat peringatan ranjau palsu + sandi *"Gema Nusantara // 1-2-0-9-4"* (memicu *inline cutscene* `chapter3-slide2.jpg`) atau memerintahkan tembak granat fosfor (memunculkan `PhosphorFireGroup` berisi jasad Shaw & partikel abu). Keduanya menghasilkan `EVID-303` (Tabung Titanium *Dead Drop #2*).
   - **Gerbang Keluar Ch.3 (`ExitTrigger`):** Mensyaratkan `garrick_shaw_saved` dan **Core Gate** `ch3_core_combined` (`EVID-COMB-301 + EVID-303 -> EVID-COMB-302` *Blueprint Master Override Key*).

---

## Tabel Pemetaan Cepat (Konsep Matkul → Implementasi Ch.2 & Ch.3 → File & Baris Kode)

| Mata Kuliah | Konsep / Kriteria TOR | Implementasi Nyata di Ch.2 & Ch.3 | File & Baris Kode |
| :--- | :--- | :--- | :--- |
| **Narrative Game** | Premis, Tokoh & Konflik | Identitas ganda Arthur (*Thur*), pengorbanan Colin Ward, konfrontasi moral Garrick Shaw | `chapter_2_dialogue.json`, `chapter_3_dialogue.json` |
| **Narrative Game** | Percabangan Dialog (Ch.2) | **1 blok keputusan (2 opsi):** respon dingin vs membela celah arsitek ke Graves (`memory +12`, `suspicion +20`) | `godot/data/dialogues/chapter_2_dialogue.json` (`L42-L63`) |
| **Narrative Game** | Percabangan Dialog (Ch.3) | **2 blok keputusan (5 opsi):** 3 alibi ke Prescott (`CH3_ALIBI`) + 2 nasib Garrick Shaw (`EVID-303`: selamatkan `memory +18, suspicion +30` vs fosfor `memory +2, suspicion -25`) | `godot/data/dialogues/chapter_3_dialogue.json` (`L26-L73`, `L106-L133`) |
| **Narrative Game** | Konsekuensi Flag Cross-Chapter | Flag `ch3_alibi_calm / aggressive / nervous` dari dialog `CH3_ALIBI` mengatur jumlah, kecepatan, dan ukuran sensor drone di Sektor 0 | `godot/scenes/chapters/chapter_3/chapter_3.gd` (`L71-L101`) |
| **Narrative Game** | Sintesis Bukti & *Core Gate* | 4 resep aktif Ch.2–Ch.3 (`EVID-COMB-201`, wajib `EVID-COMB-202`, `EVID-COMB-301`, wajib `EVID-COMB-302`) dengan integritas 6 HP (`-10`/salah) | `godot/scripts/item_combiner.gd` (`L50-L53`, `L478-L532`), `GameManager.gd` (`L306-L314`) |
| **Grafika Komputer** | Translasi Objek | Patroli `ScannerDrone` via interpolasi linear `patrol_start.lerp(patrol_end, _progress)` + gerak 4 arah `Player` (`velocity * speed`) | `godot/scripts/puzzle/scanner_drone.gd` (`L67-L85`), `player.gd` (`L120-L131`) |
| **Grafika Komputer** | Rotasi Objek Prosedural | `SecurityRadarHub` berputar kontinu `85°/detik` (`fmod(..., 360.0)`) dan digambar dengan primitif vektor `_draw()` | `godot/scripts/common/rotating_prop.gd` (`L10-L20`), `ch3_sector0.tscn` (`L122-L127`) |
| **Grafika Komputer** | Skalasi Objek & UI | Skala kerucut sensor drone `_sensor_area.scale`, skala world prop (`0.45`/`0.4`), skala ring scan `0.3 → 1.45`, serta skala responsif UI notebook/combiner | `scanner_drone.gd` (`L86-L92`), `player.gd` (`L235-L238`), `chapter_2.tscn`, `chapter_3.tscn` |
| **Grafika Komputer** | Sistem Kamera (`Camera2D`) | `zoom = 0.85`; keempat map Ch.2–Ch.3 memakai mode statis terpusat (`follow = false`, `global_position = size * 0.5 = (320, 170)`) | `godot/scripts/world.gd` (`L5-L54`), `player.gd` (`L38-L65`), `player.tscn` (`L25-L28`) |
| **Grafika Komputer** | Sistem Partikel (`CPUParticles2D`) | `PhosphorAshParticles` (bara oranye naik saat rute kill) & `UndercitySparks` (36 percikan sian ambient stasiun maglev) | `godot/scenes/maps/ch3_undercity.tscn` (`L95-L108`, `L124-L139`) |
| **Grafika Komputer** | Pencahayaan (`CanvasModulate` + `PointLight2D`) | `OfficeNoirModulate` + `ExecutiveDeskLight` & `ArchiveTerminalLight` di awal Ch.2; visualisasi zona bahaya merah `_cone_rect` pada drone Sektor 0 | `indoor_office.tscn` (`L112-L127`), `scanner_drone.gd` (`L58-L63`) |
| **Grafika Komputer** | Shader `.gdshader` | `memory_glitch.gdshader` (`hint_screen_texture`, 26 pita robekan, RGB split `0.012`) & `crt_scanline.gdshader` (gelombang `sin` + vignette) | `memory_glitch.gdshader` (`L1-L34`), `crt_scanline.gdshader` (`L1-L19`), `UIManager.gd` (`L27-L70`) |
| **Teknik Animasi** | Animasi Karakter (`AnimatedSprite2D`) | Arthur (`idle_*`, `walk_*` 4 frame `6 fps`, `play_action_scan()`) & Colin (`colin_sprite_frames.tres` 4 arah + state khusus `dead` memakai `wafat.png`) | `player_sprite_frames.tres`, `colin_sprite_frames.tres`, `npc.gd` (`L267-L294`) |
| **Teknik Animasi** | 5 Prinsip Animasi (`Tween`) | *Squash & Stretch*, *Anticipation*, *Follow Through* (`TRANS_BACK`/`TRANS_EXPO`), *Timing* (`0.025s` ketik, `0.04s` shake, `0.34s` langkah), *Ease In/Out* | `player.gd` (`L198-L249`), `interactable.gd` (`L62-L68`), `item_combiner.gd` (`L141-L165`, `L490-L528`), `dialogue_box.gd` (`L380-L398`) |

---

## 1. Pembedahan Mendalam: Perancangan Narrative Game

### A. Dinamika Konflik & Struktur Plot Ch.2–Ch.3
- **Pembalikan Peran (*Plot Twist*):** Di Ch.1 Arthur berperan sebagai aparat patuh The Registry. Di Ch.2–Ch.3, penemuan `EVID-201` (`VANCE-CIPHER_REV3`) dan kesaksian Colin Ward (`EVID-203`) membalikkan premis: **Arthur sendiri adalah perancang arsitektur kognitif The Lethe Protocol** yang memorinya dicuci setelah mencoba menyisipkan pintu belakang *Protokol Jayabaya*.
- **Ketegangan Ganda (*Dual Hidden Meters*):** Setiap keputusan di Ch.2 & Ch.3 memaksa pemain menimbang dua variabel di `GameManager.gd` (`memory_meter` dan `suspicion_meter`, keduanya di-clamp `0..100`):
  - Mengejar kebenaran (`memory_meter` naik) sering memicu kecurigaan (`suspicion_meter` naik).
  - Menjaga penyamaran (`suspicion_meter` turun) mengorbankan kesadaran atau nyawa sekutu (mis. opsi membombardir Garrick Shaw).

### B. Bedah Titik Percabangan Dialog & Dampak Variabel Aktual
*(Catatan terminologi untuk presentasi: di `chapter_2_dialogue.json` terdapat **1 blok keputusan dengan 2 opsi pilihan**, sedangkan di `chapter_3_dialogue.json` terdapat **2 blok keputusan dengan total 5 opsi pilihan** — keseluruhannya **3 blok percabangan / 7 opsi pilihan** pada Ch.2–Ch.3).*

1. **Chapter 2 — Interaksi `EVID-202` dengan Direktur Lucian Graves** (`chapter_2_dialogue.json` baris 42–63)
   - *Opsi 1:* `"Jawab dingin dan analitis: kambinghitamkan mantan teknisi biro"` → `memory +0`, `suspicion +0`, set flag `graves_token_issued`, `graves_respon_dingin`.
   - *Opsi 2:* `"Pertanyakan apakah celah ini sengaja ditinggalkan arsitek masa lalu"` → `memory +12`, `suspicion +20`, set flag `graves_token_issued`, `graves_respon_membela`. Graves menegur Arthur dan menyimpan kecurigaan; dialog pasca-pertemuan `NPCLucian` berubah sesuai flag (`chapter_2.gd` baris 65–76).

2. **Chapter 2→3 — `CH3_ALIBI` dengan Detective Miles Prescott di Pintu Van** (`chapter_3_dialogue.json` baris 26–73)
   - *Dipicu otomatis* setelah `colin_sparrow_met`, `evid_204_collected`, dan `evid_205_collected` terpenuhi (`chapter_2.gd` baris 169–177).
   - *Opsi 1 (Tenang):* `"Dia menolak bicara dan hanya meracau kutukan masa lalu"` → set `ch3_alibi_cleared`, `ch3_alibi_calm` (`memory +0`, `suspicion +0`).
   - *Opsi 2 (Agresif/Otoritatif):* `"Jangan pertanyakan kewenanganku di bawah Surat Perintah Eksekutif Graves!"` → set `ch3_alibi_cleared`, `ch3_alibi_aggressive` (`memory +0`, `suspicion +0`).
   - *Opsi 3 (Gugup):* `"Jawab terbata-bata mengingat masa kecil yang baru kau ingat"` → set `ch3_alibi_cleared`, `ch3_alibi_nervous` (`memory +0`, `suspicion +0`).
   - **Dampak Gameplay Nyata di Sektor 0 (`chapter_3.gd` baris 71–101):** Pilihan alibi langsung memodifikasi profil keamanan drone di `ch3_sector0`:
     - `calm` → 1 drone aktif (`ScannerDrone1`), `speed = 58.0`, `sensor_scale = 0.85`.
     - `aggressive` → 2 drone aktif, `speed = 82.0`, `sensor_scale = 1.0`.
     - `nervous` → 2 drone aktif, `speed = 110.0`, `sensor_scale = 1.25`.

3. **Chapter 3 — Konfrontasi `EVID-303` dengan Garrick Shaw & Perwira Taktis** (`chapter_3_dialogue.json` baris 106–133)
   - *Opsi 1 (Selamatkan Shaw):* `"Teriakkan peringatan ranjau palsu & bisikkan sandi 12094 ke Shaw"` → `memory +18`, `suspicion +30`, set `garrick_shaw_resolved`, `garrick_shaw_saved`, `garrick_shaw_spared`. Memutar *inline cutscene* `chapter3-slide2.jpg` (`dialogue_box.gd`), lalu `chapter_3.gd` menyembunyikan `NPCGarrick` & `TacticalOfficer` karena Shaw kabur bersama penyintas.
   - *Opsi 2 (Jaga Penyamaran):* `"Perintahkan tembak fosfor demi menjaga penyamaran"` → `memory +2`, `suspicion -25`, set `garrick_shaw_resolved`, `garrick_shaw_saved`, `garrick_shaw_killed`. `chapter_3.gd` menyembunyikan `NPCGarrick` dan mengaktifkan `PhosphorFireGroup` (`GarrickCorpse` + `PhosphorAshParticles`).

*(Tambahan bonus memori pasif di Ch.2–Ch.3: `Evidence201` `+1`, `NPCColin / EVID-203` `+5`, `Evidence204` `+1`, `Evidence205` `+1`, `_on_locker_unlocked()` di Sektor 0 `+2`, dan `Evidence304` puntung kretek Undercity `+2`.)*

### C. Resep Sintesis Bukti (`item_combiner.gd` & `evidence_database.json`) di Ch.2–Ch.3
Saat pemain menekan `[C]`, `ItemCombiner` menguji kecocokan pasangan bukti dari `recipes` (`item_combiner.gd` baris 50–53). Jika salah kombinasi, integritas forensik (`max_hp = 60`) berkurang `10` per kesalahan.

| Chapter | Bahan A + Bahan B | Hasil Sintesis & Deduksi | Bonus Memori | Sifat & Flag Gate |
| :---: | :--- | :--- | :---: | :--- |
| **Ch.2** | `EVID-COMB-102` + `EVID-201` | `EVID-COMB-201` (*Protokol Jayabaya Rancangan Arthur*) / `DEDUKSI-201` | `+18` | Opsional (penguat rute High Memory) |
| **Ch.2** | `EVID-203` + `EVID-204` | `EVID-COMB-202` (*Brankas Rahasia Sektor 0*, sandi `1-2-0-9-4`) / `DEDUKSI-202` | `+3` | **Core Gate Wajib Ch.2** (`ch2_core_combined`) & kunci puzzle `DialLockUI` |
| **Ch.3** | `EVID-301` + `EVID-302` | `EVID-COMB-301` (*Kunci Enkripsi Ukiran Edward*) / `DEDUKSI-301` | `+4` | Langkah antara di Ch.3 |
| **Ch.3** | `EVID-COMB-301` + `EVID-303` | `EVID-COMB-302` (*Blueprint Master Override Key*) / `DEDUKSI-302` | `+5` | **Core Gate Wajib Ch.3** (`ch3_core_combined`) untuk lanjut ke Lantai 80 |

---

## 2. Pembedahan Mendalam: Grafika Komputer

### A. Transformasi Objek 2D (Translasi, Rotasi, Skalasi)
1. **Translasi (Perpindahan Koordinat):**
   - **Patroli `ScannerDrone` (`godot/scripts/puzzle/scanner_drone.gd`, baris 67–85):** Drone di `ch3_sector0.tscn` berpatroli bolak-balik menggunakan interpolasi linear (*LERP*) antara vektor `patrol_start` dan `patrol_end`:
     ```gdscript
     var dist := patrol_start.distance_to(patrol_end)
     var step := (speed * delta) / dist
     _progress += step * float(_dir)
     if _progress >= 1.0: _progress = 1.0; _dir = -1
     elif _progress <= 0.0: _progress = 0.0; _dir = 1
     position = patrol_start.lerp(patrol_end, _progress)
     ```
     Nilai node di `ch3_sector0.tscn`: `ScannerDrone1` (`(100, 96)` ↔ `(275, 96)`), `ScannerDrone2` (`(415, 152)` ↔ `(570, 152)`, `start_progress = 0.5`).
   - **Translasi Player & NPC:** `player.gd` (baris 120–131) menggerakkan `CharacterBody2D` 4 arah dengan `velocity = input_vector.normalized() * speed` (`speed = 120.0`) lalu `move_and_slide()`. Di Ch.2 (`chapter_2.gd` baris 185, 201), `NPCPrescott` ditranslasikan posisinya ke ambang pintu van `(320, 282)` lalu bergeser ke `(264, 282)` setelah dialog alibi selesai.

2. **Rotasi Prosedural:**
   - **`RotatingProp` pada `SecurityRadarHub` (`godot/scripts/common/rotating_prop.gd`, baris 10–20 & `ch3_sector0.tscn` baris 122–127):**
     Radar di atas ruang arsip Sektor 0 (`position = (320, 58)`, `prop_radius = 12.0`, `rotation_speed_deg = 85.0`) berputar setiap frame melalui:
     ```gdscript
     rotation_degrees = fmod(rotation_degrees + rotation_speed_deg * delta, 360.0)
     ```
     Visual radarnya juga digambar secara prosedural dengan primitif vektor di `_draw()` (`draw_circle`, 4 bilah `draw_line` bersudut `PI * 0.5`, dan cincin `draw_arc` dengan `TAU`).

3. **Skalasi:**
   - **Skalasi Kerucut Sensor Drone (`scanner_drone.gd`, baris 86–92):** Saat profil keamanan Sektor 0 diterapkan, `apply_security_profile()` mengubah skala area deteksi dan menyesuaikan posisi Y agar tetap menempel di badan drone:
     ```gdscript
     _sensor_area.scale = Vector2(sensor_scale, sensor_scale) # 0.85, 1.0, atau 1.25
     _sensor_area.position = Vector2(0, (cone_size.y * sensor_scale) * 0.5 + 8.0)
     ```
   - **Skalasi Prop & Sprite Dunia:** `Evidence204` dan `Evidence205` (`chapter_2.tscn`) memakai `world_item_scale = 0.45`, `Evidence304` (`chapter_3.tscn`) memakai `world_item_scale = 0.4`, `Player` memakai `sprite_scale = Vector2(0.12, 0.12)`, `NPCColin` memakai `Vector2(0.25, 0.25)`, dan `GarrickCorpse` di `ch3_undercity.tscn` memakai `Vector2(0.24, 0.24)`.
   - **Skalasi Efek Scan & UI:** Gelombang scan holografis `Line2D` di `player.gd` (baris 235–238) membesar dari `Vector2(0.3, 0.3)` ke `Vector2(1.45, 1.45)`; sementara `ItemCombiner` dan `DetectiveNotebook` menskalakan panelnya secara dinamis terhadap ukuran viewport (`fit` / `scale_factor`).

### B. Sistem Kamera (`Camera2D`)
- Konfigurasi dasar ada di `player.tscn` (baris 25–28): `zoom = Vector2(0.85, 0.85)`, `position_smoothing_enabled = true`, `position_smoothing_speed = 7.0`.
- Pada `world.gd` (baris 5–54) dan `player.gd` (`set_map_bounds`, baris 38–65), **keempat peta di Ch.2 & Ch.3** (`indoor`, `ch2_dock`, `ch3_sector0`, `ch3_undercity`) semuanya berukuran `Vector2(640, 340)` dan diatur menggunakan **mode kamera statis terpusat** (`follow = false`):
  ```gdscript
  camera.position_smoothing_enabled = false
  camera.top_level = true
  camera.global_position = size * 0.5 # terkunci di tengah ruangan (320, 170)
  ```
  Berbeda dengan map luas Ch.1 (`sub_sector_4.tscn` `640x440` dan `sub_sector_4_warehouse.tscn` `680x440`) yang memakai `follow = true` dengan `limit_left/top/right/bottom`, mode statis di Ch.2 & Ch.3 menjaga seluruh ruang interogasi van, lintasan patroli drone Sektor 0, serta peron Undercity tetap terbaca dalam satu bidang pandang taktis tanpa pergeseran kamera yang membingungkan pemain.

### C. Sistem Partikel (`CPUParticles2D`)
Kedua sistem partikel di Ch.2–Ch.3 berada di `godot/scenes/maps/ch3_undercity.tscn`:
1. **`UndercitySparks` (baris 124–139):** Percikan listrik/debu sian ambient yang aktif terus-menerus di stasiun maglev bawah tanah (`z_index = 15`, `amount = 36`, `lifetime = 2.2`, `preprocess = 0.8`, kotak emisi `280x120`, arah `(0.15, -1)`, `spread = 45.0`, `gravity = (0, -10)`, kecepatan `12.0–28.0`, `scale_amount = 1.5–2.8`, warna `Color(0.0, 0.94, 1.0, 0.42)`).
2. **`PhosphorAshParticles` (baris 95–108):** Berada di dalam `PhosphorFireGroup` (`visible = false` secara default). Hanya menyala jika pemain memilih menembakkan granat fosfor ke arah Garrick Shaw (`chapter_3.gd` baris 256–261), memancarkan bara abu oranye melayang ke atas (`amount = 18`, `lifetime = 1.6`, kotak emisi `22x10`, `direction = (0, -1)`, `spread = 28.0`, `gravity = (0, -8)`, kecepatan `6.0–16.0`, warna `Color(0.95, 0.52, 0.2, 0.55)`).

### D. Pencahayaan (`CanvasModulate` & `PointLight2D`) dan Shader (`.gdshader`)
- **Pencahayaan:**
  - Di awal Ch.2 (`indoor_office.tscn` baris 112–127), atmosfer malam kantor Graves dibentuk oleh `OfficeNoirModulate` (`CanvasModulate`, warna biru-gelap `Color(0.66, 0.74, 0.88, 1)`) yang dipadukan dengan dua `PointLight2D` bertekstur `GradientTexture2D` radial `256x256`: `ExecutiveDeskLight` (sian `Color(0, 0.9, 1, 1)`, `energy = 0.85`, `texture_scale = 1.6` menyorot meja & Terminal Kuantum `EVID-201`) dan `ArchiveTerminalLight` (amber `Color(1, 0.72, 0.35, 1)`, `energy = 0.7`, `texture_scale = 1.2`).
  - Pada `ch2_tactical_van.tscn`, `ch3_sector0.tscn`, dan `ch3_undercity.tscn`, pencahayaan gelap sudah *baked* pada ilustrasi peta `MapSprite`, lalu diperkuat oleh zona sorot sensor merah drone (`_cone_rect` `Color(0.95, 0.16, 0.22, 0.22)` di `scanner_drone.gd`), partikel `UndercitySparks`/`PhosphorAshParticles`, dan *travel blackout* (`TravelCurtain` di `UIManager.gd`).
- **Shader `.gdshader` yang Aktif di Ch.2 & Ch.3:**
  1. **`memory_glitch.gdshader` (`MemoryGlitchOverlay` di `UIManager.gd`, baris 27–70):** Membaca framebuffer aktif lewat `uniform sampler2D screen_tex : hint_screen_texture, filter_nearest`, membagi layar menjadi `26` pita horizontal (`band = floor(uv.y * 26.0)`), menggeser UV horizontal secara acak (`tear = step(0.62, band_noise) * ... * 0.045 * glitch_strength`), lalu melakukan *RGB chromatic aberration split* (`rgb_offset = 0.012 * glitch_strength`) dan kilatan statik sian. Terpicu otomatis setiap kali sinyal `GameManager.memory_flashback` aktif di Ch.2 & Ch.3 (mis. mengambil bukti, kesaksian Colin `EVID-203`, membuka Laci `884-B`, dan sintesis deduksi) dengan intensitas `clampf(0.45 + float(amount) * 0.04, 0.5, 0.95)`.
  2. **`crt_scanline.gdshader` (`CRTScanlineOverlay` di `cutscene_player.tscn`, baris 7–35):** Menghasilkan garis pindai periodik `sin(uv.y * 360.0 * PI + TIME * 3.5)` (`scanline_opacity = 0.12`) dan *radial vignette* (`vignette_strength = 0.32`). Aktif saat transisi masuk Ch.2 (`cutscene_id = "chapter_1"`), saat *overlay cutscene* di dalam van Ch.2 (`quest_cutscene_id = "chapter_2"`), serta saat keluar Ch.3 menuju Ch.4 (`cutscene_id = "chapter_3"`).

---

## 3. Pembedahan Mendalam: Teknik Animasi

### A. Animasi Karakter di Ch.2 & Ch.3
1. **Arthur Vance (`player.tscn`, `player.gd`, `player_sprite_frames.tres`):**
   - **`idle_*`:** `idle_down` (4 frame bernapas/berkedip di `4.0 fps`) serta `idle_up`, `idle_left`, `idle_right` (`5.0 fps`), dipilih otomatis oleh `_play_idle_animation()` berdasarkan `last_direction`.
   - **`walk_*`:** `walk_down`, `walk_up`, `walk_left`, `walk_right` (masing-masing 4 frame di `6.0 fps`), diputar oleh `_play_walk_animation()` memprioritaskan sumbu dominan (`abs(dir.x) > abs(dir.y)`).
   - **Animasi Aksi `play_action_scan(0.42)` (`player.gd` baris 198–240):** Dipicu setiap menekan `[E]` pada `Interactable` (`interactable.gd` baris 91–93). Alih-alih mengganti ke clip `scan` yang selalu menghadap depan (agar tidak terjadi kedipan arah hadap), `play_action_scan()` mempertahankan sprite `idle_*` aktif, menjalankan sekuens *squash & stretch* pada `animated_sprite.scale`, dan memunculkan node efek `Line2D` lingkaran + sinar laser holografis (`_spawn_holo_scan_effect()`) searah `last_direction`.
2. **Colin Ward (`npc_colin.tscn`, `npc.gd`, `colin_sprite_frames.tres`):**
   - `colin_sprite_frames.tres` memuat animasi `idle`, `idle_down`, `idle_up`, `idle_left`, `idle_right`, `walk_down/up/left/right` (`4.0 fps`) dari 4 sprite arah (`depan.png`, `belakang.png`, `kiri.png`, `kanan.png`), ditambah satu animasi khusus **`dead`** (`1.0 fps`) yang memakai tekstur **`wafat.png`**.
   - Di `ch2_tactical_van.tscn`, begitu interogasi selesai (`colin_sparrow_met = true`), fungsi `_is_corpse_state()` dan `_face_front()` (`npc.gd` baris 267–274) otomatis mengganti animasi `AnimatedSprite2D` Colin ke `&"dead"` (`wafat.png`) serta mengunci rotasi hadap (`face_target()` langsung `return`) untuk memvisualisasikan Colin yang tewas diracun di lantai van.
3. **NPC Pendukung Lain di Ch.2–Ch.3:** `NPCLucian` (`chapter_2.tscn`, scale `0.12`), `NPCPrescott` (`chapter_2.tscn`, scale `0.24`), `NPCGarrick` (`ch3_undercity.tscn`, scale `0.12`, beralih ke sprite `GarrickCorpse` `wafat.png` scale `0.24` bila rute fosfor dipilih).

### B. Penerapan 5 Prinsip Animasi (Beserta Parameter Tween Aktual)

1. **Squash and Stretch**
   - **Gerak & Berhenti Arthur (`player.gd` baris 126, 137, 242–249):** Saat mulai melangkah, skala melebar sesaat ke `Vector2(1.1, 0.9) * sprite_scale`; saat berhenti mendadak, memantul meninggi ke `Vector2(0.92, 1.08) * sprite_scale`, lalu kembali ke `sprite_scale` dalam `0.12s`.
   - **Aksi Scan (`player.gd` baris 206–208):** `Vector2(1.12, 0.88)` → `Vector2(0.94, 1.07)` → `sprite_scale`.
   - **Prompt Interaksi `[E]` (`interactable.gd` baris 65–68):** Saat pemain memasuki zona objek/bukti Ch.2–Ch.3, keycap `[E]` memipih-tinggi dari `Vector2(0.55, 1.38)` → `Vector2(1.15, 0.86)` (`0.08s`) → `Vector2.ONE` (`0.10s`).
   - **Pemilihan Item Combiner (`item_combiner.gd` baris 291–295):** Ikon di `SlotA`/`SlotB` berdenyut `Vector2(1.22, 0.78)` → `Vector2(0.92, 1.08)` (`0.08s`) → `Vector2.ONE` (`0.10s`).

2. **Anticipation**
   - **Sebelum Scan (`player.gd` baris 206):** Kompresi singkat ke bawah `(1.12, 0.88)` selama `0.06s` memberi ancang-ancang sebelum sinar dan cincin holografis dipancarkan.
   - **Sebelum Hasil Sintesis Muncul (`item_combiner.gd` baris 525–528):** `icon_result` ditarik kecil dulu ke `Vector2(0.25, 0.25)` sebelum melesat ke `Vector2(1.15, 0.88)`.
   - **Sebelum Panel UI Terbuka (`detective_notebook.gd` baris 360 & `item_combiner.gd` baris 142):** Buku Catatan dimulai dari lebar `0.12` (`alpha = 0.0`) dan Item Combiner dari lebar `0.04` (`alpha = 0.0`) sebelum membentang penuh.
   - *(Catatan jujur untuk `dial_lock_ui.gd`)*: Puzzle brankas `Laci 884-B` menggunakan umpan balik visual instan (pergantian warna border cyan `Color(0.0, 0.9, 1.0, 1.0)` pada digit aktif) tanpa animasi tween skala.

3. **Follow Through**
   - **Overshoot Elastis (`Tween.TRANS_BACK` + `Tween.EASE_OUT`):** Diterapkan pada fase akhir kembalinya skala karakter di `player.gd` (`0.10s` & `0.12s`), prompt `[E]` di `interactable.gd` (`0.10s`), pembukaan panel `DetectiveNotebook` (`0.26s`), serta pembukaan panel & ikon hasil `ItemCombiner` (`0.32s` & `0.18s`).
   - **Peluruhan Glitch Memori (`UIManager.gd` baris 58–66):** Setelah pemicu memori di Ch.2/Ch.3, efek shader `glitch_strength` tidak langsung hilang melainkan meluruh halus hingga `0.0` dalam `0.55s` dengan kurva `Tween.TRANS_EXPO`.
   - **Guncangan Kegagalan Sintesis (`item_combiner.gd` baris 490–491):** Jika salah menggabungkan bukti di Ch.2/Ch.3, panel berosilasi horizontal `[-10.0, 10.0, -5.0, 5.0, 0.0]` px (`0.035s` per langkah) sebelum berhenti stabil.

4. **Timing**
   - **Mikro-animasi squash/stretch:** `0.06s`–`0.12s` agar respons terasa sigap tanpa menghambat kontrol.
   - **Guncangan Dialog Dramatis (`dialogue_box.gd` baris 390–398):** `0.04s` per osilasi `±10 px` saat momen klimaks Ch.2 (ketika Colin menyebut `"EDWARD VANCE"` dan saat `[OVERRIDE OTOMATIS // FAILSAFE PROTOKOL GRAVES]`).
   - **Typewriter & Audio Step:** `0.025s` per karakter (`dialogue_box.gd` baris 22, 380) disertai `sfx_text_blip.ogg` tiap 2 karakter (`baris 82`), dan `0.34s` interval langkah kaki `sfx_walk.ogg` (`player.gd` baris 130).
   - **Transisi Panel & Scan:** `0.26s` buka / `0.20s` tutup `DetectiveNotebook`; `0.32s` buka / `0.26s` tutup `ItemCombiner`; `0.42s` durasi gelombang holografis scan (`interactable.gd` baris 93).

5. **Ease In Ease Out**
   - Gerakan **masuk/muncul** (buka `DetectiveNotebook`, buka `ItemCombiner`, pemekaran cincin scan `fx.scale`, munculnya ikon hasil & keycap `[E]`) memakai **`Tween.EASE_OUT`** (`TRANS_BACK`, `TRANS_CUBIC`, `TRANS_QUAD`, `TRANS_EXPO`) — cepat di awal, melambat mulus saat berhenti.
   - Gerakan **keluar/menghilang** (tutup `DetectiveNotebook` `TRANS_CUBIC + EASE_IN`, tutup `ItemCombiner` `TRANS_CUBIC + EASE_IN`, memudarnya transparansi cincin scan `fx.modulate:a` dengan `TRANS_QUAD + EASE_IN`) memakai **`Tween.EASE_IN`** — akselerasi lembut lalu menghilang cepat.

---

## Skrip Narasi Bicara (*Talking Points* ~1–2 Menit per Mata Kuliah)

### 1. Talking Points — Perancangan Narrative Game (±1,5 Menit)
> "Pada Chapter 2 dan Chapter 3, fokus desain naratif kami adalah **pembalikan peran dan dilema moral berbasis dua meter tersembunyi**, yaitu `memory_meter` dan `suspicion_meter`.  
> Di awal Chapter 2 pada `indoor_office.tscn`, Arthur memeriksa Terminal Kuantum dan menemukan algoritma `VANCE-CIPHER_REV3` berlatensi 40 milidetik—yang ternyata identik dengan gaya berpikirnya sendiri. Saat melapor ke Direktur Graves pada node `EVID-202`, pemain sudah langsung dihadapkan pada percabangan pertama: menjawab dingin agar kecurigaan tetap 0, atau mempertanyakan arsitek masa lalu demi `+12` Memory dengan risiko `+20` Suspicion.  
> Klimaksnya terjadi di Van Taktis (`ch2_tactical_van.tscn`) saat Colin Ward mengungkap bahwa Arthur—dengan nama kecil *Thur*—adalah perancang utama Protokol Jayabaya sebelum memorinya dicuci. Sebelum Colin tewas oleh racun pengaman Graves, ia meninggalkan fragmen sandi dan pesan darah ke `SEKTOR 0 // LACI 884-B`.  
> Menariknya, di pintu keluar van terjadi percabangan `CH3_ALIBI` dengan 3 pilihan sikap ke Prescott—tenang, agresif, atau gugup—yang flag-nya langsung terbawa ke Chapter 3 untuk menentukan jumlah dan kecepatan patroli drone di Arsip Sektor 0.  
> Lalu lewat fitur *Item Combiner* `[C]` dengan batas 6 HP, pemain wajib menyelesaikan dua *Core Gate*: menyintesis `EVID-COMB-202` untuk memecahkan kode dial `1-2-0-9-4` di Sektor 0, dan di akhir Chapter 3 menggabungkan kunci ukiran Edward dengan tabung titanium dari konfrontasi Garrick Shaw—di mana menyelamatkan Shaw memberi `+18` Memory namun `+30` Suspicion, sedangkan menembakkan fosfor memangkas kecurigaan `-25`."

### 2. Talking Points — Grafika Komputer (±1,5 Menit)
> "Untuk aspek Grafika Komputer di Chapter 2 dan Chapter 3, seluruh pipeline berjalan pada resolusi virtual `640x360` dengan filter `nearest` agar estetika *Pixel Art Cyberpunk Noir* tetap tajam saat di-*upscale* ke `1280x720`.  
> Pertama, pada **Transformasi Objek**: **Translasi** terlihat paling jelas pada `ScannerDrone` di `ch3_sector0.tscn`, di mana posisinya dihitung setiap frame menggunakan interpolasi linear `patrol_start.lerp(patrol_end, _progress)`. **Rotasi** kami terapkan secara prosedural di `rotating_prop.gd` pada `SecurityRadarHub` sebesar `85°` per detik menggunakan `fmod`, sekaligus menggambar bilah dan busurnya lewat fungsi vektor `_draw()`. **Skalasi** diterapkan dinamis pada kerucut sensor drone (`_sensor_area.scale` berubah `0.85`, `1.0`, hingga `1.25` sesuai tingkat kecurigaan alibi), serta pembesaran cincin scan `Line2D` dari `0.3` ke `1.45`.  
> Kedua, pada **Kamera**: keempat peta di Ch.2 dan Ch.3 menggunakan `Camera2D` ber-`zoom 0.85` dengan mode statis terpusat (`follow = false` di `world.gd`), sehingga posisi `global_position` terkunci di tengah ruangan `(320, 170)` agar pemain bisa memantau jalur patroli drone dan area taktis secara utuh.  
> Ketiga, pada **Pencahayaan, Partikel, dan Shader**: di kantor Graves Ch.2 kami menggabungkan `OfficeNoirModulate` dengan dua `PointLight2D` radial berwarna sian dan amber. Di `ch3_undercity.tscn`, kami memakai dua `CPUParticles2D`, yakni `UndercitySparks` untuk percikan listrik ambient dan `PhosphorAshParticles` yang menyala saat rute fosfor dipilih. Terakhir, dua shader GLSL aktif di kedua chapter ini: `crt_scanline.gdshader` pada cutscene dan `memory_glitch.gdshader` berbasis `hint_screen_texture` yang memicu robekan pita horizontal dan *RGB chromatic aberration* setiap kali memori Arthur tersulut kembali."

### 3. Talking Points — Teknik Animasi (±1,5 Menit)
> "Pada aspek Teknik Animasi di Chapter 2 dan Chapter 3, kami memadukan animasi sprite berbasis `AnimatedSprite2D` dengan animasi prosedural berbasis `Tween` agar interaksi 2D tetap hidup.  
> Untuk **animasi karakter**, Arthur di `player.gd` memiliki empat arah `idle_*` dan `walk_*` 4 frame pada `6 fps`. Saat pemain menekan `E` untuk memindai bukti, `play_action_scan()` tidak memutar animasi yang memaksa karakter menghadap ke depan, melainkan mempertahankan arah hadap *idle* saat ini sambil memicu denyut skala dan laser holografis. Sementara untuk NPC **Colin Ward**, `colin_sprite_frames.tres` menyiapkan 4 pose arah plus satu state khusus `dead` memakai `wafat.png` yang otomatis aktif di lantai van setelah ia diracun.  
> Kelima prinsip animasi bekerja bersamaan di setiap sesi demo:  
> 1. **Squash and Stretch** terjadi saat Arthur mulai melangkah `(1.1, 0.9)`, berhenti `(0.92, 1.08)`, saat scan, serta pada prompt keycap `[E]` dan slot `ItemCombiner`.  
> 2. **Anticipation** terlihat saat Arthur mengompresi tubuhnya `0.06` detik sebelum sinar scan keluar, serta saat ikon hasil sintesis dimulai dari skala `0.25` dan panel UI dimulai dari lebar tipis `0.04`–`0.12`.  
> 3. **Follow Through** dihasilkan menggunakan `Tween.TRANS_BACK` sehingga skala memantul lembut di akhir gerakan, serta peluruhan eksponensial `TRANS_EXPO` pada shader *memory glitch*.  
> 4. **Timing** diatur ketat: `0.06–0.12` detik untuk squash, `0.04` detik per osilasi *shake* saat momen dramatis Colin, `0.025` detik per karakter pada *typewriter* dialog, dan `0.34` detik untuk ritme audio langkah.  
> 5. **Ease In Ease Out** membedakan arah gerak: kemunculan UI dan scan menggunakan `EASE_OUT` agar mendarat halus, sedangkan penutupan panel dan pemudaran alpha menggunakan `EASE_IN`."

---

## Daftar Antisipasi Pertanyaan Dosen Penguji (3 per Mata Kuliah)

### A. Perancangan Narrative Game
1. **Q: Di `chapter_3_dialogue.json`, pilihan alibi `CH3_ALIBI` semuanya memiliki `memory: 0` dan `suspicion: 0`. Apa gunanya cabang itu secara naratif maupun gameplay?**  
   **A:** Cabang `CH3_ALIBI` bekerja lewat *story flags* (`ch3_alibi_calm`, `ch3_alibi_aggressive`, `ch3_alibi_nervous`), bukan angka meter langsung. Di `chapter_3.gd` baris 71–101, flag tersebut mengubah teks monolog dan tingkat keamanan Sektor 0 secara nyata: alibi gugup (`nervous`) mengaktifkan 2 drone berkecepatan `110.0` dengan skala sensor `1.25`, sedangkan alibi tenang (`calm`) hanya mengaktifkan 1 drone lambat (`58.0`, skala `0.85`). Selain itu, dialog Prescott di van (`chapter_2.gd` baris 204–219) ikut berubah sesuai pilihan.

2. **Q: Bagaimana sistem menjamin pemain tidak bisa langsung lompat ke Chapter 3 atau Chapter 4 tanpa memahami koneksi antar-petunjuk cerita?**  
   **A:** Melalui mekanisme **Core Gate** pada `ExitTrigger` (`exit_trigger.gd` baris 50–66) dan `GameManager.replace_evidence()` (`GameManager.gd` baris 306–315). Untuk keluar dari Ch.2 wajib memiliki flag `ch2_core_combined` (`EVID-COMB-202`), dan keluar dari Ch.3 wajib memiliki `ch3_core_combined` (`EVID-COMB-302`). Jika belum, `ExitTrigger` menahan transisi dan memberi pesan kontekstual agar pemain melakukan sintesis di `[C]`. Ditambah lagi, pintu keluar Sektor 0 ke Undercity di `chapter_3.gd` baris 192 terkunci sampai `sektor0_drawer_unlocked` bernilai `true` lewat puzzle `DialLockUI` (`1-2-0-9-4`).

3. **Q: Mengapa di `chapter_3_dialogue.json` opsi menembakkan granat fosfor ke Garrick Shaw tetap memberi `memory +2` dan flag `garrick_shaw_saved`?**  
   **A:** Flag `garrick_shaw_saved` di `chapter_3.tscn` baris 43 berfungsi sebagai *gate flag* bahwa konfrontasi Shaw telah diselesaikan dan `EVID-303` (tabung titanium) sudah diperoleh, sedangkan pembedaan moralnya disimpan di flag terpisah: `garrick_shaw_spared` vs `garrick_shaw_killed` (`chapter_3.gd` baris 247–266). Penambahan `memory +2` kecil di rute bunuh mencerminkan Arthur tetap menemukan kepingan fakta fisik tabung titanium, tetapi kalah jauh dibanding `+18` Memory jika menyelamatkan Shaw dan mendengar sandi *"Gema Nusantara"* darinya.

---

### B. Grafika Komputer
1. **Q: Mengapa di peta Van Taktis, Sektor 0, dan Undercity tidak terlihat node `CanvasModulate` dan `PointLight2D` seperti di Kantor Graves awal Ch.2?**  
   **A:** Pada tiga peta tersebut (`ch2_tactical_van.tscn`, `ch3_sector0.tscn`, `ch3_undercity.tscn`), atmosfer gelap dan kontras ruangan sudah *baked* ke aset peta 2D `MapSprite` agar beban *render pass* tetap ringan, sementara pencahayaan dinamis difokuskan pada `indoor_office.tscn` (`OfficeNoirModulate` + `ExecutiveDeskLight` + `ArchiveTerminalLight`). Di Sektor 0 dan Undercity, fokus visual digantikan oleh elemen grafik dinamis seperti kerucut sensor merah semi-transparan drone (`Color(0.95, 0.16, 0.22, 0.22)`), partikel bercahaya `UndercitySparks` (`z_index = 15`), dan *full-screen shader* `memory_glitch.gdshader`.

2. **Q: Bagaimana `memory_glitch.gdshader` memproses gambar layar secara *real-time* tanpa merusak layout UI di bawahnya?**  
   **A:** Di `UIManager.gd` (`_setup_memory_glitch_overlay`, baris 27–45), shader dipasang pada `ColorRect` penuh layar (`MemoryGlitchOverlay`) dengan `mouse_filter = IGNORE` dan `visible = false` saat tidak aktif. Saat `glitch_strength > 0.001`, fragment shader mengambil tekstur layar via `hint_screen_texture` (`filter_nearest`), memecah koordinat `SCREEN_UV.y` menjadi 26 pita diskrit (`band = floor(uv.y * 26.0)`), menggeser pita acak secara horizontal (`tear`), lalu memisahkan sampel kanal R, G, dan B dengan offset `0.012 * glitch_strength`. Jika `glitch_strength <= 0.001`, shader memanggil `discard` sehingga nol beban fragment saat normal.

3. **Q: Kenapa kamera pada seluruh map Ch.2 dan Ch.3 diset `follow = false` di `world.gd`, bukan mengikuti pemain seperti di gudang Ch.1?**  
   **A:** Karena dimensi logis keempat map Ch.2 & Ch.3 adalah `640x340`, yang dengan viewport virtual `640x360` dan `zoom = 0.85` muat utuh di layar. Dengan mengunci `camera.top_level = true` dan `camera.global_position = size * 0.5` (`Vector2(320, 170)` di `player.gd` baris 60–65), pemain di Sektor 0 bisa langsung melihat pola patroli kedua `ScannerDrone` sekaligus lokasi `Locker884B` dalam satu layar tanpa kamera tergeser atau memotong garis pandang.

---

### C. Teknik Animasi
1. **Q: Mengapa `play_action_scan()` di `player.gd` tidak memutar animasi `scan` yang ada di `player_sprite_frames.tres`?**  
   **A:** Di `player_sprite_frames.tres` (baris 201–253), sprite `scan_0..3` hanya digambar untuk posisi menghadap ke depan. Jika diputar saat pemain memeriksa objek dari kiri, kanan, atau atas, karakter akan mendadak "berbalik ke kamera" selama `0.42s` (*facing flicker*). Oleh karena itu, seperti tertulis di komentar `player.gd` baris 201–202, `play_action_scan()` mempertahankan animasi `idle_*` sesuai `last_direction`, lalu mengekspresikan aksi pindai melalui *Anticipation + Squash & Stretch* tween skala serta efek vektor `Line2D` (`_spawn_holo_scan_effect`) yang mengarah sesuai `last_direction`.

2. **Q: Bagaimana cara kalian menangani animasi pergantian status NPC Colin Ward dari hidup menjadi jenazah di Van Taktis Ch.2?**  
   **A:** Kami memisahkan state fisik ke dalam `colin_sprite_frames.tres` dengan menambahkan animasi bernama `dead` yang mereferensikan tekstur `wafat.png`. Pada `npc.gd` (baris 267–278), method `_is_corpse_state()` mengecek kondisi `npc_id == "colin" and GameManager.has_flag("colin_sparrow_met")`. Begitu flag tersebut aktif setelah dialog interogasi selesai, `_face_front()` memutar animasi `&"dead"` dan `face_target()` langsung `return` agar jenazah Colin tidak berputar menghadap pemain saat didekati lagi untuk mengambil bukti `EVID-204` dan `EVID-205`.

3. **Q: Mengapa kurva `Tween` untuk membuka panel (`ItemCombiner`, `DetectiveNotebook`) berbeda dengan kurva saat menutupnya?**  
   **A:** Untuk menerapkan prinsip **Ease In Ease Out** yang natural secara perseptual: saat membuka panel (`open_notebook`, `open_combiner`), kami memakai `Tween.EASE_OUT` dengan `Tween.TRANS_BACK` agar panel meluncur cepat lalu sedikit memantul (*follow through*) sebelum berhenti nyaman dibaca. Sebaliknya saat menutup (`close_notebook`, `close_combiner`), kami memakai `Tween.EASE_IN` dengan `Tween.TRANS_CUBIC` agar panel mulai melipat perlahan lalu melesat menghilang tanpa terasa lamban menghalangi gameplay.
