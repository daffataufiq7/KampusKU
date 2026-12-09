# Laporan Pengujian & Quality Assurance — KampusKu

Dokumen ini mencatat hasil pengujian aktual yang telah dijalankan pada proyek **KampusKu: Jadwal dan Tugas Kuliah** sesuai ketentuan jaminan mutu perangkat lunak (tanpa hasil pengujian fiktif).

---

## 1. Pemeriksaan Kualitas Kode, Pengujian Otomatis, & Build APK Android

| Pemeriksaan | Perintah Eksekusi | Status Aktual | Bukti & Catatan Hasil |
| :--- | :--- | :---: | :--- |
| Resolusi Dependensi | `flutter pub get` | `PASS` | Seluruh dependensi (`provider`, `shared_preferences`, `sqflite`, `http`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `intl`, `table_calendar`, `flutter_local_notifications`, `timezone`) berhasil disinkronkan. |
| Format Kode Standar | `dart format lib test` | `PASS` | 58 berkas Dart terformat konsisten tanpa pelanggaran gaya. |
| Analisis Statis Dart | `flutter analyze` | `PASS` | **`No issues found!`** (0 error, 0 warning, 0 lint info). |
| Automated Unit & Widget Test | `flutter test` | `PASS` | **`22/22 tests passed!`** Mencakup unit test validator, deteksi bentrok jadwal, kalkulasi status tugas dinamis, serialisasi model, isolasi cache SQLite multi-user, persistensi `SharedPreferences`, HTTP REST API parser, serta uji anti-overflow layar kecil `360x640`. |
| Kompilasi APK Android | `flutter build apk --debug` | `PASS` | **`Built build\app\outputs\flutter-apk\app-debug.apk`** berhasil dikompilasi penuh melalui Gradle (`compileSdk = 37`, Core Library Desugaring aktif). |

### Kendala Teknis Nyata yang Ditemukan & Solusinya (Bahan Slide 15 PPT)
1. **Konflik Tipe `TextTheme` pada `google_fonts 9.0.0` di Flutter 3.47**:
   - *Akar Masalah*: `google_fonts 9.0.0` mengekspor `TextTheme` dari paket internal `material_ui` yang berbeda referensi dengan `TextTheme` bawaan `flutter/material.dart`.
   - *Solusi*: Mengunduh dan membundel langsung 5 bobot berkas font asli **`PlusJakartaSans-*.ttf`** ke `assets/fonts/` dan mendaftarkannya pada `pubspec.yaml` -> lebih cepat, 100% bekerja saat offline, dan bebas konflik tipe.
2. **Overflow Horizontal 209px pada Baris Tautan Bawah Login di Layar Sempit (`360x640`)**:
   - *Akar Masalah*: Widget `Row` untuk teks *"Belum memiliki akun? Daftar Sekarang"* meluber pada viewport sempit saat diuji dengan `WidgetTester` `360x640`.
   - *Solusi*: Mengganti `Row` dengan `Wrap(alignment: WrapAlignment.center)` pada `LoginScreen` dan `RegisterScreen`, lalu memverifikasi seluruh layar utama bebas `RenderFlex overflow`.
3. **Error Gradle Kotlin Incremental Cache Lintas Partisi (`C:` vs `F:`) & SDK 37**:
   - *Akar Masalah*: Pub cache berada di drive `C:` sedangkan proyek berada di drive `F:`, memicu `IllegalArgumentException: this and base files have different roots` pada Kotlin compiler daemon, serta `flutter_local_notifications` membutuhkan `compileSdk = 37`.
   - *Solusi*: Menetapkan `compileSdk = 37` di `android/app/build.gradle.kts` serta menambahkan `kotlin.incremental=false` pada `android/gradle.properties`. Build APK langsung lulus bersih.

---

## 2. Matriks Skenario Pengujian Fungsional & Non-Fungsional

Status menggunakan definisi jujur:
- **`PASS`**: Terverifikasi lulus melalui eksekusi pengujian otomatis (`flutter test`), analisis statis, verifikasi HTTP endpoint langsung, atau kompilasi APK.
- **`NOT RUN` (Siap Uji Manual Emulator/Perangkat)**: Membutuhkan interaksi langsung dengan akun live Firebase Auth & Cloud Firestore pada emulator `Pixel_10a` / ponsel Android pengguna.

### A. Autentikasi (Firebase Auth)
| ID | Skenario Uji | Metode Verifikasi | Status |
| :- | :--- | :--- | :---: |
| TC-AUTH-01 | Validasi form Login & Registrasi saat input kosong | Widget Test (`test/widget_test.dart`) | `PASS` |
| TC-AUTH-02 | Penolakan format email tidak valid & NIM non-angka | Unit Test (`test/validators_test.dart`) | `PASS` |
| TC-AUTH-03 | Penolakan konfirmasi kata sandi yang tidak cocok | Unit Test (`test/validators_test.dart`) | `PASS` |
| TC-AUTH-04 | Registrasi akun live ke Firebase Auth & simpan profil `users/{uid}` tanpa password | Uji Manual Emulator + Firebase Console | `NOT RUN` |
| TC-AUTH-05 | Login akun terdaftar, Logout dengan konfirmasi, & persistensi sesi Splash Screen | Uji Manual Emulator | `NOT RUN` |

