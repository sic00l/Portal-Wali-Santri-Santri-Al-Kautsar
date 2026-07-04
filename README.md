# Al-Kautsar Mobile - Portal Wali Santri & Santri

Aplikasi mobile berbasis **Flutter** yang dirancang khusus untuk memfasilitasi komunikasi dan integrasi informasi antara pihak Pondok Pesantren Al-Kautsar dengan wali santri serta santri secara real-time.

Aplikasi ini menggunakan desain yang bersih, elegan, dan fungsional dengan skema warna **Deep Blue & Golden Glow** (Biru Tua Kerajaan dan Emas) untuk memberikan kesan yang profesional, damai, dan tepercaya.

---

## 📸 Daftar Fitur Utama

1. **Autentikasi Pintar Multi-Role**
   - Mendukung login terpisah sebagai **Wali Santri** (untuk memantau administrasi dan belajar) atau **Santri** (untuk memantau tugas harian mereka).
   - Dilengkapi validasi form dan simulator penyimpanan status login lokal.

2. **Dashboard Ringkasan Eksekutif**
   - Menampilkan profil santri lengkap (Nama, NIS, Kelas Takhassus).
   - Widget ringkasan tagihan keuangan aktif, rata-rata nilai akademik (IP), dan persentase kehadiran.
   - Akses cepat untuk menu-menu penting.

3. **Modul Akademik & Tracker**
   - **Rapor Digital**: Detail nilai per-mata pelajaran (UTS & UAS), konversi huruf mutu (A, B, C, D, E), serta catatan/bimbingan tersendiri dari ustadz pengajar.
   - **Jadwal Kegiatan**: Rundown kegiatan harian santri dari bangun tidur fajar (Halaqah Subuh) hingga waktu istirahat malam santri dengan tampilan linimasa (timeline) yang elegan.

4. **Kalkulator & Manajemen Keuangan (Billing)**
   - Rincian tagihan berjalan (SPP bulanan, uang buku, dll.) dengan kalkulasi otomatis untuk sisa tagihan terutang.
   - **Simulasi Pembayaran**: Bottom sheet interaktif untuk melakukan transfer lewat pilihan bank (BSI Syariah, Mandiri, BRI) dan secara instan merubah status tagihan menjadi lunas.
   - **Riwayat Transaksi**: Riwayat pembayaran lunas lengkap dengan tanggal transaksi dan tombol simulasi unduh bukti bayar (invoice PDF).

5. **Portal Pengumuman & Favorit**
   - Menampilkan katalog berita kegiatan pondok dengan categorizing (Akademik, Kegiatan, Finansial, Infrastruktur).
   - Fitur pencarian cepat dan penandaan pengumuman penting (Bookmark/Favorit) yang tersimpan secara dinamis menggunakan **Provider**.

---

## 🛠️ Arsitektur Kode dan Desain

* **State Management**: Menggunakan `Provider` untuk memisahkan logika bisnis (autentikasi, filter pencarian, mutasi pembayaran lunas) dari UI layer secara reaktif.
* **Storage Cache**: Menggunakan `shared_preferences` untuk meretain status login pengguna dan penanda pengumuman favorit.
* **Design System (`lib/theme.dart`)**:
  - **Typography**: Menggunakan font dari Google Fonts (Cinzel untuk judul klasik elegan, Poppins untuk subjudul kasual, dan Inter untuk kenyamanan membaca teks konten).
  - **Styling**: Memanfaatkan drop shadows, garis tepi halus, dan glassmorphism effect (kombinasi warna semi-transparan dengan border tipis) untuk membuat UI terasa premium.

---

## 🚀 Cara Menjalankan Project

### Persyaratan Utama
1. **Flutter SDK** versi `>= 3.0.0` terpasang di komputer Anda.
2. **Android Studio** atau **VS Code** dengan ekstensi Dart & Flutter terinstal.

### Langkah-langkah
1. Clone repositori ini atau salin folder program dalam direktori Anda.
2. Buka terminal pada folder proyek ini dan jalankan perintah untuk mengunduh packages dependency:
   ```bash
   flutter pub get
   ```
3. Sambungkan perangkat Emulator Android/iOS atau USB Debugging perangkat fisik Anda, lalu jalankan aplikasi:
   ```bash
   flutter run
   ```

### Menjalankan Unit Test (Uji Coba Kode)
Untuk melakukan pengujian unit pada AppState, validasi kalkulasi keuangan, dan kecocokan rata-rata akademik, jalankan perintah berikut:
   ```bash
   flutter test
   ```

---

## 📁 Struktur Folder Proyek
```text
program/
├── .gitignore
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
├── lib/
│   ├── main.dart                  # Entrypoint & inisialisasi MaterialApp
│   ├── theme.dart                 # Tokens warna, gradient, textTheme, & glass-container
│   ├── providers/
│   │   └── app_state.dart         # Logika State Management (Auth, Tagihan, Bookmarks)
│   └── screens/
│       ├── login_screen.dart      # Form masuk akun wali & santri
│       ├── main_navigation.dart   # Bottom navigation bar controller
│       ├── dashboard_screen.dart  # Halaman beranda ringkasan
│       ├── academic_screen.dart   # Halaman rapor & linimasa kegiatan harian
│       ├── finance_screen.dart    # Halaman billing tagihan & riwayat lunas
│       └── announcements_screen.dart # Halaman berita, filter, favorit & detail
└── test/
    └── app_state_test.dart        # Unit testing fungsional sistem
```
