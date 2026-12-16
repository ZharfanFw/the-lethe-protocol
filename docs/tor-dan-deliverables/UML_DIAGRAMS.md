# DOKUMENTASI PERMODELAN SISTEM (UML)
## *THE LETHE PROTOCOL: CONCORD 2084*

---

**Disusun untuk Memenuhi Luaran Dokumen Teknis Capstone Project**  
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
  - 1.1 Tujuan Pemodelan Sistem
  - 1.2 Aktor dan Komponen Utama Sistem
- **BAB II USE CASE DIAGRAM**
  - 2.1 Diagram Use Case Sistem
  - 2.2 Spesifikasi Use Case
- **BAB III ACTIVITY DIAGRAM**
  - 3.1 Aktivitas Investigasi, Analisis Sintesis, dan Gerbang Chapter
  - 3.2 Aktivitas Progresi Lengkap dan Resolusi 5 Ending
- **BAB IV SEQUENCE DIAGRAM**
  - 4.1 Sekuens Interaksi Objek, Efek Glitch Memori, dan Auto-Save Transisi
- **BAB V PENUTUP**
- **DAFTAR REFERENSI**

---

## BAB I
## PENDAHULUAN

### 1.1 Tujuan Pemodelan Sistem
Dokumen ini memodelkan kebutuhan fungsional, alur aktivitas pengguna, serta interaksi antar-objek pada gim detektif naratif 2D *The Lethe Protocol: Concord 2084* yang dikembangkan menggunakan Godot Engine 4.7.2. Permodelan disusun menggunakan tiga jenis diagram *Unified Modeling Language* (UML) sederhana, yaitu *Use Case Diagram*, *Activity Diagram*, dan *Sequence Diagram*, agar keterkaitan antara mekanik permainan dan arsitektur skrip dapat ditelusuri secara sistematis.

### 1.2 Aktor dan Komponen Utama Sistem
1. **Aktor Utama — Pemain (Inspektur Arthur Vance):** Menggerakkan karakter, memeriksa barang bukti, memilih opsi dialog moral, mengelola catatan detektif, menggabungkan bukti, serta menentukan alur menuju salah satu dari 5 akhir cerita.
2. **Aktor Sekunder — Sistem Penyimpanan Lokal JSON (`user://saves/slot_N.json`):** Bertindak sebagai entitas persistensi eksternal untuk menyimpan dan memuat progres pada 3 slot permainan.
3. **Komponen Skrip Utama:** `GameManager`, `SaveManager`, `UIManager`, `AudioManager`, `DetectiveNotebook`, `ItemCombiner`, `DialLockUI`, `ExitTrigger`, dan `EndingTerminal`.

---

## BAB II
## USE CASE DIAGRAM

### 2.1 Diagram Use Case Sistem
**Gambar 2.1** menggambarkan sembilan fungsionalitas utama (*Use Case*) yang dapat diakses oleh Pemain di dalam batas sistem gim beserta relasi keterkaitannya (*include* dan *extend*) serta hubungannya dengan Sistem Penyimpanan Lokal JSON.

```mermaid
flowchart LR
    P(["Pemain (Arthur Vance)"])
    FS(["Sistem Penyimpanan Lokal JSON"])

    subgraph SYS["Sistem Gim: The Lethe Protocol: Concord 2084"]
        UC1(["UC-01 Kelola Sesi & 3 Slot Simpanan"])
        UC2(["UC-02 Putar / Lewati Cutscene Narasi"])
        UC3(["UC-03 Eksplorasi Peta 2D & Interaksi [E]"])
        UC4(["UC-04 Dialog Bercabang & Pilihan Moral"])
        UC5(["UC-05 Kelola Detective Notebook [Tab]"])
        UC6(["UC-06 Analisis Sintesis Penemuan [C]"])
        UC7(["UC-07 Hindari ScannerDrone & Buka DialLockUI"])
        UC8(["UC-08 Validasi Gerbang Chapter ExitTrigger"])
        UC9(["UC-09 Resolusi 5 Cabang Ending Otomatis"])
    end

    P --> UC1
    P --> UC2
    P --> UC3
    P --> UC4
    P --> UC5
    P --> UC6
    P --> UC7
    P --> UC8
    P --> UC9

    UC1 --- FS
    UC8 -.->|"include"| UC6
    UC4 -.->|"extend"| UC2
    UC9 -.->|"include"| UC1
```
*Gambar 2.1 Use Case Diagram Sistem The Lethe Protocol: Concord 2084*

