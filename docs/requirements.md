# Spesifikasi Kebutuhan Sistem (Requirements) — KampusKu

## 1. Tujuan dan Latar Belakang Masalah

Mahasiswa sering menghadapi kendala dalam mengelola kegiatan perkuliahan harian:
1. Jadwal kuliah tersebar di berbagai dokumen PDF, grup pesan, atau portal akademik yang lambat diakses.
2. Sering terlupa tenggat waktu (*deadline*) pengumpulan tugas karena tidak adanya sistem pengingat yang terintegrasi dengan daftar mata kuliah.
3. Kesulitan menentukan urutan pengerjaan tugas ketika banyak tenggat berdekatan tanpa indikator prioritas.
4. Tidak adanya pemantauan progres penyelesaian tugas yang terpusat.
5. Kesulitan melihat irisan antara jadwal kuliah mingguan, tenggat tugas, dan tanggal merah / hari libur nasional dalam satu kalender akademik.

**KampusKu** hadir sebagai *Personal Academic Planner* berbasis Android yang menyatukan manajemen jadwal mingguan, pencatatan tugas berprioritas, pengingat tenggat, dan kalender hari libur nasional Indonesia secara terintegrasi.

---

## 2. Prioritas Fitur (MoSCoW Prioritization)

Mengacu pada spesifikasi wajib dosen dan ketahanan arsitektur proyek:

| Kategori Prioritas | Daftar Fitur |
| :--- | :--- |
| **Must Have** *(Wajib Selesai & Stabil 100%)* | • Splash Screen dengan pemeriksaan sesi Firebase Auth<br>• Registrasi, Login, dan Logout (Firebase Authentication + Profil di Cloud Firestore)<br>• Dashboard ringkasan akademik *real-time* berbasis data asli pengguna<br>• CRUD Jadwal Kuliah (Firestore + Cache SQLite + Filter Hari + Validasi Jam)<br>• CRUD Tugas Kuliah (Firestore + Cache SQLite + Tandai Selesai/Belum + Kalkulasi Status Dinamis)<br>• Kalender Akademik terintegrasi Jadwal, Tugas, dan REST API Hari Libur Nasional (`http` + `FutureBuilder`)<br>• Halaman Pengingat Tenggat dalam aplikasi (*In-App Deadline Reminder*)<br>• Halaman Profil & Pengaturan (`SharedPreferences`)<br>• Bukti implementasi seluruh modul praktikum (Job 1 s.d. Job 12) |
| **Should Have** *(Sangat Penting untuk Kualitas Akademik & UX)* | • Deteksi otomatis jadwal kuliah yang bertabrakan (*Schedule Conflict Detection*)<br>• Peringatan informatif apabila jadwal kuliah jatuh pada Hari Libur Nasional<br>• Tampilan jadwal mingguan terstruktur<br>• Pencarian tugas (*search*), filter multi-kriteria (status, mata kuliah, prioritas), dan pengurutan tenggat terdekat<br>• Edit profil pengguna ke Cloud Firestore dan statistik penyelesaian tugas |
| **Could Have** *(Nilai Tambah Apabila Fitur Utama Selesai)* | • Tema Gelap (*Dark Mode*) dan Tema Terang (*Light Mode*) tersimpan di `SharedPreferences`<br>• Fitur Lupa Kata Sandi (`sendPasswordResetEmail`) pada halaman Login<br>• Notifikasi Lokal Android (`flutter_local_notifications`) untuk pengingat H-1 dan 1 jam sebelum tenggat<br>• Animasi transisi halaman dan *micro-interactions* ringan |
| **Won't Have** *(Di Luar Cakupan Proyek)* | • Asisten AI / Chatbot<br>• Fitur chat antarmahasiswa<br>• Integrasi langsung ke SIAKAD / LMS kampus (Besmart)<br>• Dashboard Administrator<br>• Fitur pembayaran / finansial |

---

## 3. Kebutuhan Fungsional (Functional Requirements)

### FR-01: Autentikasi & Manajemen Sesi
- **FR-01.1**: Sistem memeriksa status autentikasi Firebase saat aplikasi dibuka pada *Splash Screen* dan mengarahkan pengguna ke *Dashboard* (jika aktif) atau *Login* (jika belum masuk).
- **FR-01.2**: Pengguna baru dapat mendaftar menggunakan Nama Lengkap, NIM, Program Studi (pilihan *Dropdown*), Email, Password, Konfirmasi Password, dan persetujuan ketentuan.
- **FR-01.3**: Profil pengguna (`uid`, `name`, `email`, `nim`, `studyProgram`, `createdAt`, `updatedAt`) disimpan ke koleksi `users/{uid}` di Cloud Firestore; **kata sandi dilarang keras disimpan di Firestore maupun SQLite**.
- **FR-01.4**: Pengguna terdaftar dapat masuk dengan Email & Password, melihat/menyembunyikan karakter sandi, serta mendapatkan pesan kesalahan berbahasa Indonesia yang ramah apabila kredensial salah.
- **FR-01.5**: Pengguna dapat meminta tautan reset kata sandi melalui email dan keluar (*logout*) dengan dialog konfirmasi yang membersihkan riwayat navigasi (`pushNamedAndRemoveUntil`).

