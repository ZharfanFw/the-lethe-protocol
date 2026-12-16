# Panduan Bicara (Speaker Notes) Presentasi Final

**Judul Proyek:** *The Lethe Protocol: Concord 2084*  
**Kelompok 5 (Ilmu Komputer, FPMIPA UPI 2026)**  
**Slide Terkait:** `docs/presentasi-dan-panduan/presentasi_final.html` / `presentasi_final.pdf`

---

## Slide 01: Sampul

**Apa yang Diucapkan:**
> "Selamat pagi/siang Bapak dan Ibu dosen serta teman-teman. Kami dari Kelompok 5 akan mempresentasikan hasil akhir Capstone Project kami yang berjudul *The Lethe Protocol: Concord 2084*. Game ini adalah game detektif 2D bergaya Pixel Art yang kami buat menggunakan Godot Engine 4.7.2, dan menggabungkan empat mata kuliah sekaligus: Cerita Game, Grafika Komputer, Teknik Animasi, dan Pengolahan Data Multimedia."

**Yang Ditunjuk di Layar:**
- Sebutkan judul game dan perkenalkan singkat anggota Kelompok 5 di bagian bawah kiri.

---

## Slide 02: Latar Belakang, Tema, dan Cerita Utama

**Apa yang Diucapkan:**
> "Game ini mengangkat tema petualangan teka-teki dan pelestarian budaya lokal dengan latar kota masa depan yang gelap. Ceritanya mengambil latar tahun 2084 di kota bernama Concord, tempat pemerintah menghapus ingatan warga agar mereka lupa pada tanah adat yang dirampas.
>
> Pemain berperan sebagai Arthur Vance, seorang petugas pemeriksa ingatan yang sebenarnya juga kehilangan ingatannya akibat obat bernama *The Tonic*. Masalah dimulai saat Arthur menyelidiki kaset lagu tidur daerah yang dilarang. Dari penyelidikan itu, ia sadar bahwa dirinya sendiri dulu merancang sistem perlawanan rahasia, dan ayahnya dibunuh oleh pimpinan biro. Sepanjang permainan, pemain dihadapkan pada pilihan: tetap patuh pada atasan agar aman, atau mengumpulkan ingatan untuk membongkar kebenaran."

**Yang Ditunjuk di Layar:**
- Tunjukkan gambar adegan pembuka di kanan (masa kecil Arthur bersama nilai budaya Nusantara sebelum era penghapusan ingatan).

**Antisipasi Pertanyaan:**
- *Kenapa menggabungkan unsur budaya Nusantara dengan suasana masa depan?*  
  Jawabannya: supaya pesan pelestarian budaya dan isu perampasan tanah adat terasa segar dan relevan bagi pemain muda, tanpa kehilangan konteks tema TOR.

---

## Slide 03: Daftar Hasil Kerja Sesuai Target TOR

**Apa yang Diucapkan:**
> "Di slide ini kami rangkum seluruh hasil kerja dibandingkan dengan syarat minimal di TOR. Pertama, dari sisi produk utama, game kami memiliki durasi bermain lebih dari 10 menit mulai dari Prolog sampai Babak 5. Kedua, syarat minimal TOR adalah 3 akhir cerita dan 10 cabang pilihan, sedangkan di game kami ada 5 akhir cerita, 23 titik pilihan dialog, dan 7 kombinasi barang bukti.
>
> Selain game-nya, seluruh dokumen pendukung di folder `docs/tor-dan-deliverables/` juga sudah lengkap, mulai dari GDD yang dilengkapi foto gameplay, Storyboard di proposal, diagram alur UML, Laporan Teknis, hingga draf artikel ilmiah dan alat bantu kompresi file."

**Yang Ditunjuk di Layar:**
- Sorot 4 kotak angka di atas (`>10 mnt`, `5 Ending`, `23 Titik`, `93,5%`), lalu tunjuk tabel status `SELESAI` di bawahnya.

---

## Slide 04: Cerita Game (25%) - Cerita Bercabang & 5 Ending