### 2.2 Spesifikasi Use Case
Rincian deskripsi aktor dan komponen skrip untuk setiap *Use Case* pada Gambar 2.1 disajikan dalam **Tabel 2.1**.

| Kode | Nama Use Case | Aktor | Deskripsi & Komponen Kode Terkait |
| :--- | :--- | :--- | :--- |
| **UC-01** | Kelola Sesi & Slot Simpanan | Pemain, Sistem Penyimpanan | Memulai investigasi baru, memilih slot 1–3, menyimpan manual via `PauseMenu`, atau auto-save tiap pergantian chapter (`save_select.gd`, `SaveManager.gd`). |
| **UC-02** | Putar / Lewati Cutscene | Pemain | Menyaksikan rangkaian slide bergambar (Prolog 4 slide, Ch.1–5, Ending 1–5) beserta overlay `DialogueBox` atau melewatinya dengan `[Esc]` (`cutscene_player.gd`). |
| **UC-03** | Eksplorasi & Interaksi `[E]` | Pemain | Menggerakkan Arthur 4 arah (`player.gd`), memicu animasi `play_action_scan()`, memungut penemuan ke `collected_evidence`, dan berpindah sub-peta (`map_door.gd`). |
| **UC-04** | Dialog Bercabang & Pilihan Moral | Pemain | Berdialog dengan NPC (`miller`, `prescott`, `lucian`, `colin`, `garrick`) dan memilih opsi moral yang mengubah `memory_meter`, `suspicion_meter`, dan `story_flags` (`dialogue_box.gd`). |
| **UC-05** | Kelola Detective Notebook `[Tab]` | Pemain | Membuka 4 tab: `Penemuan`, `Catatan` (`DEDUKSI-*` & `note_id`), `Profil`, dan `Peta` berpratinjau foto per lokasi (`detective_notebook.gd`). |
| **UC-06** | Analisis Sintesis `[C]` | Pemain | Memadukan 2 item pada Slot A & Slot B (`item_combiner.gd`) berkapasitas 6 HP (`60` poin, penalti `-10`). Resep valid menghasilkan `EVID-COMB-*` dan bonus memori. |
| **UC-07** | Stealth Drone & Dial Lock | Pemain | Menghindari kerucut sensor `ScannerDrone` di Sektor 0 dan memasukkan sandi 5 digit `1-2-0-9-4` pada `DialLockUI` (`chapter_3.gd`, `dial_lock_ui.gd`). |
| **UC-08** | Validasi Gerbang Chapter | Pemain | Mengevaluasi `required_flags` termasuk flag kombinasi inti (`ch1..ch3_core_combined`, `ch4_evidence_combined`) sebelum berpindah chapter (`exit_trigger.gd`). |
| **UC-09** | Resolusi Ending Otomatis | Pemain | Mengevaluasi ambang `suspicion_meter` dan `memory_meter` pada Ch.4 (`check_suspicion_ending`) atau `EndingTerminal` di Ch.5 (`GameManager.determine_automatic_ending()`). |

*Tabel 2.1 Spesifikasi Ringkas Use Case Sistem*

---

## BAB III
## ACTIVITY DIAGRAM

### 3.1 Aktivitas Investigasi, Analisis Sintesis, dan Gerbang Chapter
**Gambar 3.1** memodelkan alur aktivitas berulang pada setiap babak, mulai dari eksplorasi peta, interaksi `[E]`, pemicu *Memory Glitch* saat ingatan bertambah, hingga validasi kombinasi bukti di `ItemCombiner` (`[C]`) dan pengecekan syarat keluar di `ExitTrigger`.

