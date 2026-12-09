# Materi Lengkap Presentasi 16 Slide — KampusKu (Kelompok 6)

Dokumen ini berisi naskah siap salin, referensi file, potongan kode kunci, dan daftar aset visual untuk menyusun **`TIN6145_ProyekAkhir_Kelompok6_KampusKu.pptx`** sesuai urutan 16 slide resmi dosen.

---

### Slide 1 — Judul, Kelompok, Nama & NIM Anggota
- **Judul Utama**: **KampusKu: Jadwal dan Tugas Kuliah**
- **Tagline**: *"Kuliah Teratur, Tugas Terukur"*
- **Mata Kuliah**: Pengembangan Aplikasi Mobile (TIN6145) — S-1 Teknologi Informasi, Universitas Negeri Yogyakarta
- **Kelompok 6**:
  1. Daffa Taufiqurahman (`24051130086`)
  2. Mitchel Artica (`24051130090`)
  3. Angga Baihaqi *(Lengkapi NIM pada slide)*
  4. Afriza Rizky Pratama *(Lengkapi NIM pada slide)*
- **Visual**: Logo aplikasi [`assets/images/kampusku_logo.png`](../assets/images/kampusku_logo.png).

---

### Slide 2 — Latar Belakang, Masalah, dan Tujuan
- **Permasalahan Mahasiswa**:
  1. Jadwal perkuliahan tersebar di berbagai dokumen dan grup chat.
  2. Sering lupa tenggat waktu (*deadline*) pengumpulan tugas.
  3. Kesulitan menentukan prioritas pengerjaan saat tugas menumpuk.
  4. Tidak adanya pemantauan persentase progres penyelesaian tugas yang terpusat.
  5. Kalender perkuliahan terpisah dari informasi tanggal merah / Hari Libur Nasional.
- **Tujuan Aplikasi**: Menyediakan asisten akademik pribadi (*Personal Academic Planner*) berbasis Android yang menyatukan jadwal mingguan, manajemen tugas berprioritas, pengingat tenggat, dan kalender hari libur nasional secara real-time dan tahan kondisi koneksi terbatas.

---

### Slide 3 — Daftar Fitur dan Pembagian Tugas Anggota
- **Fitur Utama**: Autentikasi Firebase, Dashboard Statistik Real-Time, CRUD Jadwal + Deteksi Bentrok, CRUD Tugas + Filter/Prioritas/Status Dinamis, Kalender Akademik + REST API Hari Libur Nasional, Pengingat Tenggat + Notifikasi Lokal, Profil & Pengaturan Tema (`SharedPreferences`).
- **Pembagian Peran Kelompok 6**:
  - **Daffa Taufiqurahman**: Arsitektur proyek, Firebase Auth, Cloud Firestore, `firestore.rules`, integrasi sistem.
  - **Mitchel Artica**: Desain Lo-Fi & Hi-Fi, Tema Material 3 (`app_theme.dart`), Dashboard, Reusable Widgets, Profil & `SharedPreferences`.
  - **Angga Baihaqi**: CRUD Jadwal Kuliah, tampilan mingguan, validasi jam & deteksi bentrok (`schedule_conflict_helper.dart`), cache SQLite (`database_service.dart`).
  - **Afriza Rizky Pratama**: CRUD Tugas Kuliah, kalkulasi status dinamis, Kalender Akademik (`table_calendar`), Pengingat Tenggat, & REST API Hari Libur (`holiday_service.dart`).

---

### Slide 4 — Rancangan Antarmuka: Low-Fidelity & High-Fidelity
- **Aset Siap Pakai**:
  - Gambar Kiri (Lo-Fi Wireframe): [`docs/wireframe_lofi.png`](wireframe_lofi.png)
  - Gambar Kanan (Hi-Fi Mockup): [`docs/mockup_hifi.png`](mockup_hifi.png)
- **Poin Penjelasan**: Konsep *Modern Academic Productivity* dengan palet Navy `#254B83`, Royal Blue `#4F86EF`, latar `#F4F7FC`, tipografi *Plus Jakarta Sans*, radius kartu `16 dp`, dan badge aksesibel (ikon + teks + warna).