**Apa yang Diucapkan:**
> "Masuk ke mata kuliah pertama, yaitu Cerita Game. Agar alur cerita mudah dikelola, semua teks dialog dari Prolog sampai Babak 5 kami pisahkan ke dalam file data tersendiri yang memuat 23 titik pilihan jawaban dan 27 barang bukti.
>
> Di setiap babak, pemain tidak sekadar membaca dialog, tapi juga harus mencocokkan dua barang bukti di menu Gabung Bukti (tombol `C`). Pemain diberi batas maksimal 6 kali salah atau 6 nyawa. Jika habis, permainan langsung Game Over dan pemain mengulang dari awal babak tersebut. Setiap babak punya 1 pasangan bukti wajib untuk membuka pintu keluar, ditambah pasangan bukti tambahan untuk memulihkan lebih banyak ingatan.
>
> Selama bermain, ada dua penilaian tersembunyi: nilai Ingatan dan nilai Kecurigaan atasan. Kombinasi kedua nilai inilah yang menentukan salah satu dari 5 akhir cerita di akhir game, mulai dari pemberontakan, perubahan senyap, akhir tragis, tertangkap di tengah jalan jika kecurigaan mencapai 75%, atau tetap menjadi petugas yang patuh."

**Yang Ditunjuk di Layar:**
- Tunjuk screenshot menu Gabung Bukti di kanan, perlihatkan slot A + slot B dan bar 6 nyawa di bagian atasnya.

**Antisipasi Pertanyaan:**
- *Bagaimana kalau pemain hanya menebak-nebak pasangan barang bukti?*  
  Jawabannya: kami membatasi percobaan dengan 6 nyawa; jika salah gabung nyawa berkurang, dan jika habis langsung Game Over. Selain itu, deskripsi tiap bukti ditulis saling berhubungan supaya pemain bisa menalarnya, bukan menebak asal.

---

## Slide 05: Cerita Game - Buku Catatan & Bahasa yang Jelas

**Apa yang Diucapkan:**
> "Untuk membantu pemain mengikuti cerita yang cukup panjang, kami menyediakan Buku Catatan Detektif lewat tombol `Tab`. Di dalamnya ada 4 bagian: Penemuan bukti, Catatan kasus, Profil tokoh, dan Peta yang langsung menampilkan foto ruangan lokasi tersebut di sebelah kanan.
>
> Setelah menerima masukan uji coba sebelumnya, kami juga menyederhanakan kosakata yang terlalu berat agar lebih mudah dipahami, misalnya kata *ampul* diganti menjadi *kapsul*, *tanah ulayat* menjadi *tanah adat*, dan istilah *Tabula Rasa* diberi penjelasan singkat saat pertama kali muncul. Alur bercabang di naskah Twine juga sudah disamakan dengan versi final game."

**Yang Ditunjuk di Layar:**
- Kiri: Buku Catatan bagian Peta yang memperlihatkan gambar ruangan. Kanan: contoh layar akhir cerita.

---

## Slide 06: Grafika Komputer (25%) - Posisi, Putaran, dan Ukuran Objek

**Apa yang Diucapkan:**
> "Berikutnya adalah penerapan mata kuliah Grafika Komputer. Seluruh syarat perubahan bentuk objek 2D kami terapkan langsung di dalam game:
> 1. **Pergeseran (Translasi):** pergerakan karakter utama dengan tombol WASD, patroli petugas Prescott di gudang, dan drone pemindai di Babak 3 yang bergerak bolak-balik.
> 2. **Perputaran (Rotasi):** kipas angin di Sub-Sektor 4 dan radar keamanan di Sektor 0 tidak memakai gambar statis, melainkan digambar langsung memakai garis dan lingkaran lalu diputar terus-menerus setiap detik.
> 3. **Perubahan Ukuran (Skalasi):** cincin sinar saat Arthur memindai bukti membesar secara bertahap, begitu juga animasi membesar-mengecil saat membuka buku catatan dan menu gabung bukti.
>
> Dari sisi layar dan kamera, kami memakai ukuran dasar 640x360 piksel yang diperbesar ke 1280x720 tanpa efek buram supaya gambar Pixel Art tetap tajam. Di ruangan luas kamera mengikuti Arthur, sedangkan di ruangan kecil kamera diam di tengah."

**Yang Ditunjuk di Layar:**
- Screenshot Babak 3 Sektor 0 di kanan: tunjuk drone dengan kotak merah yang bergerak bolak-balik, dan radar biru yang berputar di bagian atas.

