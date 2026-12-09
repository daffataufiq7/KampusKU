# Rencana Proyek (Project Plan) — KampusKu

## 1. Identitas Proyek

| Atribut | Detail |
| :--- | :--- |
| **Nama Aplikasi** | KampusKu |
| **Judul Proyek** | KampusKu: Jadwal dan Tugas Kuliah |
| **Tagline** | Kuliah Teratur, Tugas Terukur |
| **Konsep Aplikasi** | Personal Academic Planner |
| **Mata Kuliah** | Pengembangan Aplikasi Mobile (TIN6145) |
| **Program Studi** | S-1 Teknologi Informasi |
| **Universitas** | Universitas Negeri Yogyakarta |
| **Kelompok** | Kelompok 6 |
| **Platform Target** | Android (Flutter Stable 3.47.1 / Dart 3.13.1) |

### Anggota Kelompok 6 & Rencana Pembagian Peran
Sesuai instruksi resmi dosen (*"Semua anggota kelompok ikut menulis kode dan menyusun PPT, serta siap menjelaskan bagian mana pun dari aplikasi"*), pembagian tanggung jawab utama dirancang merata agar setiap anggota menguasai domain modul spesifik sekaligus memahami keseluruhan alur:

| Anggota | NIM | Fokus Modul & Fitur Utama |
| :--- | :--- | :--- |
| **Daffa Taufiqurahman** | 24051130086 | Arsitektur inti, Konfigurasi Firebase Auth & Firestore, Autentikasi (Splash, Login, Register, Lupa Sandi), Keamanan & Integrasi Proyek |
| **Mitchel Artica** | 24051130090 | Desain UI/UX (Design System, Tema Material 3), Dashboard Akademik, Reusable Widgets, Profil & Pengaturan (`SharedPreferences`) |
| **Angga Baihaqi** | *(Perlu konfirmasi)* | Manajemen Jadwal Kuliah (CRUD, Filter Hari, Tampilan Mingguan, Validasi Jam, Deteksi Bentrok Jadwal), Cache SQLite Jadwal |
| **Afriza Rizky Pratama** | *(Perlu konfirmasi)* | Manajemen Tugas Kuliah (CRUD, Prioritas, Pencarian & Filter, Kalkulasi Status Tenggat), Kalender Akademik, Pengingat & REST API Hari Libur |

---

## 2. Hasil Analisis Lingkungan Pengembangan (Phase 0)

Pemeriksaan lingkungan pengembangan pada mesin kerja (`Windows 11 26H2`) menghasilkan temuan aktual berikut:

| Komponen | Status | Versi / Lokasi Aktual | Catatan Teknis |
| :--- | :--- | :--- | :--- |
| **Flutter SDK** | Siap | `3.47.1` (Channel `stable`) | Terpasang di `C:\Users\ASUS\.vscode\flutter` |
| **Dart SDK** | Siap | `3.13.1` (Null Safety penuh) | Bundled bersama Flutter SDK |
| **Android SDK** | Siap (Perlu Lisensi) | API `36.0.0` / Platform `android-37.0` | `flutter doctor` melaporkan `Android license status unknown` -> perlu menjalankan `flutter doctor --android-licenses` |
| **Java / JDK** | Siap | OpenJDK `25.0.2` (Android Studio JBR) | Terdeteksi otomatis oleh Flutter toolchain |
| **Android Emulator** | Tersedia | `Pixel_10a` (Google Pixel 10a) | Siap diluncurkan via `flutter emulators --launch Pixel_10a` |
| **Firebase CLI** | Siap & Login | `15.37.0` | Sudah login; terdeteksi proyek `aplikasi-firebase-2ad25` |
| **FlutterFire CLI** | Tersedia (Belum di PATH) | `1.5.0` | Binary tersedia di `%LOCALAPPDATA%\Pub\Cache\bin\flutterfire.bat` |
| **Direktori Proyek** | Kosong | `f:\TI -K SMT 5\Pengembangan Aplikasi Mobile\KampusKU` | Siap untuk inisialisasi proyek Flutter bersih |
| **Modul Praktikum** | Lengkap (12 PDF) | Job 1 s.d. Job 12 + PDF Instruksi Proyek Akhir | Termasuk **Job 7 (Form & Validasi)** dan **Job 11 (REST API & JSON)** yang telah diverifikasi |

### Verifikasi Endpoint REST API Hari Libur Nasional Indonesia
Telah dilakukan pengujian HTTP GET langsung (`Invoke-WebRequest` / `Invoke-RestMethod`) terhadap beberapa kandidat API publik berbahasa Indonesia menggunakan HTTPS tanpa API Key:

1. **Endpoint Utama (Primary)**: `https://tanggalmerah.upset.dev/api/holidays?year={year}`
   - **Status Aktual**: `HTTP 200 OK` (HTTPS aktif, tanpa API key).
   - **Cakupan Data**: Tersedia untuk tahun `2025` (28 entri), `2026` (25 entri), dan `2027` (26 entri) — mencakup libur nasional (`"type": "holiday"`) dan cuti bersama (`"type": "leave"`), lengkap dengan tanggal (`date`) dan nama hari libur (`name`). Sangat penting karena mendukung pergantian tahun akademik `2026` ke `2027`.
2. **Endpoint Cadangan / Referensi Dokumentasi**: `https://api-harilibur.vercel.app/api?year={year}`
   - **Status Aktual**: `HTTP 200 OK` untuk `2026` (23 entri, atribut `holiday_date`, `holiday_name`, `is_national_holiday`), namun mengembalikan `[]` (kosong) untuk tahun `2027`.
3. **Keputusan Arsitektural**: Menggunakan `https://tanggalmerah.upset.dev/api/holidays?year={year}` sebagai sumber utama yang dikonfigurasi terpusat di `lib/config/api_config.dart`, dengan parser `HolidayModel.fromJson` yang memetakan `date`, `name`, dan `type == 'holiday'` ke `isNationalHoliday` secara akurat. Jika server gagal diakses, aplikasi **tidak** memalsukan data dummy, melainkan menampilkan *error state* informatif beserta tombol **Coba Lagi (Retry)**.

---

## 3. Rencana Pengerjaan Bertahap (Development Phases)

```mermaid
flowchart LR
    P0["Phase 0: Environment Analysis (Selesai)"] --> P1["Phase 1: Planning & Architecture (Selesai)"]
    P1 --> P2["Phase 2: UI/UX Design & Wireframe"]
    P2 --> P3["Phase 3: Project Foundation"]
    P3 --> P4["Phase 4: Core Features & UI"]
    P4 --> P5["Phase 5: Data & API Integration"]
    P5 --> P6["Phase 6: Quality & Polish"]
    P6 --> P7["Phase 7: Testing & Verification"]
    P7 --> P8["Phase 8: Docs, PPT & ZIP Packaging"]
```

### Detail Tahapan & Acceptance Criteria

#### Phase 0 — Environment Analysis *(Selesai)*
- **Aktivitas**: Membaca PDF instruksi dosen dan 12 modul praktikum (Job 1–12), memeriksa Flutter/Android/Firebase toolchain, serta memverifikasi endpoint REST API hari libur nasional secara langsung.
- **Acceptance Criteria**:
  - Seluruh ketentuan rubrik penilaian (bobot 100 poin) dan spesifikasi teknis minimum dipetakan.
  - Materi spesifik **Job 7 (Form, GlobalKey, Validator, Dropdown, Radio, Checkbox, Switch, DatePicker, AlertDialog, SnackBar)** dan **Job 11 (HTTP GET, Model `fromJson`, `FutureBuilder`, Loading/Empty/Error state, Retry)** teridentifikasi dari lab sheet asli.
  - Endpoint REST API terverifikasi aktif (`HTTP 200` via HTTPS).

#### Phase 1 — Planning & System Design *(Selesai — Menunggu Persetujuan)*
- **Aktivitas**: Menyusun dokumen perencanaan lengkap di `docs/` (`project_plan.md`, `requirements.md`, `architecture.md`, `database_design.md`, `user_flow.md`, `ui_ux_design.md`, `module_mapping.md`, `presentation_outline.md`, `development_log.md`).
- **Acceptance Criteria**:
  - Arsitektur berlapis (`UI -> Provider -> Repository -> Services`), skema Firestore + SQLite + SharedPreferences, daftar 12 halaman, dan matriks 12 modul praktikum terdokumentasi jelas tanpa ambiguitas.

#### Phase 2 — UI/UX Design & Design System
- **Aktivitas**: Merancang spesifikasi visual *Modern Academic Productivity*, Lo-Fi wireframe dan Hi-Fi mockup (untuk panduan implementasi sekaligus bukti Slide 4 PPT), token warna (`#254B83`, `#4F86EF`, `#F4F7FC`, dll.), tipografi *Plus Jakarta Sans*, dan spesifikasi *reusable widgets*.
- **Acceptance Criteria**:
  - Dokumen desain dan aset visual Lo-Fi / Hi-Fi tersedia serta disetujui pengguna sebelum penulisan kode fitur penuh.
  - Seluruh komponen memenuhi standar kontras, *touch target* minimal `48x48 dp`, dan bebas risiko *overflow*.

