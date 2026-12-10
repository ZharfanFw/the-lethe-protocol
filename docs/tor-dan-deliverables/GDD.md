# GAME DESIGN DOCUMENT (GDD)

**The Lethe Protocol: Concord 2084**  
*Capstone Project Kelompok 5 — Ilmu Komputer FPMIPA UPI (2026)*  
*Dosen Pengampu: Dr. Rasim, M.T.*

| Identitas | Keterangan |
| :--- | :--- |
| **Game Name** | *The Lethe Protocol: Concord 2084* |
| **Genre** | Narrative-Driven Top-Down Detective & Puzzle Adventure — *Pixel Art Cyberpunk Noir Nusantara* |
| **Game Elements** | Eksplorasi TKP 2D, inspeksi objek & pengumpulan penemuan (`[E]`), dialog/interogasi bercabang, sintesis deduksi (*Analisis Sintesis / Item Combiner* `[C]` berkapasitas 6 HP), *stealth* patroli drone & *Dial Lock* 5 digit (`1-2-0-9-4`), arsip *Detective Notebook* (`[Tab]`), serta pelacakan meter tersembunyi (*Memory* & *Suspicion*) menuju 5 cabang ending. |
| **Player** | Single-player (1 Pemain) — Kelompok 5: Harri Supriadi (2405547), Maula Mirza Ananda (2407087), Muhiban Fadlan Nursaid (2400382), Zahran Zaidan Saputra (2415429), Zharfan Faza Wibawa (2403995) |

---

## TECHNICAL SPECS

- **Technical Form:** 2D Pixel Art (Flat Top-Down) menggunakan **Godot Engine 4.7.2** (Forward+/OpenGL). Resolusi kanvas dasar 16:9 `640x360` (*window override* `1280x720`), *stretch mode* `canvas_items`, serta filter tekstur `nearest` untuk menjaga ketajaman piksel.
- **View:** Kamera 2D Top-Down (`Camera2D` zoom `0.85`). Pada area eksplorasi luas kamera mengikuti pemain dengan batas peta dan *smoothing*; pada ruang interior sempit (seperti `indoor_office.tscn`) kamera disetel statis menampilkan seluruh ruangan.
- **Platform:** PC (Linux / Windows).
- **Language:** GDScript (Godot 4) untuk logika gameplay, UI, dan 5 *Autoload Singleton* (`AudioManager`, `GameManager`, `SaveManager`, `SettingsManager`, `UIManager`); JSON untuk basis data bukti (`evidence_database.json`), naskah dialog (`chapter_1..5_dialogue.json`), serta 3 slot simpanan (`user://saves/slot_1..3.json`).
- **Device:** PC (Keyboard & Mouse).

---

## GAME PLAY

Anda berperan sebagai **Inspektur Arthur Vance**, penyidik elit Unit V-09 dari birokrasi otoriter *The Registry* di Kota Concord tahun 2084. Permainan dimulai dari kilas balik pembunuhan ayahnya (**Edward Vance**) saat mempertahankan ukiran aksara Nusantara, lalu berpindah ke masa kini ketika Arthur terbangun di apartemen kapsul dinasnya dengan kepala berdenyut dan ingatan terfragmentasi. Sebelum melangkah keluar, Anda memeriksa cermin biometrik (*The Tonic*) dan menyematkan Lencana Unit V-09. Di tengah guyuran hujan asam Sub-Sektor 4, Anda langsung berhadapan dengan rekan pengawas **Detective Miles Prescott** dan tahanan buruh **Miller** yang menyelundupkan kaset lagu tidur Nusantara ilegal.