---

## Slide 07: Grafika Komputer - Efek Layar (Shader), Lampu, dan Partikel

**Apa yang Diucapkan:**
> "Selain perubahan posisi dan ukuran, kami juga menambahkan efek visual khusus di tingkat layar:
> Pertama di sebelah kiri adalah efek layar rusak atau *Memory Glitch*. Setiap kali Arthur teringat potongan masa lalunya, layar bergeser sebentar dengan bayangan warna merah-biru dan garis statik biru muda. Pada adegan cerita (*cutscene*), kami juga memakai efek layar tabung lama (CRT) agar terasa seperti rekaman arsip tua.
>
> Kedua di sebelah kanan adalah sistem pencahayaan dan partikel. Ruangan dibuat redup supaya sorot lampu meja, lampu neon, dan layar komputer menjadi titik fokus mata pemain. Di area gudang juga ada partikel hujan asam, di bawah tanah ada abu dan percikan listrik, serta kilatan petir di Babak 4."

**Yang Ditunjuk di Layar:**
- Kiri: foto efek glitch (terlihat bayangan warna merah-biru dan garis acak). Kanan: foto gudang gelap dengan sorot lampu di sekitar karakter dan titik hujan asam.

---

## Slide 08: Teknik Animasi (20%) - Animasi Karakter & Gerak Pendukung

**Apa yang Diucapkan:**
> "Untuk mata kuliah Teknik Animasi, kami menyiapkan rangkaian gerakan karakter lengkap:
> Pertama, animasi **Diam** dan **Jalan** ke empat arah (depan, belakang, kiri, kanan) mengikuti tombol WASD, lengkap dengan suara langkah kaki.
> Kedua, animasi **Aksi** saat pemain menekan tombol `E` untuk memeriksa barang bukti. Karakter melakukan gerakan menekan singkat lalu memancarkan cincin sinar ke arah benda yang diperiksa, tanpa berbalik menghadap depan secara tiba-tiba.
> Ketiga, ada **Gerak Pendukung** seperti petugas Prescott yang berpatroli bolak-balik dengan ayunan badan ringan saat berjalan, serta gambar pose khusus ketika tokoh Colin dan Garrick gugur di dalam cerita."

**Yang Ditunjuk di Layar:**
- Tunjuk 3 kotak karakter di kiri atas (Arthur, Prescott, dan pose wafat Colin) lalu tunjuk foto gameplay Babak 1 di kanan saat tombol `E` muncul.

---

## Slide 09: Teknik Animasi - Penerapan 5 Prinsip Animasi

**Apa yang Diucapkan:**
> "Supaya gerakan karakter dan menu tidak terasa kaku seperti robot, kami menerapkan 5 prinsip animasi utama sesuai syarat TOR:
> 1. **Squash and Stretch (Melentur):** badan Arthur sedikit memipih saat mulai melangkah, dan tombol petunjuk `E` memanjang sesaat saat muncul.
> 2. **Anticipation (Ancang-ancang):** sebelum sinar pemindai keluar, Arthur menunduk sebentar; di menu gabung bukti, ikon bukti hasil juga mengecil dulu sebelum membesar.
> 3. **Follow Through (Gerak Lanjutan):** gerakan tidak berhenti mendadak, melainkan memantul halus melewati ukuran pas lalu kembali rapi (seperti saat membuka buku catatan).
> 4. **Timing (Pengaturan Waktu):** jeda waktu diatur supaya pas, misalnya pantulan langkah hanya sekitar 0,1 detik dan teks dialog muncul per huruf tiap 0,025 detik.
> 5. **Ease In Ease Out (Awal & Akhir Halus):** perpindahan layar hitam, menu, dan memudarnya efek glitch dibuat melambat di akhir agar nyaman di mata."

**Yang Ditunjuk di Layar:**
- Baca berurutan baris 1 sampai 5 di tabel sambil menunjuk kolom contoh penerapannya di sebelah kanan.

---

## Slide 10: Pengolahan Data Multimedia (15%) - Cara Pengecilan Ukuran File