```mermaid
flowchart TD
    START((Mulai Chapter)) --> EXPLORE["Eksplorasi Peta 2D & Dekati Objek/NPC"]
    EXPLORE --> PROMPT{"Indikator [E] Ditekan?"}
    PROMPT -->|Tidak| EXPLORE
    PROMPT -->|Ya| SCAN["Putar SFX Scan + play_action_scan()"]
    SCAN --> DIALOG["Tampilkan DialogueBox & Pilihan Moral"]
    DIALOG --> UPDATE["Perbarui memory_meter, suspicion_meter, & story_flags"]
    UPDATE --> MEMCHECK{"memory_meter bertambah?"}
    MEMCHECK -->|Ya| GLITCH["Picu memory_glitch.gdshader via UIManager"]
    MEMCHECK -->|Tidak| ADD_EV["Simpan ke collected_evidence & Tab Penemuan"]
    GLITCH --> ADD_EV

    ADD_EV --> OPEN_COMB{"Buka Analisis Sintesis [C]?"}
    OPEN_COMB -->|Belum| EXIT_CHECK
    OPEN_COMB -->|Ya| PICK_TWO["Pilih Item Slot A & Slot B lalu Tekan Gabung"]
    PICK_TWO --> RECIPE{"Pasangan Cocok Resep di recipes?"}
    RECIPE -->|Ya| CRAFT_OK["Putar SFX Combine Success, Ganti ke EVID-COMB-*, Set Flag Core"]
    CRAFT_OK --> UNLOCK_DED["Buka DEDUKSI-* & Tambah Bonus Memori"]
    UNLOCK_DED --> EXIT_CHECK

    RECIPE -->|Tidak| PENALTY["Putar SFX Combine Fail & Kurangi 10 Poin (1 HP)"]
    PENALTY --> HP_ZERO{"HP Integritas <= 0?"}
    HP_ZERO -->|Ya| GAMEOVER["Tampilkan Investigasi Gagal / Muat Ulang"]
    HP_ZERO -->|Tidak| PICK_TWO

    EXIT_CHECK{"Interaksi ExitTrigger Pintu Keluar"}
    EXIT_CHECK --> FLAGS_OK{"Semua required_flags & ch*_core_combined Terpenuhi?"}
    FLAGS_OK -->|Belum| WARN_COMB["Tampilkan Pengingat Sintesis Penemuan Kunci [C]"]
    WARN_COMB --> EXPLORE
    FLAGS_OK -->|Ya| SAVE_NEXT["Auto-Save Slot Aktif & Lanjut ke Chapter Berikutnya"]
    SAVE_NEXT --> END_NODE((Selesai Chapter))
```
*Gambar 3.1 Activity Diagram Investigasi, Analisis Sintesis, dan Gerbang Chapter*

### 3.2 Aktivitas Progresi Lengkap dan Resolusi 5 Ending
**Gambar 3.2** memetakan alur progresi makro permainan dari Menu Utama, Prolog, Chapter 1 hingga Chapter 5, pengecekan penyergapan dini di Chapter 4 (`suspicion_meter >= 75`), serta pohon keputusan penentuan otomatis **Ending 1 hingga Ending 5**.

```mermaid
flowchart TD
    S((Mulai Aplikasi)) --> MENU["Main Menu -> Save Select (Slot 1..3)"]
    MENU --> PROLOG["Putar Cutscene Prolog (4 Slide) -> Chapter 1"]
    PROLOG --> CH1["Chapter 1: Apartemen, Interogasi Miller, Gudang Sub-Sektor 4 (Core: EVID-COMB-102)"]
    CH1 --> CH2["Chapter 2: Kantor Graves Lt. 80 & Van Taktis Colin (Core: EVID-COMB-202)"]
    CH2 --> CH3["Chapter 3: Sektor 0 (ScannerDrone + DialLock 12094) & Undercity Shaw (Core: EVID-COMB-302)"]
    CH3 --> SUSP_CH4{"Saat Masuk Ch.4: suspicion_meter >= 75?"}

    SUSP_CH4 -->|Ya| E4["Ending 4: Dihapus & Direkondisi Permanen (Ambush Sektor 0)"]
    SUSP_CH4 -->|Tidak| CH4["Chapter 4: Infiltrasi Lt. 80 Badai Petir & Master Override Key (Core: EVID-COMB-401)"]
    CH4 --> CH5["Chapter 5: Fajar 07:00, Briefing Prescott, & Interaksi EndingTerminal"]

    CH5 --> EVAL_SUSP{"suspicion_meter >= 75?"}
    EVAL_SUSP -->|Ya| E4
    EVAL_SUSP -->|Tidak| EVAL_LOW{"memory_meter < 50?"}
    EVAL_LOW -->|Ya| E5["Ending 5: Alat yang Patuh (Pion The Registry)"]
    EVAL_LOW -->|Tidak| EVAL_HIGH{"memory_meter >= 70?"}
    EVAL_HIGH -->|"Tidak (50 <= mem < 70)"| E3["Ending 3: Membunuh Ayah untuk Kedua Kalinya"]
    EVAL_HIGH -->|Ya| EVAL_REFORM{"suspicion_meter < 40?"}
    EVAL_REFORM -->|Ya| E2["Ending 2: Kesepian Sang Pemimpin Bayangan"]
    EVAL_REFORM -->|"Tidak (40 <= susp < 75)"| E1["Ending 1: Pengorbanan yang Membakar Kota"]

    E1 --> END_SCREEN(["Putar Cutscene Ending & Tampilkan EndingScreen"])
    E2 --> END_SCREEN
    E3 --> END_SCREEN
    E4 --> END_SCREEN
    E5 --> END_SCREEN
```
*Gambar 3.2 Activity Diagram Progresi Lengkap dan Resolusi 5 Ending*

