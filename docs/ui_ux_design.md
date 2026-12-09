# Konsep Desain UI/UX & Design System — KampusKu

## 1. Filosofi Desain: *Modern Academic Productivity*

Antarmuka KampusKu dirancang dengan gaya aplikasi produktivitas akademik profesional yang bersih, tenang, terstruktur, dan berfokus pada kejelasan hierarki informasi mahasiswa — menghindari tampilan default Flutter yang kaku maupun dekorasi visual berlebihan.

Prinsip utama:
- **Clarity First**: Informasi waktu kuliah, ruang kelas, dan sisa waktu tenggat tugas langsung terbaca dalam sekali pandang (*glanceable*).
- **Consistent Spacing**: Seluruh margin, padding, dan jarak antar-elemen mengikuti sistem grid kelipatan **4 dp / 8 dp** (`4, 8, 12, 16, 20, 24, 32`).
- **Accessible Status Indicators**: Setiap status tugas (*Belum Selesai*, *Mendekati Tenggat*, *Terlambat*, *Selesai*) dan tingkat prioritas (*Rendah*, *Sedang*, *Tinggi*) selalu memadukan **warna semantik + ikon + label teks** (tidak pernah mengandalkan warna saja).
- **Zero Overflow Guarantee**: Setiap form dan halaman ringkasan dirancang adaptif terhadap ukuran layar ponsel kecil (`360 dp`) serta kemunculan *soft keyboard* (`SingleChildScrollView` + penyesuaian `MediaQuery.viewInsetsOf(context)`).

---

## 2. Palet Warna (Color Tokens)

### Mode Terang (Light Theme — Utama)

| Token Peran | Kode HEX | Pratinjau Penggunaan |
| :--- | :--- | :--- |
| **Primary** | `#254B83` | AppBar aksen, tombol utama (`CustomButton`), indikator tab aktif, header kartu utama |
| **Secondary** | `#4F86EF` | Tombol aksi sekunder, penanda kalender jadwal, *progress bar*, tautan interaktif |
| **Background** | `#F4F7FC` | Warna latar `Scaffold` utama yang lembut di mata |
| **Surface** | `#FFFFFF` | Latar `Card`, *bottom sheet*, `NavigationBar`, dan field input |
| **Success** | `#27AE78` | Badge tugas *Selesai*, `SnackBar` keberhasilan, indikator progres tuntas |
| **Warning** | `#F59E0B` | Badge *Mendekati Tenggat*, prioritas *Sedang*, peringatan jadwal di hari libur nasional |
| **Error** | `#E95B5B` | Badge tugas *Terlambat*, prioritas *Tinggi*, pesan validasi form, peringatan bentrok jadwal |
| **Primary Text** | `#172B4D` | Judul halaman, nama mata kuliah, judul tugas, angka statistik utama |
| **Secondary Text** | `#64748B` | Subjudul, nama dosen, ruang kelas, keterangan jam/tanggal, teks *empty state* |
| **Border / Divider** | `#E2E8F0` | Garis tepi halus pada kartu dan `OutlineInputBorder` |

### Mode Gelap (Dark Theme — Pendukung Pengaturan Tema)
Diturunkan secara harmonis dari palet utama (`Background: #0F172A`, `Surface: #1E293B`, `Primary Accent: #60A5FA`, `Primary Text: #F8FAFC`, `Secondary Text: #94A3B8`) sehingga fitur pengaturan tema di halaman Profil bekerja secara elegan dan konsisten.

---

## 3. Tipografi (Typography Hierarchy)

Menggunakan keluarga font **Plus Jakarta Sans** (dengan fallback **Inter** / sans-serif sistem):

| Gaya Teks | Ukuran | Ketebalan (`FontWeight`) | Penggunaan |
| :--- | :--- | :--- | :--- |
| **Headline Large** | `24 sp` | `Bold (w700)` | Judul pada Splash / Header Login & Angka utama kartu statistik |
| **Title Large** | `20 sp` | `Bold (w700)` | Judul AppBar dan sapaan nama pengguna di Dashboard |
| **Title Medium** | `16 sp` | `SemiBold (w600)` | Judul seksi halaman, nama mata kuliah pada `ScheduleCard`, judul pada `TaskCard` |
| **Body Large** | `15 sp` | `Regular (w400)` | Teks input form dan isi deskripsi pada Detail Tugas |
| **Body Medium** | `14 sp` | `Regular / Medium` | Nama dosen, ruang kelas, tanggal tenggat, item daftar hari libur |
| **Label Small / Badge** | `12 sp` | `SemiBold (w600)` | Teks pada `PriorityBadge`, chip status tenggat, legenda kalender |