### FR-02: Dashboard Akademik
- **FR-02.1**: Menampilkan sapaan dinamis sesuai waktu lokal (Selamat Pagi/Siang/Sore/Malam) beserta nama pengguna dan tanggal hari ini dalam format Bahasa Indonesia.
- **FR-02.2**: Menampilkan statistik nyata: jumlah jadwal kuliah hari ini, jumlah tugas aktif, jumlah tugas selesai, dan persentase penyelesaian tugas (`0%–100%`).
- **FR-02.3**: Menampilkan daftar jadwal kuliah hari ini secara berurutan menurut jam mulai.
- **FR-02.4**: Menampilkan daftar tugas dengan tenggat terdekat serta peringatan khusus untuk tugas yang terlambat (*overdue*).
- **FR-02.5**: Menampilkan informasi hari libur nasional mendatang dari REST API.
- **FR-02.6**: Menyediakan tombol aksi cepat (*Quick Actions*) untuk langsung membuka form Tambah Jadwal dan Tambah Tugas, serta ikon lonceng dengan *badge* jumlah tugas mendesak menuju halaman Pengingat Tenggat.

### FR-03: Manajemen Jadwal Kuliah
- **FR-03.1**: Pengguna dapat menambah, melihat daftar/detail, mengubah, dan menghapus jadwal kuliah mingguan berulang.
- **FR-03.2**: Setiap jadwal memiliki atribut: mata kuliah, dosen pengampu, hari perkuliahan (Senin–Minggu), jam mulai, jam selesai, ruang kelas, warna penanda, dan catatan tambahan.
- **FR-03.3**: Sistem menolak penyimpanan jadwal apabila `endTime <= startTime`.
- **FR-03.4**: Sistem mendeteksi jadwal yang bertabrakan pada hari yang sama (`startA < endB && startB < endA`) dan menampilkan dialog peringatan/konfirmasi yang jelas kepada pengguna.
- **FR-03.5**: Pengguna dapat memfilter jadwal per hari maupun melihat ringkasan jadwal mingguan yang selalu diurutkan berdasarkan `startTime`.
- **FR-03.6**: Apabila hari jadwal pada minggu berjalan bertepatan dengan Hari Libur Nasional dari API, sistem menampilkan *banner*/penanda informasi hari libur tanpa menghapus jadwal atau menganggap kelas otomatis diliburkan.

### FR-04: Manajemen Tugas Kuliah
- **FR-04.1**: Pengguna dapat menambah, melihat detail lengkap, mengedit, dan menghapus tugas kuliah (dengan `AlertDialog` konfirmasi hapus).
- **FR-04.2**: Pengguna dapat menandai tugas sebagai **Selesai** (mencatat `completedAt`) maupun mengembalikannya menjadi **Belum Selesai**.
- **FR-04.3**: Setiap tugas memiliki tingkat prioritas (**Rendah**, **Sedang**, **Tinggi**) dan kategori status yang dihitung secara dinamis:
  - **Selesai**: `isCompleted == true`
  - **Terlambat**: `isCompleted == false` dan `deadline.isBefore(now)`
  - **Mendekati Tenggat**: `isCompleted == false` dan selisih `deadline - now` berada dalam rentang `0 < selisih <= 48 jam`
  - **Belum Selesai**: `isCompleted == false` dan tenggat masih lebih dari 48 jam.
- **FR-04.4**: Pengguna dapat mencari tugas berdasarkan kata kunci judul/deskripsi, memfilter menurut status, mata kuliah, serta prioritas, dan mengurutkan berdasarkan tenggat terdekat.

### FR-05: Kalender Akademik & Integrasi REST API Hari Libur
- **FR-05.1**: Menampilkan kalender bulanan interaktif dengan navigasi antarbulan, tombol kembali ke hari ini, pemilihan tanggal, dan legenda penanda warna (Jadwal Kuliah, Tenggat Tugas, Hari Libur Nasional).
- **FR-05.2**: Ketika suatu tanggal dipilih, aplikasi menampilkan rincian jadwal kuliah berulang pada hari tersebut, daftar tugas yang jatuh tempo pada tanggal tersebut, dan keterangan hari libur nasional jika ada.
- **FR-05.3**: Menyediakan tampilan daftar Hari Libur Nasional Indonesia menggunakan `FutureBuilder` yang mengambil data melalui package `http` (HTTPS) dengan *timeout*, *loading indicator*, *error state*, dan tombol *Retry*.

