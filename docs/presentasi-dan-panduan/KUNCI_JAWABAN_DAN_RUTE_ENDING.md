# Kunci Jawaban Kombinasi Item & Rute Pilihan Ending

**The Lethe Protocol: Concord 2084**  
Panduan resmi kombinasi penemuan (*Analisis Sintesis* `[C]`) serta pohon keputusan untuk mencapai seluruh 5 ending.

---

## 1. Kunci Jawaban Kombinasi Item (`[C]`)

Total ada **7 kombinasi valid** (`+53%` total bonus *Memory*). Setiap chapter memiliki **1 kombinasi inti wajib** agar gerbang keluar chapter terbuka; sisanya bersifat opsional namun sangat penting untuk menembus ambang `Memory >= 70%`.

| Ch. | Item 1 | Item 2 | Hasil Sintesis | Bonus Memori | Status |
| :---: | :--- | :--- | :--- | :---: | :--- |
| **1** | `EVID-102` (Testimoni Miller) | `EVID-104` (Coretan Hex Ventilasi) | `EVID-COMB-102` — Dekripsi Identitas Sparrow | `+4%` | **Wajib keluar Ch.1** |
| **1** | `EVID-103` (Puntung Kretek Black Clove) | `EVID-105` (Peta Rute Dok & Catatan Thur) | `EVID-COMB-101` — Rute Selundupan Colin | `+14%` | Opsional |
| **2** | `EVID-COMB-102` (Dekripsi Identitas Sparrow) | `EVID-201` (Log Vance-Cipher Rev3) | `EVID-COMB-201` — Protokol Jayabaya Rancangan Arthur | `+18%` | Opsional |
| **2** | `EVID-203` (Testimoni Colin Ward) | `EVID-204` (Goresan Darah Laci 884-B) | `EVID-COMB-202` — Brankas Rahasia Sektor 0 (`1-2-0-9-4`) | `+3%` | **Wajib keluar Ch.2** |
| **3** | `EVID-301` (Ukiran Kayu Edward Vance) | `EVID-302` (Kaset Mikro Rekaman Arthur) | `EVID-COMB-301` — Kunci Enkripsi Ukiran Edward | `+4%` | Bahan wajib Ch.3 |
| **3** | `EVID-COMB-301` (Kunci Enkripsi Ukiran Edward) | `EVID-303` (Tabung Titanium Dead Drop #2) | `EVID-COMB-302` — Blueprint Master Override Key | `+5%` | **Wajib keluar Ch.3** |
| **4** | `EVID-402` (Buku Besar Rekening Graves) | `EVID-403` (Rekaman Satelit Eksekusi Edward) | `EVID-COMB-401` — Motif Tirani The Registry | `+5%` | **Wajib keluar Ch.4** |

> **Sandi Brankas Laci 884-B (Chapter 3 Sektor 0):** `1 - 2 - 0 - 9 - 4`

---

## 2. Pohon Keputusan & Rute Menuju 5 Ending

Evaluasi akhir dijalankan oleh `GameManager.determine_automatic_ending()` dengan urutan prioritas berikut:

```mermaid
flowchart TD
    START(["Akumulasi Memory & Suspicion (Ch.1 - Ch.5)"]) --> CHECK4{"suspicion >= 75?"}
    CHECK4 -->|Ya| E4["Ending 4: Dihapus & Direkondisi Permanen (Ambush Ch.4 / Ch.5)"]
    CHECK4 -->|Tidak| CHECK5{"memory < 50?"}
    CHECK5 -->|Ya| E5["Ending 5: Alat yang Patuh"]
    CHECK5 -->|Tidak (memory >= 50)| CHECK70{"memory >= 70?"}
    CHECK70 -->|Tidak (50 <= memory < 70)| E3["Ending 3: Membunuh Ayah untuk Kedua Kalinya"]
    CHECK70 -->|Ya| CHECK_REFORM{"suspicion < 40?"}
    CHECK_REFORM -->|Ya| E2["Ending 2: Kesepian Sang Pemimpin Bayangan"]
    CHECK_REFORM -->|Tidak (40 <= suspicion < 75)| E1["Ending 1: Pengorbanan yang Membakar Kota"]
```

---

## 3. Panduan Rute Spesifik per Ending

### Ending 1 — *Pengorbanan yang Membakar Kota* (Anarki)
- **Syarat Variabel:** `memory >= 70` dan `40 <= suspicion < 75`
- **Kombinasi Item:** Gabungkan **semua 7 kombinasi** (`+53%` memori) agar `memory >= 70%` tercapai dengan aman.
- **Pilihan Dialog:**
  - **Ch.1 (`CH1_TONIC`):** Biarkan kapsul *The Tonic* di meja (`mem +10, susp +10`).
  - **Ch.1 (`EVID-102` Miller):** Tanya asal pelat timbal (`mem +10, susp +10`).
  - **Ch.1 (`EVID-105` Gudang):** Simpan catatan *Thur* di saku mantel (`mem +10, susp +15`).
  - **Ch.2 (`EVID-202` Graves):** Pertanyakan celah arsitek (`mem +12, susp +20`).
  - **Ch.3 (`CH3_ALIBI` Van):** Pilih jawaban tenang (`"Dia menolak bicara..."`) agar patroli drone mudah.
  - **Ch.3 (`EVID-303` Undercity):** Pilih **Tembak fosfor** (`mem +2, susp -25`) untuk menjaga total kecurigaan tetap di bawah `75`, **atau** pilih **Selamatkan Shaw** (`mem +18, susp +30`) hanya jika pilihan Ch.1/Ch.2 sebelumnya lebih banyak menekan *Suspicion*.
  - **Ch.5 (`CH5_BRIEFING`):** Singgung *The Tonic* (`mem +5, susp +10`) jika `suspicion` masih aman (`< 65`), atau pura-pura patuh (`susp -5`) jika `suspicion` sudah mendekati `70`.
  - *(Estimasi akhir: `Memory ~95–100%`, `Suspicion 40–65%`.)*

---

### Ending 2 — *Kesepian Sang Pemimpin Bayangan* (Reformasi Senyap — Best Ending)
- **Syarat Variabel:** `memory >= 70` dan `suspicion < 40`
- **Kombinasi Item:** **Wajib gabungkan seluruh 7 kombinasi** (`+53%` memori) — terutama kombinasi opsional `EVID-COMB-101` (`+14%`) dan `EVID-COMB-201` (`+18%`)!
- **Pilihan Dialog (Pura-pura patuh di depan biro, sambil kumpulkan semua memori dari investigasi):**
  - **Ch.1 (`CH1_TONIC`):** Telan *The Tonic* (`mem +0, susp -10`).
  - **Ch.1 (`EVID-102` Miller):** Ancam kirim Miller ke unit lobotomi (`mem +0, susp -15`).
  - **Ch.1 (`EVID-105` Gudang):** Tunjukkan rute dok ke Prescott (`mem +0, susp -15`).
  - **Ch.2 (`EVID-202` Graves):** Kambinghitamkan eks-teknisi secara dingin (`mem +0, susp +0`).
  - **Ch.3 (`CH3_ALIBI`):** Jawab tenang (`"Dia menolak bicara..."`).
  - **Ch.3 (`EVID-303` Undercity):** Teriakkan ranjau palsu & selamatkan Garrick Shaw (`mem +18, susp +30`) — **atau** Tembak fosfor (`mem +2, susp -25`) jika ingin *Suspicion* benar-benar `0%` (karena `53%` kombinasi + `10%` inspeksi Ch.2–Ch.4 + `5%` briefing Ch.5 + `2%` = `70%` pas, atau ambil `1` opsi pro-kebenaran di Ch.1).
  - **Ch.5 (`CH5_BRIEFING`):** Pura-pura patuh (`mem +0, susp -5`).
  - *(Estimasi akhir: `Memory 71–81%`, `Suspicion 0–30%`.)*

---

### Ending 3 — *Membunuh Ayah untuk Kedua Kalinya* (Tragis)
- **Syarat Variabel:** `50 <= memory < 70` dan `suspicion < 75`
- **Kombinasi Item:** Gabungkan **hanya 4 kombinasi wajib** (`DEDUKSI-101` `+4%`, `DEDUKSI-202` `+3%`, `DEDUKSI-301` `+4%`, `DEDUKSI-302` `+5%`, `DEDUKSI-401` `+5%` = `+21%` dari kombinasi), dan **LEWATI** kombinasi opsional besar (`EVID-COMB-101` `+14%` dan `EVID-COMB-201` `+18%`).
- **Pilihan Dialog:**
  - Ambil sebagian pilihan empati/kebenaran secukupnya (misal: Ch.1 abaikan *The Tonic* `+10%`, Ch.2 pertanyakan celah `+12%`, Ch.3 selamatkan Shaw `+18%` atau tembak fosfor `+2%`, ditambah `+10%` inspeksi Ch.2–Ch.4), sehingga total `Memory` berhenti di kisaran **`50% – 68%`** dan `Suspicion < 75%`.

---

### Ending 4 — *Dihapus & Direkondisi Permanen* (Game Over / Ambush)
- **Syarat Variabel:** `suspicion >= 75` (otomatis menyergap Arthur di awal **Chapter 4** atau di Terminal **Chapter 5**).
- **Cara Mencapai:** Selalu pilih opsi yang memicu kecurigaan tinggi tanpa perlu khawatir *Memory*:
  - **Ch.1 (`CH1_TONIC`):** Biarkan *The Tonic* (`susp +10`).
  - **Ch.1 (`EVID-102` Miller):** Tanya pelat timbal (`susp +10`).
  - **Ch.1 (`EVID-105` Gudang):** Simpan catatan *Thur* (`susp +15`).
  - **Ch.2 (`EVID-202` Graves):** Pertanyakan celah arsitek (`susp +20`).
  - **Ch.3 (`EVID-303` Undercity):** Teriakkan ranjau palsu & selamatkan Shaw (`susp +30`).
  - *(Total `Suspicion = 85% >= 75%` → begitu masuk Chapter 4, cutscene Ending 4 langsung terpicu.)*

---

### Ending 5 — *Alat yang Patuh* (The Obedient Pawn)
- **Syarat Variabel:** `memory < 50` dan `suspicion < 75`
- **Kombinasi Item:** Gabungkan **hanya kombinasi wajib** keluar chapter (`+21%` memori), **JANGAN** menggabungkan `EVID-COMB-101` (`+14%`) maupun `EVID-COMB-201` (`+18%`).
- **Pilihan Dialog:** Selalu pilih opsi yang patuh/dingin dan tidak menambah memori:
  - **Ch.1 (`CH1_TONIC`):** Telan *The Tonic* (`mem +0, susp -10`).
  - **Ch.1 (`EVID-102` Miller):** Ancam lobotomi (`mem +0, susp -15`).
  - **Ch.1 (`EVID-105` Gudang):** Tunjukkan rute ke Prescott (`mem +0, susp -15`).
  - **Ch.2 (`EVID-202` Graves):** Kambinghitamkan eks-teknisi (`mem +0, susp +0`).
  - **Ch.3 (`EVID-303` Undercity):** Tembak fosfor (`mem +2, susp -25`).
  - **Ch.5 (`CH5_BRIEFING`):** Pura-pura patuh (`mem +0, susp -5`).
  - *(Total akhir: `Memory ~33% < 50%`, `Suspicion 0%`.)*
