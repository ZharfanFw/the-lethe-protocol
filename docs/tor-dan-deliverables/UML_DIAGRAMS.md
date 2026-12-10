# Dokumentasi UML — *The Lethe Protocol: Concord 2084*

Dokumen ini memodelkan kebutuhan fungsional dan alur perilaku sistem gim **The Lethe Protocol: Concord 2084** (Kelompok 5 Capstone Project — Ilmu Komputer FPMIPA UPI) menggunakan **Use Case Diagram**, **Activity Diagram**, dan **Sequence Diagram** yang selaras dengan arsitektur skrip Godot 4.7.2 (`GameManager`, `SaveManager`, `UIManager`, `AudioManager`, `DetectiveNotebook`, `ItemCombiner`, `DialLockUI`, `ExitTrigger`, dan `EndingTerminal`).

---

## 1. Use Case Diagram

Diagram ini menggambarkan interaksi antara **Pemain** (memerankan Inspektur Arthur Vance) dengan sistem gim, serta **Sistem Penyimpanan Lokal** (`user://saves/slot_N.json`) sebagai aktor eksternal persistensi data.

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

### Spesifikasi Ringkas Use Case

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

---

## 2. Activity Diagram 1 — Investigasi, Analisis Sintesis, & Gerbang Chapter

Diagram aktivitas berikut menggambarkan alur inti pemain di setiap chapter saat mengumpulkan bukti, mensintesis deduksi di `ItemCombiner` (`[C]`), dan memvalidasi kelengkapan menuju area berikutnya.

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

---

## 3. Activity Diagram 2 — Alur Progresi Lengkap & Resolusi 5 Ending

Diagram aktivitas ini memetakan perjalanan naratif dari Menu Utama melalui Prolog, Chapter 1–5, pengecekan penyergapan di Chapter 4, hingga penentuan otomatis Ending 1–5 di `GameManager.gd`.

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
    EVAL_HIGH -->|Tidak (50 <= mem < 70)| E3["Ending 3: Membunuh Ayah untuk Kedua Kalinya"]
    EVAL_HIGH -->|Ya| EVAL_REFORM{"suspicion_meter < 40?"}
    EVAL_REFORM -->|Ya| E2["Ending 2: Kesepian Sang Pemimpin Bayangan"]
    EVAL_REFORM -->|Tidak (40 <= susp < 75)| E1["Ending 1: Pengorbanan yang Membakar Kota"]

    E1 --> END_SCREEN(["Putar Cutscene Ending & Tampilkan EndingScreen"])
    E2 --> END_SCREEN
    E3 --> END_SCREEN
    E4 --> END_SCREEN
    E5 --> END_SCREEN
```

---

## 4. Sequence Diagram — Interaksi Objek, Efek Glitch Memori, & Auto-Save Transisi

Diagram sekuens ini merinci kolaborasi antar objek skrip (`Player`, `Interactable`, `UIManager`, `DialogueBox`, `GameManager`, dan `SaveManager`) ketika pemain memindai bukti penting yang memicu kilas balik memori.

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