### FR-06: Pengingat Tenggat (Deadline Reminder)
- **FR-06.1**: Menampilkan pengelompokan tugas mendesak secara terurut: **Terlambat**, **Jatuh Tempo Hari Ini**, **Jatuh Tempo Besok**, dan **7 Hari Mendatang**.
- **FR-06.2**: Menampilkan indikator jumlah tugas mendesak.
- **FR-06.3** *(Opsional / Could Have setelah fitur wajib tuntas)*: Menjadwalkan notifikasi lokal Android pada H-1 (24 jam sebelum tenggat) dan H-1 jam sebelum tenggat, membatalkan notifikasi saat tugas selesai/dihapus, menjadwalkan ulang saat tenggat diedit, serta mematuhi sakelar aktif/nonaktif di pengaturan.

### FR-07: Profil dan Pengaturan
- **FR-07.1**: Menampilkan avatar inisial nama pengguna, Nama Lengkap, NIM, Program Studi, Email, dan ringkasan statistik akademik.
- **FR-07.2**: Pengguna dapat memperbarui Nama Lengkap, NIM, dan Program Studi ke Cloud Firestore.
- **FR-07.3**: Pengguna dapat mengubah preferensi Tema (Terang / Gelap / Sistem) dan status aktif Pengingat yang disimpan secara persisten di `SharedPreferences`.
- **FR-07.4**: Menampilkan informasi identitas aplikasi KampusKu dan anggota Kelompok 6.

---

## 4. Diagram Use Case

```mermaid
flowchart LR
    M["Mahasiswa (Pengguna)"]

    subgraph Auth["Autentikasi"]
        UC1["Registrasi Akun & Profil"]
        UC2["Login & Reset Password"]
        UC3["Logout"]
    end

    subgraph Academic["Manajemen Akademik"]
        UC4["Lihat Ringkasan Dashboard"]
        UC5["Kelola Jadwal Kuliah (CRUD & Cek Bentrok)"]
        UC6["Kelola Tugas Kuliah (CRUD, Filter, Tandai Selesai)"]
        UC7["Pantau Kalender Akademik & Hari Libur Nasional"]
        UC8["Pantau Pengingat Tenggat Tugas"]
        UC9["Edit Profil & Atur Preferensi Aplikasi"]
    end

    M --> UC1
    M --> UC2
    M --> UC3
    M --> UC4
    M --> UC5
    M --> UC6
    M --> UC7
    M --> UC8
    M --> UC9
```

---

## 5. Kebutuhan Non-Fungsional (Non-Functional Requirements)

1. **Kinerja & Responsivitas**: Waktu muat awal tidak menggunakan *artificial delay* berlebihan pada Splash Screen; daftar menggunakan `ListView.builder` agar hemat memori; UI bebas *RenderFlex overflow* pada layar kecil (`360x640 dp`) maupun saat keyboard terbuka.
2. **Keandalan & Offline Capability**: Data jadwal dan tugas di-cache ke SQLite per `uid`. Apabila perangkat kehilangan koneksi internet, aplikasi tidak crash dan tetap menyajikan data cache terakhir disertai pemberitahuan status jaringan yang jujur.
3. **Keamanan Data**:
   - Otorisasi berbasis UID pada Cloud Firestore (`request.auth.uid == userId`).
   - Query SQLite menggunakan *parameterized queries* (`where: 'user_id = ?', whereArgs: [uid]`) untuk mencegah SQL Injection dan kebocoran data antarakun.
   - Seluruh komunikasi API menggunakan protokol `HTTPS` dengan batas *timeout* 10 detik.
   - Tidak ada penyimpanan password teks biasa ataupun kunci rahasia privat (*service account*) di repositori.
4. **Keterpeliharaan Kode (Maintainability)**: Pemisahan tegas antara *Presentation* (`screens/`, `widgets/`), *State Management* (`providers/`), dan *Data/Infrastructure* (`models/`, `repositories/`, `services/`). Penamaan kode konsisten dalam Bahasa Inggris (`camelCase` untuk variabel/method, `PascalCase` untuk class, `snake_case` untuk nama berkas) dan teks antarmuka dalam Bahasa Indonesia yang baku.
5. **Aksesibilitas Visual**: Status tugas dan prioritas tidak hanya mengandalkan warna, tetapi selalu disertai teks label dan ikon pembeda; rasio kontras teks utama `#172B4D` di atas `#FFFFFF` / `#F4F7FC` memenuhi standar keterbacaan tinggi.
