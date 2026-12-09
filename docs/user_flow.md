# Daftar Halaman, Sitemap, dan User Flow — KampusKu

## 1. Daftar 12 Halaman Aplikasi

KampusKu memiliki **12 halaman fungsional penuh** (melampaui batas minimum 5 halaman pada ketentuan dosen) yang saling terhubung secara utuh:

| No | Nama Halaman | Class Widget & File | Rute (`AppRoutes`) | Fungsi Utama |
| :- | :--- | :--- | :--- | :--- |
| 1 | **Splash Screen** | `SplashScreen` (`screens/auth/splash_screen.dart`) | `/` | Branding KampusKu, inisialisasi awal, dan pengecekan status sesi Firebase Auth |
| 2 | **Login** | `LoginScreen` (`screens/auth/login_screen.dart`) | `/login` | Autentikasi email & kata sandi, toggle visibilitas sandi, dialog lupa kata sandi |
| 3 | **Registrasi** | `RegisterScreen` (`screens/auth/register_screen.dart`) | `/register` | Pendaftaran akun baru + validasi lengkap (Nama, NIM, Dropdown Prodi, Email, Sandi, Checkbox persetujuan) + simpan profil ke Firestore |
| 4 | **Dashboard** | `DashboardScreen` (`screens/dashboard/dashboard_screen.dart`) | `/main` (Tab 0) | Sapaan waktu, kartu statistik real-time, jadwal hari ini, tugas terdekat & terlambat, info libur nasional, *quick actions* |
| 5 | **Jadwal Kuliah** | `ScheduleListScreen` (`screens/schedule/schedule_list_screen.dart`) | `/main` (Tab 1) | Daftar jadwal terurut jam mulai, filter hari / mode tampilan mingguan, peringatan libur nasional, hapus dengan konfirmasi |
| 6 | **Form Tambah / Edit Jadwal** | `ScheduleFormScreen` (`screens/schedule/schedule_form_screen.dart`) | `/schedule/form` | Form input/edit jadwal, pemilih jam mulai & selesai, pemilih warna penanda, validasi jam & deteksi jadwal bentrok |
| 7 | **Daftar Tugas** | `TaskListScreen` (`screens/task/task_list_screen.dart`) | `/main` (Tab 2) | Daftar tugas dengan kolom pencarian, filter status/mata kuliah/prioritas, centang selesai cepat, urut tenggat terdekat |
| 8 | **Form Tambah / Edit Tugas** | `TaskFormScreen` (`screens/task/task_form_screen.dart`) | `/task/form` | Form input/edit tugas, saran/pilihan mata kuliah dari jadwal, `showDatePicker` + `showTimePicker`, pilihan prioritas (Radio/Segmented) |
| 9 | **Detail Tugas** | `TaskDetailScreen` (`screens/task/task_detail_screen.dart`) | `/task/detail` | Tampilan detail deskripsi tugas, status tenggat dinamis, waktu dibuat/diselesaikan, aksi ubah status, edit, dan hapus |
| 10 | **Kalender Akademik** | `AcademicCalendarScreen` (`screens/calendar/academic_calendar_screen.dart`) | `/main` (Tab 3) | Kalender bulanan interaktif (`TableCalendar`), penanda multi-agenda, detail agenda per tanggal, tab/daftar Hari Libur Nasional (`FutureBuilder`) |
| 11 | **Pengingat Tenggat** | `ReminderScreen` (`screens/reminder/reminder_screen.dart`) | `/reminders` | Daftar terprioritas tugas mendesak (Terlambat, Hari Ini, Besok, Minggu Ini) beserta status pengaturan pengingat |
| 12 | **Profil & Pengaturan** | `ProfileScreen` (`screens/profile/profile_screen.dart`) | `/main` (Tab 4) | Data profil Firestore, dialog/form Edit Profil, statistik akademik, Switch Tema & Pengingat (`SharedPreferences`), info aplikasi, Logout |

---

## 2. Sitemap & Pola Navigasi

Untuk memenuhi ketentuan UI/UX modern sekaligus ketentuan eksplisit **Job 8 (Named Route, Pengiriman & Pengembalian Data Antarhalaman, BottomNavigationBar / NavigationBar Material 3, dan Drawer)**:
- **Navigasi Utama**: `MainNavigationScreen` menggunakan Material 3 `NavigationBar` dengan 5 menu utama (**Beranda**, **Jadwal**, **Tugas**, **Kalender**, **Profil**) serta dilengkapi **`AppDrawer` (Navigation Drawer)** pada AppBar Beranda untuk akses cepat ke halaman **Pengingat Tenggat**, **Daftar Hari Libur Nasional**, **Pengaturan**, dan **Logout**.
- **Pengiriman Data Antarhalaman (*Pass Data Forward*)**:
  - Membuka `TaskDetailScreen` dengan mengirimkan objek `TaskModel` terpilih.
  - Membuka `ScheduleFormScreen` / `TaskFormScreen` dalam mode Edit dengan mengirimkan objek `ScheduleModel` / `TaskModel`.