Selama investigasi berlangsung, Anda menggerakkan Arthur dengan **WASD**, mendekati objek atau saksi hingga keycap biru `[E]` muncul untuk memindai tanpa mengubah arah hadap sprite, lalu memilih respons dialog yang menggeser dua meter tersembunyi: **Memory** dan **Suspicion**. Setiap temuan otomatis masuk ke **Detective Notebook (`[Tab]`)** yang berisi 4 tab (**Penemuan**, **Catatan**, **Profil**, **Peta** berpratinjau foto tiap lokasi) serta **Analisis Sintesis (`[C]`)** berkapasitas **6 HP**. Anda harus merangkai pasangan penemuan yang saling berkaitan secara tematik—membuka deduksi baru, memecahkan sandi brankas Sektor 0 (`1-2-0-9-4`) sambil menghindari drone patroli, hingga menentukan nasib jutaan warga Concord di **Terminal Satelit (`EndingTerminal`)** pukul 07:00.

### Game Play Outline

- **Opening the Game Application:** Pemain disambut layar judul *Main Menu* (`main_menu.tscn`) bergaya Cyberpunk Noir dengan alunan `bgm_main_menu.ogg`.
- **Game Options:** Menu menyediakan `Mulai Investigasi`, `Muat` (3 slot simpanan), `Pengaturan` (`SettingsMenu`: volume Master/BGM/SFX & mode Fullscreen), dan `Keluar`.
- **Story Synopsis:** Di Kota Concord 2084, rezim *The Registry* memadamkan ingatan masa lalu warga lewat suplemen *The Tonic* dan *Project Tabula Rasa*. Saat menyelidiki kaset analog terlarang dan jaringan peretas **Sparrow** (Colin Ward), Arthur perlahan mengingat bahwa dirinyalah Kepala Arsitek Kognitif yang dulu menanam pintu belakang *Protokol Jayabaya* menggunakan aksara mendiang ayahnya.
- **Modes:** *Single-player Story Investigation Mode* (Prolog + 5 Chapter progresif dengan *autosave* per pergantian chapter dan *manual save* melalui *Pause Menu* `[Esc]`).
- **Game Elements:** Eksplorasi peta 2D top-down, dialog bercabang (`23` titik pilihan), sintesis penemuan (`7` resep deduksi), *stealth* patroli `ScannerDrone`, puzzle `DialLockUI` 5 digit, serta evaluasi 5 ending otomatis.
- **Game Levels:**
  1. **Prolog (`cutscene_player.tscn`):** 4 slide pembuka kisah Edward Vance & Concord 2084 (`bgm_chapter1_2.ogg`).
  2. **Chapter 1 — Apartemen Arthur, Pos & Gudang Sub-Sektor 4:** Memutar kaset Miller (`EVID-101`), interogasi (`EVID-102`), menyisir gudang hujan asam bersama patroli `NPCPrescottWarehouse` (`EVID-103..105`), wajib sintesis inti `EVID-COMB-102`. (`bgm_chapter1_2.ogg` di apartemen → `bgm_investigation.ogg` mulai Sub-Sektor 4).
  3. **Chapter 2 — Kantor Graves Lt. 80 & Van Taktis Dok Bawah:** Memeriksa `VANCE-CIPHER_REV3` (`EVID-201`), menerima Token (`EVID-202`), interogasi Colin Ward (`EVID-203`) hingga Colin tewas diracun (`wafat.png`) lalu memeriksa sprite bukti baru `EVID-204` & `EVID-205` di lantai, alibi Prescott, wajib sintesis inti `EVID-COMB-202`.
  4. **Chapter 3 — Arsip Sektor 0 & Stasiun Maglev Undercity:** Menghindari `ScannerDrone1/2` (kecepatan sesuai alibi Ch.2), membuka Laci 884-B dengan `DialLockUI` (`1-2-0-9-4`) untuk `EVID-301` & `EVID-302`, lalu menghadapi Komandan Garrick Shaw di Undercity (`EVID-303..304`), wajib sintesis inti `EVID-COMB-302`.
  5. **Chapter 4 — Infiltrasi Menara Lt. 80:** Pengecekan awal ambush Ending 4 (`suspicion >= 75`); jika lolos, mengekstrak `EVID-401..404` di tengah badai petir (`bgm_tension.ogg`), wajib sintesis inti `EVID-COMB-401`.
  6. **Chapter 5 — Fajar 07:00:** Briefing fajar bersama Prescott (`CH5_BRIEFING`) dan eksekusi pilihan akhir di `EndingTerminal` pada meja kerja untuk memicu Ending 1, 2, 3, atau 5 (`bgm_ending.ogg`).