---

### Slide 5 — Arsitektur Frontend, Backend, dan Alur Data
- **Alur Berlapis**: `Screens & Widgets -> Provider (ChangeNotifier) -> Repository -> Services (Firebase Auth, Cloud Firestore, SQLite sqflite, SharedPreferences, REST API HTTPS)`.
- **Poin Kunci**: UI tidak pernah mengakses SQL, Firestore, atau HTTP secara langsung. `ScheduleRepository` dan `TaskRepository` menyinkronkan data Cloud Firestore ke cache lokal SQLite secara otomatis.

---

### Slide 6 — Layanan Cloud: Service Model & Deployment Model
- **Cloud Service Model**: **Backend as a Service (BaaS)** menggunakan **Google Firebase** (`Firebase Authentication` dan `Cloud Firestore`). Pengembang fokus pada logika aplikasi Flutter tanpa perlu mengelola server backend kustom.
- **Cloud Deployment Model**: **Public Cloud**. Layanan Firebase dan REST API Hari Libur Nasional beroperasi pada infrastruktur cloud publik dan diakses melalui protokol aman **HTTPS / TLS**.

---

### Slide 7 — Struktur Folder Proyek dan Model Data *(Bukti Job 1, Job 2, Job 3)*
- **File Referensi**: `lib/models/task_model.dart`, `lib/models/schedule_model.dart`, `lib/models/holiday_model.dart`, `lib/utils/date_helper.dart`.
- **Potongan Kode Kunci (`lib/models/task_model.dart`)**:
```dart
TaskStatus dynamicStatus([DateTime? referenceTime]) {
  if (isCompleted) return TaskStatus.completed;
  final DateTime now = referenceTime ?? DateTime.now();
  if (deadline.isBefore(now)) return TaskStatus.overdue;
  if (deadline.difference(now) <= approachingThreshold) {
    return TaskStatus.approaching;
  }
  return TaskStatus.pending;
}
```

---

### Slide 8 — Implementasi Widget, Layout Dasar, dan Form Validasi *(Bukti Job 4, Job 5, Job 7)*
- **File Referensi**: `lib/screens/dashboard/dashboard_screen.dart`, `lib/screens/auth/register_screen.dart`, `lib/screens/task/task_form_screen.dart`.
- **Komponen Terbukti**: `MaterialApp`, `Scaffold`, `AppBar`, `Image.asset`, `Row`, `Column`, `Container`, `Padding`, `Expanded`, `Stack` (badge lonceng notifikasi), serta `Form` + `GlobalKey<FormState>` + `DropdownButtonFormField` + `RadioGroup` + `CheckboxListTile` + `SwitchListTile` + `showDatePicker`.
- **Screenshot**: Halaman Dashboard & Halaman Registrasi / Form Tugas.

---

### Slide 9 — ListView, Responsivitas, dan Custom Reusable Widget *(Bukti Job 6)*
- **File Referensi**: `lib/widgets/schedule_card.dart`, `lib/widgets/task_card.dart`, `lib/widgets/priority_badge.dart`.
- **Poin Penjelasan**: Penggunaan `ListView.separated` / `ListView.builder`, adaptasi lebar layar dengan `MediaQuery.sizeOf(context).width`, perlindungan `SafeArea`, dan 12 reusable widget di `lib/widgets/`.
- **Screenshot**: Halaman Jadwal Kuliah & Daftar Tugas.

---

### Slide 10 — Navigasi Multi-Halaman *(Bukti Job 8)*
- **File Referensi**: `lib/config/app_routes.dart`, `lib/main.dart` (`_onGenerateRoute`), `lib/screens/main/main_navigation_screen.dart`, `lib/widgets/app_drawer.dart`.
- **Potongan Kode Kunci**:
```dart
// Pengiriman objek TaskModel & penangkapan nilai kembalian halaman:
final Object? result = await Navigator.pushNamed(
  context,
  AppRoutes.taskDetail,
  arguments: task,
);
if (result is String && context.mounted) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
}
```
- **Screenshot**: `NavigationBar` 5 menu, `AppDrawer`, dan Halaman Detail Tugas.

---