---

## BAB IV
## SEQUENCE DIAGRAM

### 4.1 Sekuens Interaksi Objek, Efek Glitch Memori, dan Auto-Save Transisi
**Gambar 4.1** merinci urutan pertukaran pesan (*message passing*) antar-komponen skrip (`Player`, `Interactable / ExitTrigger`, `UIManager`, `DialogueBox`, `GameManager`, `AudioManager`, dan `SaveManager`) ketika pemain memindai barang bukti yang memicu kilas balik ingatan hingga berpindah chapter.

```mermaid
sequenceDiagram
    actor Pemain
    participant Player as "Player (player.gd)"
    participant Inter as "Interactable / ExitTrigger"
    participant UI as "UIManager"
    participant Dlg as "DialogueBox"
    participant GM as "GameManager"
    participant AM as "AudioManager"
    participant SM as "SaveManager"

    Pemain->>Player: Tekan tombol [E] di dekat objek
    Player->>Player: play_action_scan() (Squash & Stretch + Holo Ring)
    Player->>AM: play_sfx(SFX_SCAN)
    Inter->>GM: get_interactable_dialogue(entry_id)
    Inter->>UI: say(speaker, lines)
    UI->>Dlg: start_dialogue(speaker, lines)
    Pemain->>Dlg: Pilih opsi moral dialog
    Dlg->>GM: add_memory(delta) & add_suspicion(delta)
    alt delta memory > 0
        GM-->>UI: emit signal memory_flashback(amount)
        UI->>UI: trigger_memory_glitch() (memory_glitch.gdshader)
    end
    GM->>AM: play_sfx(SFX_EVIDENCE_GET)
    GM-->>Player: inventory_updated -> Buka pergerakan pemain
    Pemain->>Inter: Masuk zona ExitTrigger & lolos Core Gate
    Inter->>GM: advance_to_chapter(next_chapter)
    GM->>SM: save_game(current_slot) -> user://saves/slot_N.json
    GM->>UI: Transisi cutscene & scene chapter berikutnya
```
*Gambar 4.1 Sequence Diagram Interaksi Objek, Efek Glitch Memori, dan Auto-Save*

---

## BAB V
## PENUTUP

Seluruh pemodelan pada dokumen ini (*Use Case Diagram*, *Activity Diagram*, dan *Sequence Diagram*) merepresentasikan perilaku aktual dari kode sumber *The Lethe Protocol: Concord 2084* di direktori `godot/`. Pemisahan tanggung jawab antar *Autoload Singleton* (`GameManager`, `SaveManager`, `UIManager`, `AudioManager`) dan komponen *scene* (`Interactable`, `DialogueBox`, `ItemCombiner`, `ExitTrigger`) yang tergambar pada diagram memastikan alur investigasi, validasi gerbang chapter, dan resolusi kelima akhir cerita berjalan secara konsisten serta terverifikasi oleh tujuh skrip pengujian otomatis di `godot/tests/`.

---

## DAFTAR REFERENSI

1. Object Management Group (OMG). (2017). *OMG Unified Modeling Language (OMG UML), Version 2.5.1*. Needham: Object Management Group. Tersedia di: https://www.omg.org/spec/UML/2.5.1/
2. Fowler, M. (2003). *UML Distilled: A Brief Guide to the Standard Object Modeling Language* (3rd ed.). Boston: Addison-Wesley.
3. Pressman, R. S., & Maxim, B. R. (2020). *Software Engineering: A Practitioner's Approach* (9th ed.). New York: McGraw-Hill Education.
4. Godot Engine Contributors. (2025). *Godot Engine Documentation: Singletons (Autoload) and Scene Organization*. Tersedia di: https://docs.godotengine.org/
5. Program Studi Ilmu Komputer, FPMIPA UPI. (2026). *Terms of Reference (TOR) Capstone Project Terintegrasi*. Bandung: Universitas Pendidikan Indonesia.
