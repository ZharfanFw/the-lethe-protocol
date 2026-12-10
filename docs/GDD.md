# GAME DESIGN DOCUMENT (GDD)

**The Lethe Protocol: Concord 2084**  
*Capstone Project Kelompok 5 — Ilmu Komputer FPMIPA UPI (2026)*  
*Dosen Pengampu: Dr. Rasim, M.T.*

| Identitas Dokumen | Keterangan |
| :--- | :--- |
| **Judul Game** | *The Lethe Protocol: Concord 2084* |
| **Genre** | Narrative-Driven Top-Down Detective & Puzzle Adventure — *Pixel Art Cyberpunk Noir Nusantara* |
| **Elemen Permainan** | Eksplorasi TKP 2D, inspeksi objek & pengumpulan penemuan, dialog/interogasi bercabang, sintesis deduksi (*Item Combiner* / Analisis Sintesis), *stealth* patroli drone & *Dial Lock* 5 digit, manajemen arsip (*Detective Notebook*), serta pelacakan meter tersembunyi (*Memory* & *Suspicion*) menuju 5 ending. |
| **Pemain** | Single-player (1 Pemain) |
| **Tim Pengembang** | **Kelompok 5:** Harri Supriadi (2405547), Maula Mirza Ananda (2407087), Muhiban Fadlan Nursaid (2400382), Zahran Zaidan Saputra (2415429), Zharfan Faza Wibawa (2403995) |

---

## 1. Spesifikasi Teknis (*Technical Specs*)

- **Bentuk Teknis:** 2D Pixel Art (Top-Down) dibangun dengan **Godot Engine 4.7.2** (Forward+/OpenGL). Resolusi kanvas dasar `640x360` (16:9), *window override* `1280x720`, *stretch mode* `canvas_items`, serta filter tekstur `nearest` untuk ketajaman pixel art.
- **Kamera & Pandangan:** `Camera2D` top-down dengan zoom default `0.85`. Pada area eksplorasi luas kamera mengikuti pemain dengan batas peta dan *smoothing*; pada ruangan interior sempit (seperti `indoor_office.tscn`) kamera dapat dikunci statis menampilkan seluruh ruangan.
- **Platform & Perangkat:** PC (Linux / Windows), kontrol Keyboard & Mouse.
- **Bahasa & Arsitektur Data:** GDScript pada 16 skrip aktif & 5 *Autoload Singleton* (`AudioManager`, `GameManager`, `SaveManager`, `SettingsManager`, `UIManager`). Data naratif dan investigasi dipisahkan berbasis JSON:
  - Basis data penemuan & resep deduksi: `godot/data/evidence/evidence_database.json` (`20` penemuan mentah, `7` entri `DEDUKSI-*`).
  - Naskah dialog per chapter: `godot/data/dialogues/chapter_1_dialogue.json` s.d. `chapter_5_dialogue.json` (`23` titik pilihan dialog).
  - Penyimpanan progres: 3 slot JSON pada `user://saves/slot_1..3.json`.
- **Pipeline Audio (`AudioManager.gd`):** Format **Ogg Vorbis 44.1 kHz** yang dikompresi (`112 kbps` stereo untuk 4 berkas BGM, `80 kbps` mono untuk 11 berkas SFX termasuk `sfx_text_blip.ogg` untuk efek ketik dialog; total penghematan **66,0%** dari `30.333,0 KB` menjadi `10.314,4 KB`).
- **Pipeline Visual & Cutscene:** 25 slide cutscene (`24` `.jpg` terkompresi `1280x720` Q=85 progresif + `1` `.png` terkuantisasi palet 256 warna `1280x720`; total penghematan **93,5%** dari `54.532.035 B` menjadi `3.535.298 B`), dua shader GLSL (`crt_scanline.gdshader` dan `memory_glitch.gdshader`), pencahayaan dinamis `CanvasModulate` + `PointLight2D`, serta partikel `CPUParticles2D` (*acid rain*, *phosphor ash*, *undercity sparks*).

---

## 2. Alur Permainan (*Game Play*)

