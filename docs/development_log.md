# Catatan Perkembangan Proyek (Development Log) — KampusKu

## Log Fase Pengerjaan

### [2026-12-08] Phase 0 — Environment Analysis *(Selesai)*
- **Analisis Dokumen Resmi**:
  - Membaca dan menelaah `Instruksi Proyek Akhir - Pengembangan Aplikasi Mobile (TIN6145).pdf` (6 halaman) beserta rubrik penilaian (total bobot 100 poin).
  - Membaca dan mengekstrak ketentuan seluruh 12 modul praktikum (`Modul Pengembangan Aplikasi Mobile.pdf` / Job 1 hingga `Modul PAM#12.pdf` / Job 12), termasuk memverifikasi secara langsung isi **Job 7 (Form dan Validasi)** dan **Job 11 (REST API dan JSON)** sehingga tidak ada asumsi atau materi yang dikarang.
  - Memeriksa berkas presentasi desain kelompok sebelumnya (`Kelompok 6_Desain Lo-Fi & Hi-Fi Aplikasi Mobile.pptx`), yang mengonfirmasi NIM Mitchel Artica (`24051130090`) dan pemahaman kelompok mengenai proses Lo-Fi & Hi-Fi.
- **Pemeriksaan Toolchain**:
  - Flutter `3.47.1` (stable), Dart `3.13.1`, Android SDK `36.0.0`, OpenJDK `25.0.2`, Emulator `Pixel_10a`, Firebase CLI `15.37.0` (sudah terautentikasi dengan proyek `aplikasi-firebase-2ad25`), dan FlutterFire CLI `1.5.0` (di `%LOCALAPPDATA%\Pub\Cache\bin\flutterfire.bat`).
  - Catatan temuan: Lisensi Android SDK (`flutter doctor --android-licenses`) perlu disetujui sebelum kompilasi APK Android.
- **Verifikasi REST API Hari Libur Nasional**:
  - Menguji langsung tiga endpoint publik via HTTPS.
  - Memilih `https://tanggalmerah.upset.dev/api/holidays?year={year}` karena terbukti mengembalikan `HTTP 200 OK` dengan format JSON terstruktur (`date`, `day`, `name`, `type`), menggunakan HTTPS tanpa API key, serta memiliki data lengkap untuk tahun `2025`, `2026`, dan `2027`.

### [2026-12-08] Phase 1 — Planning & System Architecture *(Selesai)*
- Menyusun dan menyimpan seluruh dokumen perencanaan fondasi di direktori `docs/`:
  1. `docs/project_plan.md` — Rencana proyek, analisis environment, pembagian peran anggota, tahapan Phase 0–8, acceptance criteria, dan mitigasi risiko.
  2. `docs/requirements.md` — Latar belakang, prioritas MoSCoW, kebutuhan fungsional (FR-01 s.d. FR-07), diagram Use Case, dan kebutuhan non-fungsional.
  3. `docs/architecture.md` — Arsitektur berlapis (`Presentation -> Provider -> Repository -> Services`), penjelasan BaaS & Public Cloud, serta struktur folder lengkap.
  4. `docs/database_design.md` — ERD, struktur subkoleksi Cloud Firestore, rancangan `firestore.rules`, skema tabel SQLite `kampusku_cache.db`, kunci `SharedPreferences`, dan strategi sinkronisasi cache.
  5. `docs/user_flow.md` — Daftar 12 halaman, sitemap navigasi (`NavigationBar` + `AppDrawer` + *named routes*), serta diagram alur pengguna.
  6. `docs/ui_ux_design.md` — Konsep *Modern Academic Productivity*, palet warna `#254B83`, hierarki tipografi *Plus Jakarta Sans*, dan daftar komponen *reusable*.
  7. `docs/module_mapping.md` — Matriks pemetaan bukti implementasi untuk Job 1 s.d. Job 12 + Layanan Cloud & REST API.
  8. `docs/testing_report.md` — Rencana QA dan matriks 28 skenario uji berstatus awal `NOT RUN`.
  9. `docs/presentation_outline.md` — Rancangan isi dan bukti untuk 16 slide PPT proyek akhir.
- **Status Saat Ini**: Menunggu tinjauan dan persetujuan pengguna sebelum memasuki **Phase 2 (UI/UX Design)** dan implementasi kode.

### [2026-12-08] Phase 2 s.d. Phase 8 — Implementation, Verification, & Documentation *(Selesai)*
- **Phase 2 (UI/UX & Assets)**: Menghasilkan logo aplikasi (`assets/images/kampusku_logo.png`), papan Low-Fidelity Wireframe (`docs/wireframe_lofi.png`), papan High-Fidelity Mockup (`docs/mockup_hifi.png`), serta membundel 5 berkas font asli `PlusJakartaSans-*.ttf` di `assets/fonts/`.
- **Phase 3 (Foundation & Firebase)**: Menginisialisasi proyek Flutter Android (`id.ac.uny.ti.kampusku`), menghubungkan proyek Firebase melalui FlutterFire CLI (`lib/firebase_options.dart` & `google-services.json`), serta menulis `firestore.rules`.
- **Phase 4 & 5 (Core Features & Data Integration)**: Mengimplementasikan 4 class model, 6 class service (`Auth`, `Firestore`, `DatabaseService` SQLite, `PreferencesService`, `HolidayService` HTTPS, `NotificationService`), 3 repository dengan fallback offline SQLite, 5 `ChangeNotifier` provider, 12 komponen reusable widget, dan seluruh 12 halaman aplikasi.
- **Phase 6 & 7 (QA, Testing, & APK Build)**:
  - `dart format lib test`: 58 berkas rapi.
  - `flutter analyze`: `No issues found!`.
  - `flutter test`: `22/22 All tests passed!` (termasuk uji layar sempit `360x640` tanpa overflow dan uji isolasi multi-user SQLite).
  - `flutter build apk --debug`: Berhasil membangun `build\app\outputs\flutter-apk\app-debug.apk`.
- **Phase 8 (Documentation & PPT Outline)**: Memperbarui `README.md`, `docs/module_mapping.md`, `docs/testing_report.md`, dan `docs/presentation_outline.md` (16 slide lengkap).