**Apa yang Diucapkan:**
> "Masuk ke mata kuliah keempat, Pengolahan Data Multimedia. Awalnya gambar adegan cerita dan file suara mentah berukuran sangat besar, sehingga perlu dikecilkan tanpa merusak tampilan maupun kejernihan suara.
>
> Untuk 24 gambar adegan berformat JPEG, ukurannya kami kecilkan dari 2752x1536 menjadi 1280x720 agar pas dengan layar game tanpa pecah, lalu dikompresi ke kualitas 82%-85% sambil membuang data kamera tersembunyi di dalam file. Khusus 1 gambar PNG yang butuh ketajaman khusus, jumlah warnanya disederhanakan menjadi 256 warna.
>
> Untuk seluruh musik dan efek suara, semuanya diubah ke format `.ogg` (Ogg Vorbis) yang memangkas frekuensi suara yang tidak terdengar telinga manusia, serta memotong bagian hening di awal dan akhir suara. Proses ini juga kami buatkan alat bantu otomatis di `tools/compress_assets.sh` yang bisa mengecilkan gambar dan audio sekaligus, lengkap dengan mode simulasi `--dry-run`."

**Yang Ditunjuk di Layar:**
- Sisi kiri menjelaskan proses gambar dan suara; sisi kanan menjelaskan fungsi alat bantu otomatis dan perintah simulasi `--dry-run`.

**Antisipasi Pertanyaan:**
- *Kalau diminta demo alat kompresinya saat presentasi, bagaimana?*  
  Jalankan `./tools/compress_assets.sh --dry-run --all` agar perintah pengecilan terlihat di terminal tanpa mengubah ulang gambar yang sudah dikompresi.

---

## Slide 11: Pengolahan Data Multimedia - Hasil Penghematan Ukuran File

**Apa yang Diucapkan:**
> "Ini adalah hasil nyata sebelum dan sesudah optimasi. Total 25 gambar adegan yang awalnya memakan ruang 53,25 MB berhasil ditekan menjadi hanya 3,45 MB, atau hemat sekitar 93,5%. Gambar pun tetap jernih saat dimainkan di layar 1280x720.
>
> Untuk audio, saat ini di versi final game terpasang total 17 file `.ogg` yang terdiri dari 5 musik latar (stereo, 112 kbps) dengan total ukuran 11,19 MiB, dan 12 efek suara (mono, 80 kbps) yang total seluruhnya hanya 139,8 KB."

**Yang Ditunjuk di Layar:**
- Sorot angka `53,25 MB` menjadi `3,45 MB` dan `93,5%`, lalu tunjuk grafik batang perbandingan di kiri bawah dan tabel daftar audio akhir di kanan bawah.

---

## Slide 12: Pengelola Sistem dan Pengecekan Otomatis

**Apa yang Diucapkan:**
> "Secara keseluruhan, game ini diatur oleh 5 pengelola utama yang selalu aktif dari awal sampai akhir, yaitu GameManager untuk alur dan ending, SaveManager untuk 3 slot simpanan, UIManager untuk tampilan layar dan glitch, AudioManager untuk musik dan 4 jalur efek suara, serta SettingsManager untuk pengaturan volume dan layar penuh.
>
> Untuk memastikan tidak ada bagian yang rusak setelah perubahan terakhir, kami juga menjalankan 7 skrip pengecekan otomatis di `godot/tests/` yang menguji perpindahan antar babak, kunci brankas, hingga tercapainya kelima akhir cerita. Seluruh dokumentasi seperti diagram UML, GDD, dan artikel ilmiah juga sudah tersedia."

**Yang Ditunjuk di Layar:**
- Tabel 5 pengelola utama di sebelah kiri dan daftar 7 pengujian otomatis di sebelah kanan.

---

## Slide 13: Ringkasan Kesiapan Akhir

**Apa yang Diucapkan:**
> "Sebagai penutup, seluruh target dari empat mata kuliah di TOR sudah selesai kami kerjakan, uji, dan dokumentasikan pada versi akhir *The Lethe Protocol: Concord 2084*. Game siap untuk didemonstrasikan secara langsung dan kami persilakan apabila Bapak dan Ibu dosen memiliki pertanyaan atau masukan. Terima kasih."

**Yang Ditunjuk di Layar:**
- Rangkum singkat 4 poin mata kuliah di tengah layar sebelum masuk ke sesi demo game atau tanya jawab.