### Slide 11 — State Management dengan Provider *(Bukti Job 9)*
- **File Referensi**: `lib/providers/task_provider.dart`, `lib/providers/schedule_provider.dart`, `lib/main.dart` (`MultiProvider`).
- **Poin Penjelasan**: Saat mahasiswa mencentang tugas selesai di `TaskListScreen` atau `TaskDetailScreen`, `TaskProvider` memanggil `notifyListeners()` sehingga angka *Tugas Aktif*, *Tugas Selesai*, *Persentase Progres*, dan *Badge Pengingat* di `DashboardScreen` langsung berubah tanpa muat ulang manual.

---

### Slide 12 — Penyimpanan Data Lokal: SharedPreferences & SQLite *(Bukti Job 10)*
- **File Referensi**: `lib/services/preferences_service.dart`, `lib/services/database_service.dart`.
- **Potongan Kode Kunci (`lib/services/database_service.dart`)**:
```dart
final List<Map<String, dynamic>> rows = await db.query(
  tableTasks,
  where: 'user_id = ?',
  whereArgs: <Object>[uid], // Parameterized query & isolasi antarakun
  orderBy: 'deadline ASC',
);
```
- **Screenshot**: Pengaturan Dark Mode & Pengingat di Profil + Banner Mode Offline SQLite.

---

### Slide 13 — Autentikasi Firebase & Cloud Firestore *(Bukti Job 12)*
- **File Referensi**: `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `firestore.rules`.
- **Struktur Koleksi**: `users/{uid}` -> subkoleksi `schedules/{scheduleId}` dan `tasks/{taskId}` (tanpa pernah menyimpan kata sandi).
- **Screenshot**: Halaman Login/Profil + Tampilan koleksi `users` pada Firebase Console.

---

### Slide 14 — Integrasi REST API Hari Libur Nasional *(Bukti Job 11 & Layanan Cloud)*
- **File Referensi**: `lib/config/api_config.dart`, `lib/models/holiday_model.dart`, `lib/services/holiday_service.dart`, `lib/screens/calendar/academic_calendar_screen.dart`.
- **Potongan Kode Kunci**:
```dart
final http.Response response = await _client
    .get(uri, headers: headers)
    .timeout(ApiConfig.requestTimeout); // HTTPS + Timeout 12 detik
if (response.statusCode != 200) {
  throw HolidayApiException('HTTP ${response.statusCode}');
}
```
- **Screenshot**: Tab Kalender Akademik & Tab Daftar Hari Libur Nasional (`FutureBuilder`).

---

### Slide 15 — Pengujian, Hasil, Kendala, dan Solusi
- **Hasil Verifikasi**:
  - `flutter analyze`: **0 issues found**
  - `flutter test`: **22/22 unit, SQLite, API, & widget tests PASS**
  - `flutter build apk --debug`: **PASS (`app-debug.apk` terbangun)**
- **Kendala & Solusi Nyata**:
  1. Konflik `TextTheme` package font eksternal -> dibundel lokal dengan aset `PlusJakartaSans-*.ttf`.
  2. Kotlin incremental cache lintas partisi drive `C:` & `F:` serta `compileSdk 37` -> diselesaikan pada `gradle.properties` & `build.gradle.kts`.
  3. Potensi overflow baris teks bawah pada layar `360 dp` -> diselesaikan dengan `Wrap` dan diverifikasi melalui widget test ukuran layar kecil.

---

### Slide 16 — Kesimpulan, Keterbatasan, dan Rencana Pengembangan
- **Kesimpulan**: KampusKu berhasil mengintegrasikan seluruh 12 modul praktikum TIN6145 ke dalam aplikasi perencana akademik Android yang utuh, aman, responsif, dan teruji.
- **Keterbatasan Saat Ini**: Operasi tulis/ubah/hapus data utama membutuhkan koneksi internet ke Cloud Firestore (mode offline saat ini mendukung pembacaan penuh dari cache SQLite).
- **Rencana Pengembangan**: Antrean sinkronisasi tulis dua arah (*offline write queue*), ekspor jadwal ke format kalender `.ics`, dan widget layar utama (*home screen widget*) Android.