Pemain berperan sebagai **Inspektur Arthur Vance**, penyidik elit Unit V-09 dari birokrasi otoriter *The Registry* di Kota Concord tahun 2084. Permainan dimulai dengan kilas balik eksekusi ayahnya (**Edward Vance**), lalu berpindah ke masa kini ketika Arthur terbangun di apartemen dinasnya dengan sakit kepala hebat dan ingatan terfragmentasi.

### 2.1 Ringkasan Kendali (*Controls*)

| Tombol | Fungsi Utama |
| :--- | :--- |
| `W / A / S / D` atau `Panah` | Menggerakkan Arthur secara 4 arah (disertai animasi *Squash & Stretch*) serta navigasi menu & pin *Dial Lock*. |
| `E` | Berinteraksi dengan NPC/objek saat indikator `[E]` muncul; memicu animasi *Scan* holografis tanpa perpindahan *facing* mendadak. |
| `Tab` atau `N` | Membuka/menutup **Detective Notebook** (4 tab: **Penemuan**, **Catatan**, **Profil**, **Peta** berpratinjau foto per map). |
| `C` | Membuka/menutup **Analisis Sintesis (*Item Combiner*)** untuk menggabungkan pasangan penemuan (kapasitas **6 HP**). |
| `Spasi / Enter / Klik` | Mempercepat/melanjutkan dialog dan slide cutscene. |
| `Esc` | Membuka *Pause Menu* (Simpan, Muat, Pengaturan) atau melewati (*skip*) cutscene. |

### 2.2 Alur Bermain dari Pembukaan hingga Ending

1. **Main Menu & Pemilihan Slot (`main_menu.tscn`, `save_select.tscn`):** Pemain memilih `Mulai Investigasi`, `Muat`, `Pengaturan`, atau `Keluar`. Pada `Mulai Investigasi`, pemain memilih salah satu dari 3 slot simpanan (`user://saves/slot_N.json`), lalu menyaksikan **Prologue Cutscene** (`prolog-slide1..4.jpg`).
2. **Prolog (`cutscene_player.tscn`):** Menampilkan malam hujan di rumah kayu Edward Vance yang mengukir aksara Nusantara, serbuan pasukan The Registry di bawah pimpinan Lucian Graves muda, wasiat terakhir Edward sebelum tertembak, dan transisi *glitch* ke Concord 2084 di depan cermin biometrik apartemen Arthur.
3. **Chapter 1 — Kidung yang Hilang & Jejak Sub-Sektor 4:**
   - **Apartemen Arthur (`apartment_vance.tscn`):** Efek *memory glitch* awal aktif. Arthur memeriksa cermin biometrik & kapsul *The Tonic* (memilih meminum atau melewatinya), mengambil Lencana Unit V-09, lalu keluar menuju Sub-Sektor 4.
   - **Kantor & Interogasi (`sub_sector_4.tscn`):** Bersama Detective Miles Prescott, Arthur memutar `EVID-101` (Kaset Analog Miller) dan menginterogasi Tahanan 402 (**Miller**), membuka `EVID-102` (Testimoni Miller) serta nama buronan **Colin**.
   - **Gudang Sub-Sektor 4 (`sub_sector_4_warehouse.tscn`):** Di tengah hujan asam (`AcidRainParticles`) dan patroli `NPCPrescottWarehouse`, Arthur menemukan `EVID-103` (Puntung Kretek Black Clove), `EVID-104` (Coretan Hex Ventilasi `T-CORE`), dan `EVID-105` (Peta Rute Dok & Catatan *Thur*). Pemain harus menyintesis **deduksi inti Ch.1 (`EVID-COMB-102`)** sebelum pintu gerbang ke Chapter 2 terbuka.
