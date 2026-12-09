# KampusKu: Jadwal dan Tugas Kuliah

> **Tagline:** *"Kuliah Teratur, Tugas Terukur"*  
> **Proyek Akhir Mata Kuliah Pengembangan Aplikasi Mobile (TIN6145)**  
> Program Studi S-1 Teknologi Informasi — Fakultas Teknik — Universitas Negeri Yogyakarta

---

## 1. Deskripsi Aplikasi

**KampusKu** adalah aplikasi asisten akademik pribadi (*Personal Academic Planner*) berbasis Android yang dirancang untuk membantu mahasiswa mengelola jadwal perkuliahan mingguan, mencatat dan memprioritaskan tugas kuliah, memantau progres penyelesaian tugas, memperoleh pengingat tenggat waktu, serta melihat integrasi agenda perkuliahan dengan **Hari Libur Nasional Indonesia** dalam satu kalender akademik terpadu.

---

## 2. Identitas Kelompok 6

| Nama Anggota | NIM | Peran & Kontribusi Modul |
| :--- | :--- | :--- |
| **Daffa Taufiqurahman** | `24051130086` | Software Architecture, Firebase Authentication, Cloud Firestore, Security Rules, Integrasi Sistem |
| **Mitchel Artica** | `24051130090` | UI/UX Design (*Modern Academic Productivity*), Dashboard Akademik, Reusable Widgets, Profil & `SharedPreferences` |
| **Angga Baihaqi** | Anggota Kelompok 6 | Manajemen Jadwal Kuliah (CRUD, Filter Hari, Tampilan Mingguan, Validasi Jam, Deteksi Bentrok), Cache SQLite |
| **Afriza Rizky Pratama** | Anggota Kelompok 6 | Manajemen Tugas Kuliah (CRUD, Prioritas, Pencarian & Filter, Status Dinamis), Kalender Akademik, Pengingat & REST API Hari Libur |

---

## 3. Daftar Fitur Utama

1. **Splash Screen & Persistensi Sesi**: Memeriksa status login Firebase Authentication secara instan dan mengarahkan ke Dashboard atau Login.
2. **Autentikasi Mahasiswa (Firebase Auth + Firestore)**:
   - Login Email & Kata Sandi dengan tombol tampilkan/sembunyikan sandi dan fitur **Lupa Kata Sandi** (`sendPasswordResetEmail`).
   - Registrasi lengkap (Nama, NIM, Dropdown Program Studi, Email, Kata Sandi, Konfirmasi Kata Sandi, Persetujuan) yang menyimpan profil ke koleksi `users/{uid}` di Cloud Firestore **tanpa menyimpan kata sandi**.
3. **Dashboard Akademik Real-Time**:
   - Sapaan dinamis sesuai waktu (Pagi/Siang/Sore/Malam), tanggal hari ini, dan *progress bar* persentase penyelesaian tugas.
   - 4 Kartu statistik nyata (Kuliah Hari Ini, Tugas Aktif, Tugas Selesai, Persentase Penyelesaian).
   - Daftar jadwal kuliah hari ini, peringatan tugas terlambat, tenggat tugas terdekat, info Hari Libur Nasional mendatang, dan tombol *Quick Action*.
4. **Manajemen Jadwal Kuliah (CRUD + Deteksi Bentrok)**:
   - Tambah, lihat detail, ubah, dan hapus jadwal mingguan berulang dengan dialog konfirmasi.
   - Filter per hari (Senin–Minggu) serta mode tampilan **Jadwal Mingguan** terurut jam mulai.
   - Validasi `jam selesai > jam mulai`, deteksi otomatis jadwal kuliah yang bertabrakan di hari yang sama, serta penanda peringatan apabila hari perkuliahan bertepatan dengan Hari Libur Nasional (tanpa menghapus jadwal).
5. **Manajemen Tugas Kuliah (CRUD + Status Dinamis)**:
   - Tambah, lihat halaman Detail Tugas, edit, hapus dengan konfirmasi, serta centang selesai / kembalikan ke belum selesai.
   - Tingkat prioritas (**Rendah**, **Sedang**, **Tinggi**) dan kalkulasi status dinamis (**Belum Selesai**, **Mendekati Tenggat** `<= 48 jam`, **Terlambat**, **Selesai**) dengan kombinasi ikon + teks + warna.
   - Pencarian kata kunci serta filter multi-kriteria (status, prioritas, mata kuliah).