#### Phase 3 — Project Foundation
- **Aktivitas**:
  - Menjalankan `flutter create --org id.ac.uny.ti --project-name kampusku .` di direktori workspace.
  - Mengonfigurasi `pubspec.yaml` dengan paket wajib dosen (`provider`, `shared_preferences`, `sqflite`, `path`, `http`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `intl`, `table_calendar`, `google_fonts` / aset font lokal `Plus Jakarta Sans`, `flutter_local_notifications`, `timezone`).
  - Menghubungkan proyek Firebase (`flutterfire configure`) untuk menghasilkan `lib/firebase_options.dart`.
  - Membangun struktur folder `lib/`, `app_theme.dart`, `app_routes.dart`, `api_config.dart`, keempat class `models/`, serta kerangka `services/` dan `providers/`.
- **Acceptance Criteria**:
  - `flutter pub get` dan `flutter analyze` berjalan bersih (0 error).
  - Konfigurasi Firebase terhubung dan aplikasi dasar dapat menyala di emulator Android.

#### Phase 4 — Core Features Implementation
- **Aktivitas**:
  - Implementasi **Splash Screen**, **Login**, **Registrasi** (mencakup komponen form lengkap sesuai Job 7), dan **Lupa Kata Sandi**.
  - Implementasi Shell Navigasi Utama (Material 3 `NavigationBar` 5 tab + `Drawer` pendamping / navigasi terstruktur + Named Routes + pengiriman & pengembalian data antarhalaman sesuai Job 8).
  - Implementasi **Dashboard**, **Manajemen Jadwal Kuliah** (CRUD + filter hari + tampilan mingguan + validasi jam + deteksi bentrok), **Manajemen Tugas Kuliah** (CRUD + detail + pencarian + filter status/mata kuliah/prioritas + kalkulasi status dinamis), dan **Profil & Pengaturan**.
- **Acceptance Criteria**:
  - Seluruh 12 halaman berfungsi dengan alur data reaktif melalui `Provider` & `ChangeNotifier`.
  - Perubahan jadwal/tugas langsung memperbarui statistik dan daftar di Dashboard tanpa *hardcoded numbers*.

#### Phase 5 — Data Persistence, Sync & REST API Integration
- **Aktivitas**:
  - Integrasi penuh **Cloud Firestore** (`users/{uid}`, subkoleksi `schedules` dan `tasks`) beserta aturan keamanan `firestore.rules`.
  - Implementasi cache lokal **SQLite (`sqflite`)** terisolasi per `user_id` dengan strategi sinkronisasi *Firestore-first with SQLite Read-Fallback & Upsert* serta pembersihan/isolasi sesi saat berganti akun.
  - Implementasi **SharedPreferences** untuk mode tema dan preferensi pengingat.
  - Integrasi **REST API Hari Libur Nasional** (`HolidayService`, `FutureBuilder` dengan variabel `Future` di `initState()`, *timeout* 10 detik, *retry*, penanganan JSON tidak valid) pada halaman Kalender Akademik, Daftar Hari Libur, Dashboard, dan peringatan hari libur di Jadwal Kuliah.
  - Implementasi halaman **Pengingat Tenggat** (dan notifikasi lokal Android terjadwal H-1 & H-1 jam apabila fitur wajib telah stabil).
- **Acceptance Criteria**:
  - Data tersimpan di Firestore dan ter-cache di SQLite; aplikasi tetap menampilkan jadwal & tugas dari SQLite ketika koneksi dimatikan, disertai indikator mode offline yang jujur.
  - Data akun A tidak pernah bocor ke akun B.
  - Data hari libur tampil akurat dari REST API melalui HTTPS.

#### Phase 6 — Quality Improvement & Security Hardening
- **Aktivitas**: Audit validasi seluruh form, penyempurnaan *loading/empty/error states*, pengujian responsivitas layar kecil & kemunculan keyboard (`viewInsets`), penerapan `SafeArea` & `MediaQuery`, serta *refactoring* kode duplikat.
- **Acceptance Criteria**:
  - `dart format --output=none --set-exit-if-changed .` dan `flutter analyze` lulus tanpa warning/error.
  - Tidak ada *RenderFlex overflow* pada ukuran layar ponsel kecil maupun saat keyboard terbuka.