- **Player's Controls:** `W/A/S/D` (gerak 4 arah, tanpa tombol panah), `E` (interaksi & scan), `Tab`/`N` (Detective Notebook), `C` (Analisis Sintesis), `Spasi`/`Enter`/`Klik` (lanjut dialog/cutscene), `Esc` (Pause Menu / skip cutscene).
- **Winning:** Berhasil menuntaskan seluruh investigasi Ch.1–Ch.5 hingga mengaktifkan `EndingTerminal` dan mencapai salah satu akhir cerita (**Ending 1: Anarki**, **Ending 2: Reformasi Senyap [Best Ending]**, **Ending 3: Tragis**, atau **Ending 5: Pion Patuh**).
- **Losing:**
  - *Tactical/Forensic Failure:* Salah menggabungkan bukti di *Analisis Sintesis* hingga `6 HP` (`60` poin) habis (`0 HP`) → muncul layar **GAME OVER** dengan opsi **TRY AGAIN** (mengulang awal chapter tanpa cutscene) atau **GO TO MAIN MENU**.
  - *Narrative Capture (Ending 4):* Akumulasi `suspicion >= 75` memicu penyergapan oleh Graves & Prescott di Chapter 4/5 (*Game Over* naratif: memori Arthur dihapus permanen).
- **End:** Menampilkan cutscene ending 2 slide diikuti `EndingScreen` (`ending_screen.tscn`) berisi ringkasan resolusi, statistik akhir (`MEMORI %`, `KECURIGAAN %`, jumlah `BUKTI`), dan tombol `KEMBALI KE MENU`.
- **Why is all this fun?:** Pemain tidak sekadar membaca cerita linier; setiap percakapan memiliki konsekuensi psikologis nyata, bukti forensik harus dirangkai sendiri dengan batas risiko 6 HP, dan kombinasi pilihan moral membuka 5 akhir cerita yang kontras.

### Key Features

1. **Analisis Sintesis 6 HP & *Core Gate*:** Sistem gabung bukti anti-*brute-force* dengan penalti `-10` poin per kesalahan dan gerbang deduksi wajib di tiap chapter.
2. **Dual Hidden Meters (*Memory* & *Suspicion*):** Menentukan tingkat keamanan patroli drone di Sektor 0 hingga memicu salah satu dari **5 Ending** otomatis.
3. **Visual Cyberpunk Noir & Shader GLSL:** Filter pixel *nearest*, shader `crt_scanline.gdshader`, `memory_glitch.gdshader`, pencahayaan `CanvasModulate` + `PointLight2D`, dan partikel `CPUParticles2D`.
4. **Audio Terkompresi & Dinamis (`AudioManager.gd`):** 5 BGM Ogg Vorbis (termasuk transisi khusus Prolog/Apartemen ke Investigasi Sub-Sektor 4) dan 12 SFX (`sfx_walk.ogg`, `sfx_text_blip.ogg`, `sfx_scan.ogg`, dll.).

---

## DESIGN DOCUMENT

### Design Guidelines

- Mempertahankan gaya visual **2D Pixel Art** resolusi dasar `640x360` dengan filter `nearest` agar seluruh sprite, peta, dan UI tetap tajam.
- Memisahkan seluruh data naratif (dialog & bukti) ke berkas JSON agar modular tanpa mencampurkan teks cerita ke skrip inti.
- Mencegah *spoiler* langsung pada deskripsi item dan menjaga keterbacaan kosakata lokal (*kapsul*, *tanah adat*, *racun saraf*, *pengaman otomatis*).
- Menjaga performa dan ukuran distribusi melalui kompresi aset multimedia (`-93,5%` pada 25 slide cutscene dan efisiensi Ogg Vorbis pada audio).

### Game Design Definitions