6. **Kalender Akademik & REST API Hari Libur Nasional**:
   - Kalender bulanan interaktif (`TableCalendar`) yang memadukan penanda Jadwal Kuliah, Tenggat Tugas, dan Hari Libur Nasional Indonesia beserta tombol kembali ke hari ini.
   - Tab Daftar Hari Libur Nasional menggunakan `FutureBuilder` + package `http` (HTTPS) lengkap dengan *loading*, *error state*, *timeout*, dan tombol **Coba Lagi (Retry)**.
7. **Pengingat Tenggat & Notifikasi Lokal**:
   - Pengelompokan tugas mendesak (Terlambat, Jatuh Tempo Hari Ini, Jatuh Tempo Besok, 7 Hari Mendatang) dan *badge* indikator jumlah tugas mendesak pada ikon lonceng Dashboard.
   - Penjadwalan notifikasi lokal Android (`flutter_local_notifications`) untuk H-1 dan 1 jam sebelum tenggat yang otomatis dibatalkan saat tugas selesai/dihapus.
8. **Profil & Pengaturan**:
   - Avatar inisial, informasi akademik mahasiswa, Edit Profil ke Cloud Firestore, statistik akademik, pengaturan **Tema Gelap (Dark Mode)** dan **Pengingat** berbasis `SharedPreferences`, serta Logout dengan konfirmasi.

---

## 4. Technology Stack & Arsitektur

### Stack Teknologi
- **Framework & Bahasa**: Flutter Stable (`3.47.x`), Dart (`3.13.x`) dengan *Sound Null Safety*, Material Design 3
- **State Management**: `provider` & `ChangeNotifier`
- **Cloud Backend (BaaS - Public Cloud)**: `firebase_core`, `firebase_auth`, `cloud_firestore`
- **Penyimpanan Lokal**: `sqflite` + `path` (cache relasional terisolasi per `uid`) & `shared_preferences` (pengaturan aplikasi)
- **Networking & REST API**: `http` (HTTPS + JSON parsing + timeout)
- **UI & Utilitas**: `table_calendar`, `intl`, `google_fonts` (*Plus Jakarta Sans*), `flutter_local_notifications`, `timezone`

### Arsitektur Berlapis
```text
Presentation (Screens & Reusable Widgets)
        ↓  Consumer / context.watch / context.read
State Management (AuthProvider, ScheduleProvider, TaskProvider, HolidayProvider, SettingsProvider)
        ↓
Repository Layer (UserRepository, ScheduleRepository, TaskRepository)
        ↓
Services Layer (AuthService, FirestoreService, DatabaseService, PreferencesService, HolidayService, NotificationService)
```

---

## 5. Prasyarat & Langkah Konfigurasi

### A. Prasyarat Instalasi
- Flutter SDK versi stabil (`>= 3.24.0`, diuji pada `3.47.1`) dan Dart SDK dengan null safety.
- Android SDK (API 34–36), JDK 17+, serta Emulator Android atau perangkat Android fisik dengan koneksi internet.

### B. Konfigurasi Firebase
Berkas konfigurasi klien Android (`lib/firebase_options.dart` dan `android/app/google-services.json`) telah disertakan sesuai ketentuan proyek akhir agar aplikasi dapat langsung dijalankan oleh dosen penguji setelah `flutter pub get`.