4. **Chapter 2 — Dok Whitehall Bawah (`chapter_2.tscn`):**
   - **Kantor Graves Lantai 80 (`indoor_office.tscn`):** Memeriksa proyeksi server `EVID-201` (Log `VANCE-CIPHER_REV3`) dan menerima `EVID-202` (Token Penyerbuan) dari Direktur Lucian Graves.
   - **Van Komando Taktis (`ch2_tactical_van.tscn`):** Arthur berhadapan dengan **Colin Ward ("Sparrow")**. Cutscene kilas balik membongkar proyek penghapusan ingatan massal *Tabula Rasa* dan peran Arthur sebagai Kepala Arsitek Kognitif penanam *Protokol Jayabaya*. Sistem pengaman otomatis menyuntikkan racun saraf hingga Colin tewas (*sprite* jenazah `wafat.png`). Setelah interaksi tersebut, barulah bukti forensik `EVID-204` (Goresan Darah `LACI 884-B`) dan `EVID-205` (Residu Racun Saraf) muncul di sekitar jenazah Colin untuk diperiksa. Sebelum keluar menuju Sektor 0, Arthur menghadapi interogasi alibi dari Prescott (`CH3_ALIBI`) serta wajib menyintesis **deduksi inti Ch.2 (`EVID-COMB-202`)**.