#### Phase 7 — Testing & Quality Assurance
- **Aktivitas**:
  - Menulis dan menjalankan *unit test* (validasi form, deteksi jadwal bentrok, kalkulasi status tugas mendekati tenggat/terlambat, serialisasi `fromJson`/`toMap`) serta *widget test* komponen utama menggunakan `flutter test`.
  - Membangun APK debug (`flutter build apk --debug`) dan menguji seluruh skenario pada emulator Android `Pixel_10a`.
  - Mencatat hasil pengujian nyata (`PASS`, `FAIL`, `NOT RUN`, `BLOCKED`) di `docs/testing_report.md`.
- **Acceptance Criteria**:
  - Seluruh *automated test* lulus (`flutter test` hijau).
  - Build APK berhasil dan terverifikasi berjalan stabil tanpa crash di Android.

#### Phase 8 — Documentation, PPT Evidence & Final Packaging
- **Aktivitas**:
  - Melengkapi `README.md`, `docs/module_mapping.md` (dengan referensi baris kode aktual), tangkapan layar asli di `screenshots/`, dan materi lengkap 16 slide di `docs/presentation_outline.md` (serta pembangkitan berkas `.pptx` apabila disetujui).
  - Menjalankan `flutter clean` dan menyiapkan pengemasan `TIN6145_ProyekAkhir_Kelompok6_KampusKu.zip` tanpa menyertakan `build/` maupun `.dart_tool/`.
- **Acceptance Criteria**:
  - Seluruh item pada *Definition of Done* dan rubrik dosen (100 poin) terpenuhi dengan bukti nyata.

---

## 4. Risiko Teknis dan Strategi Mitigasi

| No | Risiko Teknis | Dampak | Strategi Mitigasi |
| :- | :--- | :--- | :--- |
| 1 | **Lisensi Android SDK belum disetujui** (`Android license status unknown` pada `flutter doctor`) | Gagal melakukan build Gradle / menjalankan APK di emulator | Menjalankan `flutter doctor --android-licenses` sebelum Phase 3 build Android dimulai. |
| 2 | **Masa berlaku Test Mode Firestore habis / akses terbuka** | Error `PERMISSION_DENIED` saat demo UAS, atau celah keamanan data antar-mahasiswa | Menyediakan aturan `firestore.rules` berbasis `request.auth != null && request.auth.uid == userId` dan memandu penerapannya di Firebase Console. |
| 3 | **Ketidakcocokan versi package Flutter terbaru (`Flutter 3.47.1` / `Dart 3.13.1`)** | Konflik *dependency resolution* (mis. `table_calendar` dengan `intl`) | Memeriksa kompatibilitas versi pada `pubspec.yaml` (menggunakan referensi versi `firebase_core: ^5.2.0`, `firebase_auth: ^7.1.0`, `cloud_firestore: ^7.2.0` yang terbukti bekerja di Pertemuan 12, serta fallback widget kalender bulanan kustom apabila `table_calendar` konflik dengan `intl` terbaru). |
| 4 | **REST API publik lambat atau tidak dapat diakses saat demo** | Halaman menggantung (*infinite loading*) atau aplikasi crash | Menerapkan `.timeout(const Duration(seconds: 10))`, blok `try-catch` spesifik (`SocketException`, `TimeoutException`, `FormatException`), tampilan *Error State* yang rapi dengan tombol **Coba Lagi**, serta menyimpan cache daftar libur terakhir yang berhasil dimuat secara jujur (dengan label waktu sinkronisasi) tanpa menyamarkan data dummy. |
| 5 | **Kebocoran data cache SQLite saat berganti akun pada perangkat yang sama** | Pengguna baru melihat jadwal/tugas pengguna sebelumnya | Menambahkan kolom `user_id TEXT NOT NULL` pada setiap tabel SQLite dan selalu menyertakan klausa `WHERE user_id = ?` dengan *parameterized query* (`whereArgs: [uid]`). |
| 6 | **Pemanggilan `Future` berulang di dalam `build()` pada `FutureBuilder`** | Request HTTP terkirim puluhan kali saat layar di-rebuild (peringatan khusus di Lab Sheet Job 11) | Menyimpan objek `Future<List<HolidayModel>>` pada variabel state di dalam `initState()` dan hanya memperbaruinya lewat `setState()` saat pengguna menekan tombol *Refresh / Coba Lagi*. |
| 7 | **Izin Notifikasi Lokal pada Android 13+ (API 33+)** | Notifikasi pengingat tidak tampil di perangkat Android modern | Meminta izin `POST_NOTIFICATIONS` secara dinamis dan menangani mode *in-app reminder* sebagai fitur inti yang tetap berfungsi 100% walaupun izin sistem ditolak pengguna. |