Apabila ingin menghubungkan ulang ke proyek Firebase milik sendiri:
1. Buat proyek di [Firebase Console](https://console.firebase.google.com/).
2. Aktifkan **Authentication -> Sign-in method -> Email/Password**.
3. Buat database **Cloud Firestore** dan terapkan aturan keamanan dari berkas [`firestore.rules`](firestore.rules) agar setiap pengguna hanya dapat mengakses dokumen `users/{uid}` miliknya sendiri.
4. Jalankan perintah:
   ```bash
   flutterfire configure --platforms=android
   ```

### C. Konfigurasi REST API Hari Libur Nasional
- Seluruh konfigurasi endpoint dipusatkan pada [`lib/config/api_config.dart`](lib/config/api_config.dart).
- Endpoint utama: `https://tanggalmerah.upset.dev/api/holidays?year={year}` (**HTTPS**, publik, **tidak memerlukan API Key**).
- Apabila di masa depan mengganti ke penyedia API yang membutuhkan kunci rahasia, jangan menuliskan kunci di dalam source code; jalankan dengan `--dart-define=HOLIDAY_API_KEY=kunci_anda`.

---

## 6. Cara Menjalankan Aplikasi

1. Masuk ke folder proyek dan unduh seluruh paket dependensi:
   ```bash
   flutter pub get
   ```
2. Pastikan emulator Android menyala atau ponsel Android terhubung (`flutter devices`), lalu jalankan aplikasi:
   ```bash
   flutter run
   ```
3. Untuk menjalankan pengujian otomatis (Unit Test, Local Storage Test, REST API Test, dan Widget Test):
   ```bash
   flutter analyze
   flutter test
   ```
4. Untuk membangun berkas instalasi APK Android:
   ```bash
   flutter build apk --debug
   ```

### Akun Uji / Pengujian Cepat
Penguji dapat langsung menekan **"Daftar Sekarang"** pada halaman Login untuk mendaftarkan akun baru (misalnya menggunakan email kampus dan password minimal 6 karakter), atau menggunakan akun uji yang didemokan saat presentasi kelompok.

---

## 7. Struktur Folder Proyek

```text
KampusKU/
├── android/                  # Konfigurasi platform Android & Gradle
├── assets/images/            # Logo dan aset visual KampusKu
├── docs/                     # Dokumentasi rekayasa perangkat lunak, Lo-Fi/Hi-Fi, & kerangka PPT
├── lib/
│   ├── main.dart             # Entry point, inisialisasi Firebase/Intl, MultiProvider, MaterialApp
│   ├── firebase_options.dart # Konfigurasi klien FlutterFire
│   ├── config/               # api_config.dart, app_routes.dart, app_theme.dart
│   ├── models/               # user_model.dart, schedule_model.dart, task_model.dart, holiday_model.dart
│   ├── providers/            # 5 class ChangeNotifier (Auth, Schedule, Task, Holiday, Settings)
│   ├── repositories/         # Koordinasi Cloud Firestore & fallback cache SQLite
│   ├── services/             # Auth, Firestore, SQLite DatabaseService, Preferences, Holiday HTTP, Notification
│   ├── screens/              # 12 halaman aplikasi (auth, main, dashboard, schedule, task, calendar, reminder, profile)
│   ├── widgets/              # Reusable UI components (ScheduleCard, TaskCard, PriorityBadge, States, dll.)
│   └── utils/                # app_constants.dart, date_helper.dart, validators.dart, schedule_conflict_helper.dart
├── screenshots/              # Tangkapan layar halaman utama aplikasi
├── test/                     # Unit tests, SQLite/SharedPreferences tests, HTTP API tests, & Widget tests
├── firestore.rules           # Aturan keamanan Cloud Firestore berbasis kepemilikan UID
└── pubspec.yaml              # Daftar dependensi resmi proyek
```

---

## 8. Pemetaan Modul Praktikum (Job 1 – Job 12)

Rincian lengkap tersedia pada [`docs/module_mapping.md`](docs/module_mapping.md). Ringkasan lokasi bukti di dalam kode:

| Modul | Bukti File Utama | Halaman Terkait |
| :--- | :--- | :--- |
| **Job 1: Pengenalan Flutter** | `lib/main.dart`, struktur `lib/*`, `README.md` | Seluruh aplikasi Android |
| **Job 2: Dasar Dart** | `lib/utils/date_helper.dart`, `lib/utils/validators.dart`, `lib/utils/schedule_conflict_helper.dart` | Validasi, Jadwal, Tugas |
| **Job 3: OOP & Async Dart** | `lib/models/*.dart`, `lib/services/*.dart` (`Future`, `async`/`await`, `try-catch`) | Seluruh alur data |
| **Job 4: Widget Flutter** | `lib/screens/auth/splash_screen.dart`, `login_screen.dart` (`MaterialApp`, `Scaffold`, `AppBar`, `Image`, Button) | Splash, Login, Profil |
| **Job 5: Layout Dasar** | `lib/screens/dashboard/dashboard_screen.dart` (`Row`, `Column`, `Container`, `Padding`, `Expanded`, `Stack`) | Beranda (Dashboard) |
| **Job 6: Responsif & Reusable** | `lib/widgets/schedule_card.dart`, `task_card.dart`, `priority_badge.dart`, `MediaQuery`, `SafeArea` | Dashboard, Jadwal, Tugas |
| **Job 7: Form & Validasi** | `lib/screens/auth/register_screen.dart`, `schedule_form_screen.dart`, `task_form_screen.dart` (`Form`, `GlobalKey`, `Dropdown`, `RadioGroup`, `Checkbox`, `Switch`, `DatePicker`, `AlertDialog`, `SnackBar`) | Registrasi, Form Jadwal, Form Tugas, Profil |
| **Job 8: Navigasi Multi-Halaman** | `lib/config/app_routes.dart`, `lib/screens/main/main_navigation_screen.dart`, `lib/widgets/app_drawer.dart` (12 halaman, *named routes*, kirim/kembali data, `NavigationBar` + `Drawer`) | Seluruh 12 halaman |
| **Job 9: State Management** | `lib/providers/*.dart` (`ChangeNotifier`, `MultiProvider`, `Consumer`, `context.watch`/`read`) | Pembaruan lintas halaman |
| **Job 10: Penyimpanan Lokal** | `lib/services/preferences_service.dart` (`SharedPreferences`), `lib/services/database_service.dart` (`sqflite`) | Cache Offline & Pengaturan |
| **Job 11: REST API & JSON** | `lib/config/api_config.dart`, `lib/models/holiday_model.dart`, `lib/services/holiday_service.dart`, `lib/screens/calendar/academic_calendar_screen.dart` (`http`, `fromJson`, `FutureBuilder`) | Kalender Akademik & Daftar Hari Libur |
| **Job 12: Auth & Firebase** | `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `firestore.rules` | Login, Registrasi, Profil, CRUD Cloud |

---

## 9. Rancangan Antarmuka & Dokumentasi Tambahan

- Low-Fidelity Wireframe: [`docs/wireframe_lofi.png`](docs/wireframe_lofi.png)
- High-Fidelity Mockup: [`docs/mockup_hifi.png`](docs/mockup_hifi.png)
- Dokumentasi lengkap perancangan & pengujian tersedia di dalam folder [`docs/`](docs/):
  - [`docs/project_plan.md`](docs/project_plan.md)
  - [`docs/requirements.md`](docs/requirements.md)
  - [`docs/architecture.md`](docs/architecture.md)
  - [`docs/database_design.md`](docs/database_design.md)
  - [`docs/user_flow.md`](docs/user_flow.md)
  - [`docs/ui_ux_design.md`](docs/ui_ux_design.md)
  - [`docs/module_mapping.md`](docs/module_mapping.md)
  - [`docs/testing_report.md`](docs/testing_report.md)
  - [`docs/presentation_outline.md`](docs/presentation_outline.md)

---

## 10. Keterbatasan Aplikasi Saat Ini

1. **Strategi Offline Read-Only Cache**: Saat tidak ada koneksi internet, pengguna tetap dapat membaca seluruh jadwal dan tugas yang telah ter-cache di SQLite dengan aman, namun penambahan/pengubahan/penghapusan data baru memerlukan koneksi internet aktif ke Cloud Firestore agar tidak terjadi konflik sinkronisasi data.
2. **Ketergantungan Ketersediaan API Publik**: Data hari libur nasional bergantung pada layanan publik `https://tanggalmerah.upset.dev`; apabila server eksternal mengalami gangguan, aplikasi menampilkan halaman *Error State* yang jujur dengan tombol **Coba Lagi** tanpa menyamarkan data palsu.

---

## 11. Daftar Referensi & Sumber Eksternal

- Dokumentasi Resmi Flutter & Material 3: https://docs.flutter.dev
- Dokumentasi Resmi Dart Language: https://dart.dev/language
- Dokumentasi Resmi FlutterFire (Firebase Auth & Cloud Firestore): https://firebase.google.com/docs/flutter/setup
- Package `provider`: https://pub.dev/packages/provider
- Package `sqflite`: https://pub.dev/packages/sqflite
- Package `shared_preferences`: https://pub.dev/packages/shared_preferences
- Package `http`: https://pub.dev/packages/http
- Package `table_calendar`: https://pub.dev/packages/table_calendar
- Package `flutter_local_notifications`: https://pub.dev/packages/flutter_local_notifications
- Public REST API Hari Libur Nasional Indonesia: https://tanggalmerah.upset.dev
- Lab Sheet Praktikum Pengembangan Aplikasi Mobile (TIN6145) Job 1 s.d. Job 12 — Fakultas Teknik Universitas Negeri Yogyakarta (Disusun oleh Dzul Fadli Rahman, M.Sc.).