- **Syarat Menang (*Win Condition*):** Menyelesaikan seluruh *Core Gate* (`ch1_core_combined`, `ch2_core_combined`, `ch3_core_combined`, `ch4_evidence_combined`), mencapai Chapter 5, dan memicu `EndingTerminal` untuk memperoleh Ending 1, 2, 3, atau 5.
- **Syarat Kalah (*Lose Condition*):**
  1. Integritas *Analisis Sintesis* mencapai `0 HP` (memunculkan panel *Game Over* dengan pilihan `TRY AGAIN` ke awal chapter tanpa cutscene atau `GO TO MAIN MENU`).
  2. Nilai `suspicion_meter >= 75` saat memasuki Chapter 4 (atau di Chapter 5) yang langsung memicu **Ending 4**.
- **Transisi Level:** Dikelola oleh `ExitTrigger` (`exit_trigger.gd`) yang memeriksa kelengkapan `required_flags` (termasuk flag deduksi inti `*_core_combined`), memutar `sfx_door.ogg`, melakukan *autosave* via `SaveManager`, lalu memanggil `GameManager.advance_to_chapter()`.

### Game Flowchart

Alur lengkap sistem gim mulai dari Menu hingga Game Over / Ending:

1. **Menu (`[1]`)** → `MainMenu` (`Mulai Investigasi` / `Muat` / `Pengaturan` / `Keluar`) → `SaveSelect` (Slot 1–3).
2. **Synopsis (`[2]`)** → `CutscenePlayer` memutar Prolog (4 slide, `bgm_chapter1_2.ogg`) → masuk Chapter 1.
3. **Game Play & Player Control (`[3]`)** → Pemain bergerak dengan `WASD` (`sfx_walk.ogg`), memindai objek/NPC `[E]` (`play_action_scan` + `sfx_scan.ogg`), memilih cabang dialog (`DialogueBox` + `sfx_text_blip.ogg`), membuka `DetectiveNotebook` `[Tab]` (4 tab: `Penemuan`, `Catatan`, `Profil`, `Peta` foto per lokasi), dan menyintesis bukti di `ItemCombiner` `[C]` (`6 HP`).
4. **Level Transition (`[4]`)** → `ExitTrigger` memvalidasi *Core Gate* (`ch1..ch4_core_combined`) → `SaveManager` autosave → Chapter berikutnya (Ch.1–5).
5. **Game Over — Winning & Losing (`[5]`)**:
   - Jika `ItemCombiner` HP `<= 0` → Panel **GAME OVER** (`TRY AGAIN` ke awal chapter tanpa cutscene / `GO TO MAIN MENU`).
   - Jika `suspicion >= 75` di Ch.4/Ch.5 → **Ending 4** (Ambush).
   - Di `EndingTerminal` Ch.5 → Evaluasi `GameManager.determine_automatic_ending()`: `memory < 50` (**Ending 5**), `memory >= 70 & suspicion < 40` (**Ending 2**), `memory >= 70 & 40 <= suspicion < 75` (**Ending 1**), `50 <= memory < 70` (**Ending 3**).

---

### Player Definition

Pemain mengendalikan **Inspektur Arthur Vance** (`player.gd`, `CharacterBody2D`) yang bergerak bebas 4 arah dengan kecepatan `120.0 px/s` dan berinteraksi terhadap lingkungan melalui pemindai biometrik & arsip forensik.

#### Player Definitions
- **Health (Integritas Analisis):** `60` poin (**6 HP**, direpresentasikan sebagai 6 bar di `ItemCombiner`). Tidak berkurang saat eksplorasi fisik, tetapi berkurang `-10` poin (`1 HP`) setiap kali gagal menggabungkan dua bukti di `[C]`.
- **Weapons / Tools:** Lencana Unit V-09 (`lencana`), Pemindai Biometrik (`play_action_scan` saat `[E]`), *Detective Notebook* (`[Tab]`), dan *Analisis Sintesis* (`[C]`).
- **Actions:** Berjalan 4 arah (`WASD`), memindai/berbicara (`[E]`), membuka catatan (`[Tab]`/`[N]`), mensintesis bukti (`[C]`), dan memasukkan kode *Dial Lock* 5 digit.