---

## 4. Spesifikasi Komponen Reusable (`lib/widgets/`)

Seluruh halaman wajib menggunakan komponen *reusable* berikut agar kode bebas duplikasi dan tampilan seragam (memenuhi penuh ketentuan **Job 6**):

1. **`ScheduleCard` (`schedule_card.dart`)**:
   - Kartu berradius `16 dp` dengan bilah aksen vertikal di sisi kiri sesuai warna pilihan mata kuliah (`color`), jam mulai–selesai yang tegas, nama mata kuliah, dosen pengampu, chip ruang kelas, serta *badge* peringatan kecil apabila bertepatan dengan hari libur nasional.
2. **`TaskCard` (`task_card.dart`)**:
   - Kartu berradius `16 dp` berisi `Checkbox` interaktif untuk tandai selesai, judul tugas (otomatis *strikethrough* jika selesai), label mata kuliah, `PriorityBadge`, chip status dinamis (*Terlambat* / *Mendekati Tenggat* / *Belum Selesai* / *Selesai*), dan format sisa waktu/tanggal tenggat.
3. **`PriorityBadge` (`priority_badge.dart`)**:
   - Komponen kapsul kompak dengan ikon (`Icons.keyboard_double_arrow_up`, `Icons.drag_handle`, `Icons.keyboard_arrow_down`) + teks prioritas (*Tinggi*, *Sedang*, *Rendah*) + latar warna *soft tint* `12% opacity`.
4. **`StatSummaryCard` (`stat_summary_card.dart`)**:
   - Kartu metrik Dashboard untuk menampilkan ikon, angka aktual, dan label ringkasan secara proporsional di dalam `Row` + `Expanded`.
5. **`CustomTextField` (`custom_text_field.dart`)**:
   - Pembungkus `TextFormField` berstandar Material 3 dengan radius `12 dp`, warna isian `#FFFFFF`, ikon awalan, tombol *show/hide password* opsional, dan tampilan pesan validator yang konsisten.
6. **`CustomButton` (`custom_button.dart`)**:
   - Tombol aksi utama & sekunder dengan tinggi minimal `48 dp` (*touch target* nyaman di Android), mendukung *loading spinner* internal dan menonaktifkan klik ganda saat operasi async berjalan (`isLoading ? null : onPressed`).
7. **`LoadingState`, `EmptyState`, `ErrorState`**:
   - Tiga widget standar penanganan siklus data di seluruh layar: indikator pemuatan yang bersih, ilustrasi ikon & ajakan aksi saat data kosong, serta tampilan pesan gagal dengan tombol **Coba Lagi**.
8. **`ConfirmDialog` (`confirm_dialog.dart`)**:
   - Pembungkus `AlertDialog` standar untuk konfirmasi hapus jadwal, hapus tugas, peringatan jadwal bentrok, dan konfirmasi logout.

---

## 5. Rencana Wireframe (Lo-Fi) & Mockup (Hi-Fi) pada Phase 2

Pada **Phase 2**, sebelum masuk ke penulisan kode fitur utama, akan disiapkan rancangan visual **Low-Fidelity Wireframe** (struktur tata letak *grayscale*) dan **High-Fidelity Mockup** (tampilan penuh warna sesuai Design System `#254B83`) untuk halaman-halaman kunci KampusKu:
1. Login & Registrasi
2. Dashboard Akademik
3. Jadwal Kuliah & Form Jadwal
4. Daftar Tugas & Detail Tugas
5. Kalender Akademik (Integrasi API Hari Libur)

Rancangan visual ini sekaligus disiapkan agar dapat langsung digunakan oleh Kelompok 6 pada **Slide 4 PPT Pengerjaan** (*"Rancangan antarmuka: low-fidelity dan high-fidelity"*).
