# Rancangan Arsitektur Perangkat Lunak — KampusKu

## 1. Pola Arsitektur Berlapis (Layered Architecture)

KampusKu menerapkan arsitektur berlapis yang bersih, modular, dan proporsional untuk skala proyek akhir mahasiswa: memisahkan logika tampilan (*Presentation*), pengelolaan state lintas halaman (*State Management*), orkestrasi sumber data (*Repository*), dan akses infrastruktur eksternal (*Services*).

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer (UI)"]
        Screens["Screens (12 Halaman)"]
        Widgets["Reusable Widgets (Cards, Badges, States, Inputs)"]
        Theme["Theme & Routing (Material 3, Named Routes)"]
    end

    subgraph StateManagement["State Management Layer"]
        AuthP["AuthProvider (ChangeNotifier)"]
        SchedP["ScheduleProvider (ChangeNotifier)"]
        TaskP["TaskProvider (ChangeNotifier)"]
        HolP["HolidayProvider (ChangeNotifier)"]
        SetP["SettingsProvider (ChangeNotifier)"]
    end

    subgraph DataLayer["Data & Repository Layer"]
        UserRepo["UserRepository"]
        SchedRepo["ScheduleRepository"]
        TaskRepo["TaskRepository"]
        Models["Data Models (User, Schedule, Task, Holiday)"]
    end

    subgraph ServiceLayer["Infrastructure & Services Layer"]
        AuthSvc["AuthService (Firebase Auth)"]
        FireSvc["FirestoreService (Cloud Firestore)"]
        DbSvc["DatabaseService (SQLite / sqflite)"]
        PrefSvc["PreferencesService (SharedPreferences)"]
        HolSvc["HolidayService (HTTP REST API)"]
        NotifSvc["NotificationService (Local Notifications)"]
    end

    Screens --> Widgets
    Screens --> AuthP & SchedP & TaskP & HolP & SetP

    AuthP --> UserRepo
    SchedP --> SchedRepo
    TaskP --> TaskRepo
    TaskP --> NotifSvc
    HolP --> HolSvc
    SetP --> PrefSvc

    UserRepo --> AuthSvc & FireSvc
    SchedRepo --> FireSvc & DbSvc
    TaskRepo --> FireSvc & DbSvc