#### Player Properties

| Properti | Nilai / Rentang | Umpan Balik (*Feedback*) saat Berubah |
| :--- | :---: | :--- |
| **`memory_meter`** | `0 – 100%` | Memancarkan sinyal `memory_flashback`, memicu efek shader `memory_glitch.gdshader` + suara/kilatan layar, dan menentukan akses Ending 1/2/3/5. |
| **`suspicion_meter`** | `0 – 100%` | Mengubah dialog & sikap Prescott/Graves, menentukan jumlah & kecepatan `ScannerDrone` di Sektor 0, dan memicu **Ending 4** jika `>= 75`. |
| **`current_hp` (Combiner)** | `0 – 60` (`6 HP`) | Mengurangi 1 bar integritas, memutar `sfx_combine_fail.ogg`, menggetarkan panel combiner, dan memunculkan UI **GAME OVER** saat mencapai `0`. |
| **`collected_evidence`** | Array ID Bukti | Memutar `sfx_evidence_get.ogg`, memperbarui tab `Penemuan` di `[Tab]` serta daftar item di `[C]`. |

#### Player Rewards (Pick-ups & Deduksi)

- **Barang Bukti (`EVID-001` s.d. `EVID-404`):** Diperoleh lewat interaksi `[E]`; sebagian memberi bonus memori langsung dan membuka entri baru di tab `Penemuan`.
- **Hasil Sintesis (`EVID-COMB-101` s.d. `401`):** Menggabungkan dua bukti valid memutar `sfx_combine_success.ogg`, menampilkan animasi ikon memantul (*Follow-Through*), membuka catatan `DEDUKSI-*` (+`3%` hingga `+18%` *Memory*), serta membuka gerbang *Core Gate* tiap chapter.
- **Catatan & Profil (`note_id`, `profile_id`, `map_id`):** Terbuka otomatis saat membahas topik penting, menemui karakter, atau memasuki peta baru untuk melengkapi 4 tab *Detective Notebook*.

---

### User Interface (UI)

Antarmuka dirancang dengan palet **Cyberpunk Noir** (`#00f0ff` sian di atas panel biru gelap `#0a1e2e`) agar kontras dan tetap terbaca jelas pada kanvas dasar `640x360` (*window override* `1280x720`):

| Kontrol Fisik | Aksi di Game | Keterangan Desain UI |
| :--- | :--- | :--- |
| `W / A / S / D` | Gerak 4 arah | Terpisah murni dari tombol panah agar navigasi UI/menu tidak bentrok dengan gerak karakter. |
| `E` | Interaksi & Scan | Ditandai indikator keycap biru `[E]` di atas objek/NPC aktif. |
| `Tab` / `N` | *Detective Notebook* | Panel buku 2 halaman dengan 4 tab (`Penemuan`, `Catatan`, `Profil`, `Peta` berfoto lokasi). |
| `C` | *Analisis Sintesis* | Panel 2 kolom (*Daftar Penemuan* & *Slot A/B + 6 HP Bar*) + overlay *Game Over* (`Try Again` / `Main Menu`). |
| `Spasi / Enter / Klik` | Lanjut Dialog & Pilih | Mempercepat efek ketik (*typewriter*) atau memilih opsi dialog (`1–4` / klik). |
| `Esc` | *Pause Menu* / Tutup UI | Membuka menu jeda (*Lanjutkan*, *Pengaturan*, *Simpan*, *Menu Utama*, *Keluar*) atau menutup panel aktif. |

### Tangkapan Layar (*Gameplay & UI Screenshots*)

![Main Menu](screenshots/01_main_menu.png)
![Gameplay Chapter 1 — Sub-Sektor 4](screenshots/02_gameplay_ch1.png)
![Detective Notebook — Tab Peta](screenshots/03_detective_notebook.png)
![Analisis Sintesis / Item Combiner (6 HP)](screenshots/04_item_combiner.png)
![Ending Screen](screenshots/05_ending_screen.png)