5. **Chapter 3 — Sektor 0 & Undercity (`chapter_3.tscn`):**
   - **Arsip Fisik Sektor 0 (`ch3_sector0.tscn`):** Keamanan patroli `ScannerDrone1` & `ScannerDrone2` bergantung pada hasil alibi di van (tenang = 1 drone lambat, agresif = 2 drone sedang, gugup = 2 drone cepat). Pemain menyelinap ke Laci `884-B`, memecahkan puzzle **`DialLockUI` 5-digit (`1-2-0-9-4`)**, dan membuka cutscene penemuan `EVID-301` (Ukiran Kayu Edward) & `EVID-302` (Kaset Mikro Rekaman Arthur).
   - **Stasiun Maglev Tua Undercity (`ch3_undercity.tscn`):** Baku tembak di tengah abu fosfor (`PhosphorAshParticles` & `UndercitySparks`). Pemain menemukan `EVID-304` (Rokok Kretek Garrick) dan berhadapan dengan Komandan **Garrick Shaw**. Pilihan krusial: meneriakkan ranjau palsu & menyelamatkan Shaw (`memory +18, suspicion +30`), atau menembak fosfor demi penyamaran (`memory +2, suspicion -25`, meninggalkan sprite jenazah Garrick `wafat.png`) untuk memperoleh `EVID-303` (Tabung Titanium *Dead Drop #2*). Pemain wajib menyintesis **deduksi inti Ch.3 (`EVID-COMB-302`)** untuk melanjutkan ke Chapter 4.
6. **Chapter 4 — Lantai 80 Infiltrasi (`chapter_4.tscn`):**
   - **Pengecekan Awal:** Jika `suspicion_meter >= 75`, **Ending 4** langsung terpicu sesaat setelah masuk chapter (*ambush* Prescott & Graves).
   - **Ruang Kerja Graves Malam Badai Petir:** Efek kilatan petir menyala pada `CanvasLayer` terpisah di bawah UI dialog. Arthur mengekstrak `EVID-401` (Berkas *Project Tabula Rasa*), `EVID-402` (Buku Besar Rekening Graves), `EVID-403` (Rekaman Satelit Eksekusi Edward), dan mencetak `EVID-404` (*The Master Override Key*). Pemain harus menyintesis **deduksi inti Ch.4 (`EVID-COMB-401`)** sebelum turun ke fajar pukul 07:00.
7. **Chapter 5 — Fajar 07:00 (`chapter_5.tscn`):**
   - Di lantai operasional Whitehall bernuansa fajar keemasan, Prescott berpatroli di sekitar meja kerja (`CH5_BRIEFING`). Setelah dialog briefing singkat dengan Prescott, Arthur menuju **Terminal Satelit (`EndingTerminal`)** di atas meja kerjanya untuk menentukan resolusi akhir Kota Concord (**Ending 1, 2, 3, atau 5**) secara otomatis sesuai akumulasi variabel `memory_meter` dan `suspicion_meter`.

---

## 3. Sistem Investigasi, Sintesis, & Percabangan Narasi

### 3.1 Detective Notebook (`[Tab]` / `[N]`)

Buku catatan penyidik menampilkan 4 tab terstruktur:
1. **Penemuan:** Daftar seluruh barang bukti fisik, digital, testimoni, dan hasil deduksi (`collected_evidence`) lengkap dengan deskripsi forensik dan petunjuk keterkaitan (`clue_link`) yang dirancang saling terhubung secara tematik tanpa membeberkan resep secara eksplisit.
2. **Catatan:** Berisi kesimpulan `DEDUKSI-*` yang telah berhasil disintesis beserta catatan kasus (`note_id`) yang terbuka sepanjang dialog.
3. **Profil:** Dossier tokoh kunci (`miller`, `prescott`, `lucian`, `colin`, `garrick`).
4. **Peta:** Menampilkan daftar lokasi investigasi yang telah dibuka (Apartemen Arthur, Sub-Sektor 4, Gudang, Kantor Whitehall Lt. 80, Dok Whitehall Bawah, Arsip Sektor 0, Stasiun Undercity) dalam daftar teks bersih tanpa ikon baris kiri dan langsung mempratinjau foto map tiap lokasi di panel kanan (`apartment_vance.png`, `subsector4_office.png`, `subsector4_warehouse.png`, `indoor_office.png`, `ch2_tactical_van.png`, `ch3_sector0.png`, `ch3_undercity.png`).

### 3.2 Analisis Sintesis / Item Combiner (`[C]`)

- Pemain memilih 2 item pada daftar tab Penemuan untuk dimasukkan ke **Slot A** dan **Slot B**, lalu menekan tombol gabung.
- **Ketahanan Integritas Analisis (`6 HP`):** Kapasitas bar integritas adalah `60 poin` (`6 bar` visual di HUD combiner). Setiap percobaan penggabungan yang keliru mengurangi **`10 poin` (`1 HP`)**. Jika HP mencapai `0`, investigasi gagal (*Game Over* / reset skenario).
- **Aturan Gerbang Chapter (*Core Gate Opsi A*):** Setiap chapter memiliki **1 kombinasi inti wajib** (`ch1_core_combined`, `ch2_core_combined`, `ch3_core_combined`, `ch4_evidence_combined`) yang memblokir pintu keluar area dengan pesan pengingat jika belum disintesis, sementara kombinasi opsional memberi tambahan memori penting untuk membuka ending memori tinggi (`>= 70%`).

| ID Deduksi | Pasangan Item (Slot A + Slot B) | Hasil Sintesis | Bonus Memori | Sifat Gerbang |
| :--- | :--- | :--- | :---: | :--- |
| `DEDUKSI-101` | `EVID-102` + `EVID-104` | `EVID-COMB-102` — Dekripsi Identitas Sparrow | `+4%` | **Inti Ch.1 (`ch1_core_combined`)** |
| `DEDUKSI-102` | `EVID-103` + `EVID-105` | `EVID-COMB-101` — Rute Selundupan Colin | `+14%` | Opsional Ch.1 |
| `DEDUKSI-201` | `EVID-COMB-102` + `EVID-201` | `EVID-COMB-201` — Protokol Jayabaya Rancangan Arthur | `+18%` | Opsional Ch.2 |
| `DEDUKSI-202` | `EVID-203` + `EVID-204` | `EVID-COMB-202` — Brankas Rahasia Sektor 0 (`1-2-0-9-4`) | `+3%` | **Inti Ch.2 (`ch2_core_combined`)** |
| `DEDUKSI-301` | `EVID-301` + `EVID-302` | `EVID-COMB-301` — Kunci Enkripsi Ukiran Edward | `+4%` | Bahan inti Ch.3 |
| `DEDUKSI-302` | `EVID-COMB-301` + `EVID-303` | `EVID-COMB-302` — Blueprint Master Override Key | `+5%` | **Inti Ch.3 (`ch3_core_combined`)** |
| `DEDUKSI-401` | `EVID-402` + `EVID-403` | `EVID-COMB-401` — Motif Tirani The Registry | `+5%` | **Inti Ch.4 (`ch4_evidence_combined`)** |

*Total potensi bonus memori murni dari seluruh 7 sintesis adalah **+53%**.*

### 3.3 Pilihan Moral Utama & Dampak Variabel

| Chapter | Titik Keputusan | Opsi Pro-Kebenaran / Empati | Opsi Pro-Biro / Dingin |
| :--- | :--- | :--- | :--- |
| **Ch.1** | `CH1_TONIC` (Kapsul *The Tonic*) | Biarkan kapsul di meja (`mem +10`, `susp +10`) | Telan *The Tonic* (`mem +0`, `susp -10`) |
| **Ch.1** | `EVID-102` (Interogasi Miller) | Tanya asal pelat timbal (`mem +10`, `susp +10`) | Ancam unit lobotomi (`mem +0`, `susp -15`) |
| **Ch.1** | `EVID-105` (Catatan *Thur* gudang) | Simpan di saku mantel (`mem +10`, `susp +15`) | Serahkan ke Prescott (`mem +0`, `susp -15`) |
| **Ch.2** | `EVID-202` (Laporan ke Graves) | Pertanyakan celah arsitek (`mem +12`, `susp +20`) | Kambinghitamkan teknisi (`mem +0`, `susp +0`) |
| **Ch.3** | `CH3_ALIBI` (Alibi kematian Colin) | Jawab gugup (`ch3_alibi_nervous`: 2 drone cepat) | Tenang (`ch3_alibi_calm`: 1 drone lambat) / Tegas (`ch3_alibi_aggressive`: 2 drone sedang) |
| **Ch.3** | `EVID-303` (Konfrontasi Garrick Shaw) | Ranjau palsu & sandi `12094` (`mem +18`, `susp +30`) | Tembak fosfor (`mem +2`, `susp -25`, Shaw wafat) |
| **Ch.5** | `CH5_BRIEFING` (Percakapan fajar Prescott) | Singgung *The Tonic* (`mem +5`, `susp +10`) | Pura-pura patuh (`mem +0`, `susp -5`) |

*(Selain pilihan dialog di atas, interaksi insidental pada Ch.2 memberi `mem +3`, Ch.3 memberi `mem +2`, dan Ch.4 memberi `mem +5`.)*

### 3.4 Matriks 5 Cabang Ending (`GameManager.determine_automatic_ending()`)

Evaluasi dijalankan berurutan sesuai prioritas logika pada `GameManager.gd`:

| Ending | Judul | Syarat Kondisi Kode Aktual | Dampak Naratif |
| :---: | :--- | :--- | :--- |
| **Ending 4** | *Dihapus & Direkondisi Permanen* | `suspicion >= 75` | Disergap Prescott & Graves saat infiltrasi Ch.4 (atau di terminal Ch.5); memori Arthur dihapus permanen di Sektor 0. |
| **Ending 5** | *Alat yang Patuh* | `suspicion < 75` dan `memory < 50` | Arthur menganggap kunci sebagai virus teroris dan menyerahkannya kepada Graves demi medali & *The Tonic* emas. |
| **Ending 2** | *Kesepian Sang Pemimpin Bayangan* | `suspicion < 40` dan `memory >= 70` | Akses bersih memungkinkan peretasan senyap Dewan Direksi; Arthur mereformasi Concord dari balik bayang-bayang tanpa pertumpahan darah. |
| **Ending 1** | *Pengorbanan yang Membakar Kota* | `40 <= suspicion < 75` dan `memory >= 70` | Arthur memancarkan seluruh bukti pembantaian & kidung Nusantara ke layar publik; warga bangkit memberontak dan kota terbakar dalam perang saudara. |
| **Ending 3** | *Membunuh Ayah untuk Kedua Kalinya* | `suspicion < 75` dan `50 <= memory < 70` | Ingatan pulih sebagian membuat Arthur takut akan kehancuran kota; ia menginjak hancur *Master Override Key* dan memikul rasa bersalah sendirian tanpa *The Tonic*. |

---

## 4. Penyesuaian Kosakata & Pembaruan Final

- Istilah medis/hukum disederhanakan agar akrab di telinga pemain: *ampul* diubah menjadi **kapsul**, *tanah ulayat* diseragamkan menjadi **tanah adat**, *neurotoksin* dipadankan menjadi **racun saraf**, *failsafe* dipadankan menjadi **pengaman otomatis**, dan konsep *Tabula Rasa* diberi penjelasan konteks saat pertama kali muncul pada percakapan Chapter 1.
- Tab investigasi diselaraskan menjadi **Penemuan** (sejajar dengan konvensi gim detektif klasik), didukung UI judul ending yang sudah terpusat dua baris agar tidak terpotong di viewport `640x360`, serta pemosisian `EndingTerminal` langsung di meja kerja kantor pada Chapter 5.