- **Pengembalian Data Antarhalaman (*Return Data Back*)**:
  - `ScheduleFormScreen`, `TaskFormScreen`, dan `TaskDetailScreen` mengembalikan hasil aksi (`Navigator.pop(context, FormResult / String message)`) yang ditangkap dengan `await Navigator.pushNamed(...)` pada halaman pemanggil untuk menampilkan umpan balik `SnackBar` kontekstual atau menerapkan filter yang dipilih.

```mermaid
flowchart TD
    Splash["1. Splash Screen (/)"]
    Login["2. Login (/login)"]
    Register["3. Registrasi (/register)"]
    MainShell["Main Navigation Shell (/main)\nMaterial 3 NavigationBar + AppDrawer"]

    Tab0["4. Beranda / Dashboard"]
    Tab1["5. Jadwal Kuliah"]
    Tab2["7. Daftar Tugas"]
    Tab3["10. Kalender Akademik & API Libur"]
    Tab4["12. Profil & Pengaturan"]

    SchedForm["6. Form Tambah/Edit Jadwal (/schedule/form)"]
    TaskForm["8. Form Tambah/Edit Tugas (/task/form)"]
    TaskDetail["9. Detail Tugas (/task/detail)"]
    Reminder["11. Pengingat Tenggat (/reminders)"]

    Splash -->|Belum Login| Login
    Splash -->|Sesi Aktif| MainShell
    Login -->|Daftar Akun| Register
    Register -->|Berhasil & Kembali| Login
    Login -->|Autentikasi Valid| MainShell

    MainShell --> Tab0
    MainShell --> Tab1
    MainShell --> Tab2
    MainShell --> Tab3
    MainShell --> Tab4

    Tab0 -->|Quick Action| SchedForm
    Tab0 -->|Quick Action| TaskForm
    Tab0 -->|Ikon Lonceng / Drawer| Reminder
    Tab1 -->|Tambah / Edit Data| SchedForm
    Tab2 -->|Tambah Tugas| TaskForm
    Tab2 -->|Pilih Kartu Tugas| TaskDetail
    TaskDetail -->|Edit Tugas| TaskForm
    Reminder -->|Pilih Tugas Mendesak| TaskDetail
    Tab4 -->|Konfirmasi Logout| Login
```

---

## 3. Alur Pengguna Utama (Core User Flows)

### A. Alur Autentikasi & Inisialisasi Data
```mermaid
sequenceDiagram
    actor M as Mahasiswa
    participant UI as Splash / Login / Register
    participant AP as AuthProvider
    participant FA as Firebase Auth
    participant FS as Cloud Firestore

    M->>UI: Buka Aplikasi KampusKu
    UI->>AP: checkAuthState()
    AP->>FA: currentUser
    alt Belum Login
        UI->>M: Tampilkan Halaman Login
        M->>UI: Buka Registrasi & isi form lengkap
        UI->>UI: Validasi Form (GlobalKey<FormState>)
        UI->>AP: register(name, nim, prodi, email, password)
        AP->>FA: createUserWithEmailAndPassword()
        FA-->>AP: UserCredential (uid)
        AP->>FS: set users/{uid} (tanpa password)
        FS-->>AP: Tersimpan
        AP-->>UI: Sukses -> Arahkan ke Dashboard
    else Sudah Login
        AP->>FS: Ambil profil users/{uid}
        UI->>M: Arahkan langsung ke MainNavigation (Dashboard)
    end
```

### B. Alur Tambah Jadwal & Deteksi Bentrok
```mermaid
flowchart TD
    A["Pengguna menekan Tombol + Jadwal"] --> B["Isi Mata Kuliah, Dosen, Hari, Jam Mulai, Jam Selesai, Ruang, Warna"]
    B --> C{"Validasi Form &\nJam Selesai > Jam Mulai?"}
    C -->|Tidak Valid| D["Tampilkan pesan error di bawah field / SnackBar"]
    D --> B
    C -->|Valid| E{"Cek Bentrok dengan Jadwal Lain\npada Hari yang Sama?"}
    E -->|Terdeteksi Bentrok| F["Tampilkan AlertDialog Peringatan Bentrok\n(Tampilkan nama matkul & jam yang bentrok)"]
    F -->|Batal / Ubah Jam| B
    F -->|Tetap Simpan| G["Simpan ke Cloud Firestore & Update Cache SQLite"]
    E -->|Tidak Bentrok| G
    G --> H["Provider notifyListeners() -> Update Jadwal & Dashboard"]
    H --> I["Navigator.pop(context, result) & Tampilkan SnackBar Sukses"]
```

### C. Alur Manajemen Tugas & Pembaruan Lintas Halaman
```mermaid
flowchart TD
    A["Pengguna menambah / mencentang tugas di Daftar Tugas atau Detail Tugas"] --> B["TaskProvider memanggil TaskRepository"]
    B --> C["Update dokumen di Firestore users/{uid}/tasks/{taskId}"]
    C --> D["Sinkronisasi baris di SQLite tasks_cache"]
    D --> E["Jadwalkan / Batalkan Notifikasi Lokal (jika aktif)"]
    E --> F["TaskProvider memanggil notifyListeners()"]
    F --> G1["Dashboard: Angka tugas aktif, selesai, & persentase langsung berubah"]
    F --> G2["Kalender Akademik: Marker tenggat tugas diperbarui"]
    F --> G3["Pengingat Tenggat: Urutan daftar urgensi & badge diperbarui"]
```