### B. Manajemen Jadwal Kuliah
| ID | Skenario Uji | Metode Verifikasi | Status |
| :- | :--- | :--- | :---: |
| TC-SCH-01 | Validasi jam selesai harus lebih besar dari jam mulai (`endTime > startTime`) | Unit Test (`test/validators_test.dart`) | `PASS` |
| TC-SCH-02 | Deteksi jadwal kuliah yang beririsan waktu pada hari yang sama | Unit Test (`test/schedule_conflict_test.dart`) | `PASS` |
| TC-SCH-03 | Pengecualian jadwal diri sendiri saat mode Edit Jadwal (`excludeScheduleId`) | Unit Test (`test/schedule_conflict_test.dart`) | `PASS` |
| TC-SCH-04 | Render halaman Daftar Jadwal & Form Jadwal tanpa error/overflow | Widget Test (`test/widget_test.dart`) | `PASS` |
| TC-SCH-05 | CRUD Jadwal live tersinkron ke Cloud Firestore & Dashboard | Uji Manual Emulator | `NOT RUN` |

### C. Manajemen Tugas Kuliah & Pengingat
| ID | Skenario Uji | Metode Verifikasi | Status |
| :- | :--- | :--- | :---: |
| TC-TSK-01 | Kalkulasi dinamis status *Mendekati Tenggat* (`<= 48 jam`) & *Terlambat* | Unit Test (`test/task_status_test.dart`) | `PASS` |
| TC-TSK-02 | Prioritas status *Selesai* tetap terjaga walaupun waktu tenggat sudah lewat | Unit Test (`test/task_status_test.dart`) | `PASS` |
| TC-TSK-03 | Render `TaskCard` (badge status, prioritas, interaksi `Checkbox` selesai) | Widget Test (`test/widget_test.dart`) | `PASS` |
| TC-TSK-04 | Render Daftar Tugas, Form Tugas, Detail Tugas, & Pengingat Tenggat | Widget Test (`test/widget_test.dart`) | `PASS` |
| TC-TSK-05 | CRUD Tugas live ke Cloud Firestore & penjadwalan notifikasi lokal Android | Uji Manual Emulator | `NOT RUN` |

### D. Backend, Cache Lokal SQLite, dan SharedPreferences
| ID | Skenario Uji | Metode Verifikasi | Status |
| :- | :--- | :--- | :---: |
| TC-DAT-01 | Serialisasi `ScheduleModel` & `TaskModel` (`bool <-> 0/1`) ke SQLite | Unit Test (`test/models_serialization_test.dart`) | `PASS` |
| TC-DAT-02 | Cache SQLite bekerja & terisolasi ketat antar-pengguna (`user_A` vs `user_B`) | Integration/FFI SQLite Test (`test/local_storage_test.dart`) | `PASS` |
| TC-DAT-03 | Persistensi mode tema & pengaturan pengingat di `SharedPreferences` | Unit Test (`test/local_storage_test.dart`) | `PASS` |
| TC-DAT-04 | Aturan keamanan `firestore.rules` menolak akses lintas UID & field `password` | Inspeksi Kode (`firestore.rules`) | `PASS` |

### E. Integrasi REST API Hari Libur Nasional
| ID | Skenario Uji | Metode Verifikasi | Status |
| :- | :--- | :--- | :---: |
| TC-API-01 | Verifikasi aksesibilitas live endpoint HTTPS `tanggalmerah.upset.dev` (2025–2027) | Live HTTPS Request Test (`HTTP 200 OK`) | `PASS` |
| TC-API-02 | Parsing JSON respons API ke `List<HolidayModel>` (`fromJson`) | Unit Test (`test/models_serialization_test.dart`) | `PASS` |
| TC-API-03 | Penanganan error HTTP `500` dan format JSON rusak tanpa crash | Unit Test (`test/models_serialization_test.dart`) | `PASS` |

### F. UI/UX & Responsivitas
| ID | Skenario Uji | Metode Verifikasi | Status |
| :- | :--- | :--- | :---: |
| TC-UI-01 | Pengujian anti-overflow layar ponsel kecil (`360x640 dp`) di seluruh halaman utama | Widget Test (`test/widget_test.dart`) | `PASS` |
| TC-UI-02 | Tampilan `EmptyState` & aksi callback saat belum ada jadwal/tugas | Widget Test (`test/widget_test.dart`) | `PASS` |