```

---

## 2. Tanggung Jawab Setiap Lapisan

### A. Presentation Layer (`lib/screens/`, `lib/widgets/`, `lib/config/app_theme.dart`)
- Hanya bertugas merender komponen visual, menangani input form dasar (`Form`, `GlobalKey<FormState>`), dan memicu aksi pada `Provider` menggunakan `context.read<T>()` serta mendengarkan perubahan data melalui `Consumer<T>` / `context.watch<T>()`.
- **Dilarang** memanggil query SQL, instance `FirebaseFirestore`, atau `http.get` secara langsung dari dalam kode widget halaman.

### B. State Management Layer (`lib/providers/`)
- **`AuthProvider`**: Mengelola status sesi pengguna (`User?`, `UserModel?`), proses login, registrasi, edit profil, reset password, dan logout. Memberi tahu listener saat pengguna masuk/keluar sehingga data jadwal dan tugas langsung dimuat atau dibersihkan sesuai `uid`.
- **`ScheduleProvider`**: Menyimpan daftar jadwal pengguna aktif, mengelola state filter hari terpilih, menyediakan getter terurut berdasarkan jam mulai, jadwal hari ini untuk Dashboard, serta memvalidasi bentrok jadwal melalui `ScheduleConflictHelper`.
- **`TaskProvider`**: Menyimpan daftar tugas pengguna aktif, mengelola filter (status, mata kuliah, prioritas) dan kata kunci pencarian, menyediakan statistik real-time untuk Dashboard (total aktif, selesai, persentase, tugas terlambat, tenggat terdekat), serta menyinkronkan jadwal pengingat.
- **`HolidayProvider`**: Mengelola pengambilan dan cache memori data hari libur nasional per tahun dari `HolidayService`, menyediakan fungsi pencarian cepat apakah suatu tanggal merupakan hari libur nasional, serta hari libur terdekat berikutnya untuk Dashboard.
- **`SettingsProvider`**: Mengelola `ThemeMode` (Terang/Gelap/Sistem) dan preferensi pengingat (`bool isReminderEnabled`) yang terhubung langsung ke `PreferencesService`.

### C. Repository Layer (`lib/repositories/`)
Berperan sebagai *Single Source of Truth Coordinator* antara Cloud Firestore (data utama) dan SQLite (cache lokal):
- **`UserRepository`**: Mengoordinasikan autentikasi di `AuthService` dengan penyimpanan/pembaruan dokumen profil pengguna di `FirestoreService`.
- **`ScheduleRepository` & `TaskRepository`**:
  - **Saat Membaca Data (`fetchAll`)**: Mencoba mengambil data terbaru dari Cloud Firestore untuk `uid` aktif -> apabila berhasil, memperbarui tabel cache SQLite untuk `uid` tersebut (*upsert/replace*) dan mengembalikan data terbaru. Apabila gagal karena tidak ada internet / *timeout*, secara otomatis membaca dari tabel cache SQLite (`WHERE user_id = ?`) dan menandai flag `isFromCache = true` agar UI dapat memberi informasi jujur kepada pengguna tanpa crash.
  - **Saat Menambah / Mengubah / Menghapus Data (`create`, `update`, `delete`)**: Menulis perubahan ke Cloud Firestore terlebih dahulu -> setelah terkonfirmasi berhasil, langsung memperbarui baris terkait di SQLite agar cache selalu sinkron dan bebas duplikasi. Apabila sedang offline, melempar pesan kesalahan yang ramah (*"Tidak dapat menyimpan perubahan saat offline. Periksa koneksi internet Anda."*) sambil tetap menjaga data cache yang sudah ada tetap aman dibaca.

### D. Services Layer (`lib/services/`)
- **`AuthService`**: Pembungkus `FirebaseAuth.instance` beserta penerjemah `FirebaseAuthException` ke pesan Bahasa Indonesia yang jelas.
- **`FirestoreService`**: Mengelola referensi dokumen `users/{uid}`, subkoleksi `users/{uid}/schedules/{scheduleId}`, dan `users/{uid}/tasks/{taskId}`.
- **`DatabaseService`**: Singleton pengelola koneksi SQLite (`kampusku_cache.db`) menggunakan `sqflite` dan `path`, lengkap dengan *parameterized queries*.
- **`PreferencesService`**: Pembungkus `SharedPreferences` untuk membaca dan menulis pengaturan aplikasi.
- **`HolidayService`**: Klien HTTP menggunakan package `http` menuju endpoint di `ApiConfig`, lengkap dengan `.timeout(const Duration(seconds: 10))`, pemeriksaan `statusCode == 200`, `jsonDecode`, dan konversi ke `List<HolidayModel>`.
- **`NotificationService`**: Pengelola penjadwalan dan pembatalan notifikasi lokal Android berbasis zona waktu perangkat.

---

## 3. Model Layanan & Deployment Cloud (Materi Slide 6 PPT)

Sesuai ketentuan instruksi dosen untuk penjelasan arsitektur cloud:
- **Cloud Service Model**: **Backend as a Service (BaaS)** melalui **Google Firebase** (`Firebase Authentication` & `Cloud Firestore`). Tim pengembang tidak perlu mengelola kode server backend sendiri (seperti Express.js/Laravel) atau mengonfigurasi sistem operasi server (IaaS), melainkan langsung mengonsumsi layanan autentikasi dan basis data NoSQL dokumen yang dikelola penuh oleh Google melalui SDK klien Flutter.
- **Cloud Deployment Model**: **Public Cloud**. Infrastruktur Firebase dan REST API Hari Libur Nasional di-hosting pada infrastruktur komputasi awan publik yang dikelola penyedia layanan dan diakses secara aman oleh klien Android melalui jaringan internet publik menggunakan enkripsi **HTTPS / TLS**.
- **Alasan Pemilihan**: Mempercepat waktu pengembangan aplikasi mobile, menyediakan autentikasi standar industri yang aman, mendukung sinkronisasi lintas perangkat secara *real-time*, memiliki kuota gratis (*Spark Plan*) yang memadai untuk proyek akademik, dan terintegrasi resmi dengan ekosistem Flutter melalui FlutterFire.

---

## 4. Rancangan Struktur Folder Proyek

```text
KampusKU/
├── android/
├── assets/
│   ├── images/
│   │   └── kampusku_logo.png
│   ├── icons/
│   └── fonts/
│       ├── PlusJakartaSans-Regular.ttf
│       ├── PlusJakartaSans-Medium.ttf
│       ├── PlusJakartaSans-SemiBold.ttf
│       └── PlusJakartaSans-Bold.ttf
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── config/
│   │   ├── api_config.dart
│   │   ├── app_routes.dart
│   │   └── app_theme.dart
│   ├── models/
│   │   ├── holiday_model.dart
│   │   ├── schedule_model.dart
│   │   ├── task_model.dart
│   │   └── user_model.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── holiday_provider.dart
│   │   ├── schedule_provider.dart
│   │   ├── settings_provider.dart
│   │   └── task_provider.dart
│   ├── repositories/
│   │   ├── schedule_repository.dart
│   │   ├── task_repository.dart
│   │   └── user_repository.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── database_service.dart
│   │   ├── firestore_service.dart
│   │   ├── holiday_service.dart
│   │   ├── notification_service.dart
│   │   └── preferences_service.dart
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── splash_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   └── register_screen.dart
│   │   ├── main/
│   │   │   └── main_navigation_screen.dart
│   │   ├── dashboard/
│   │   │   └── dashboard_screen.dart
│   │   ├── schedule/
│   │   │   ├── schedule_list_screen.dart
│   │   │   └── schedule_form_screen.dart
│   │   ├── task/
│   │   │   ├── task_list_screen.dart
│   │   │   ├── task_form_screen.dart
│   │   │   └── task_detail_screen.dart
│   │   ├── calendar/
│   │   │   └── academic_calendar_screen.dart
│   │   ├── reminder/
│   │   │   └── reminder_screen.dart
│   │   └── profile/
│   │       └── profile_screen.dart
│   ├── widgets/
│   │   ├── app_drawer.dart
│   │   ├── confirm_dialog.dart
│   │   ├── custom_button.dart
│   │   ├── custom_text_field.dart
│   │   ├── empty_state.dart
│   │   ├── error_state.dart
│   │   ├── holiday_banner.dart
│   │   ├── loading_state.dart
│   │   ├── priority_badge.dart
│   │   ├── schedule_card.dart
│   │   ├── stat_summary_card.dart
│   │   └── task_card.dart
│   └── utils/
│       ├── app_constants.dart
│       ├── date_helper.dart
│       ├── schedule_conflict_helper.dart
│       └── validators.dart
├── test/
│   ├── models_serialization_test.dart
│   ├── schedule_conflict_test.dart
│   ├── task_status_test.dart
│   ├── validators_test.dart
│   └── widget_test.dart
├── screenshots/
├── docs/
│   ├── architecture.md
│   ├── database_design.md
│   ├── development_log.md
│   ├── module_mapping.md
│   ├── presentation_outline.md
│   ├── project_plan.md
│   ├── requirements.md
│   ├── testing_report.md
│   ├── ui_ux_design.md
│   └── user_flow.md
├── firestore.rules
├── pubspec.yaml
└── README.md
```
