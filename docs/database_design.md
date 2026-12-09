# Rancangan Basis Data & Penyimpanan — KampusKu

## 1. Arsitektur Penyimpanan Hibrida

KampusKu menggabungkan tiga mekanisme penyimpanan sesuai peruntukannya:
1. **Cloud Firestore (Database Utama Cloud)**: Menyimpan profil pengguna serta dokumen jadwal dan tugas secara *cloud-native* berbasis kepemilikan `uid` Firebase Authentication.
2. **SQLite via `sqflite` (Cache Lokal Terstruktur)**: Menyimpan salinan lokal jadwal dan tugas milik pengguna untuk kecepatan baca dan ketahanan saat koneksi internet terbatas (*offline read fallback*).
3. **SharedPreferences (Preferensi Key-Value Lokal)**: Menyimpan pengaturan ringan aplikasi seperti mode tema (`theme_mode`) dan status aktif pengingat (`reminder_enabled`).

---

## 2. Diagram Entitas & Relasi Data (ERD)

```mermaid
erDiagram
    USER ||--o{ SCHEDULE : "memiliki (users/{uid}/schedules)"
    USER ||--o{ TASK : "memiliki (users/{uid}/tasks)"

    USER {
        string uid PK "Firebase Auth UID"
        string name "Nama lengkap mahasiswa"
        string email "Alamat email aktif"
        string nim "Nomor Induk Mahasiswa"
        string studyProgram "Program studi"
        datetime createdAt "Waktu pembuatan akun"
        datetime updatedAt "Waktu pembaruan profil"
    }

    SCHEDULE {
        string id PK "UUID / Firestore Document ID"
        string userId FK "UID pemilik data"
        string courseName "Nama mata kuliah"
        string lecturer "Nama dosen pengampu"
        int dayOfWeek "1 (Senin) s.d. 7 (Minggu)"
        string startTime "Format HH:mm (mis. 07:30)"
        string endTime "Format HH:mm (mis. 09:10)"
        string classroom "Ruang kelas (mis. Lab Mobile)"
        int color "Nilai ARGB warna penanda"
        string notes "Catatan tambahan (nullable)"
        datetime createdAt "Waktu dibuat"
        datetime updatedAt "Waktu diubah"
    }

    TASK {
        string id PK "UUID / Firestore Document ID"
        string userId FK "UID pemilik data"
        string title "Judul tugas"
        string courseName "Mata kuliah terkait"
        string description "Deskripsi detail tugas"
        datetime deadline "Tanggal dan jam tenggat"
        string priority "low | medium | high"
        bool isCompleted "Status penyelesaian"
        datetime completedAt "Waktu diselesaikan (nullable)"
        datetime createdAt "Waktu dibuat"
        datetime updatedAt "Waktu diubah"
    }

    HOLIDAY_API {
        datetime date "Tanggal libur (YYYY-MM-DD)"
        string name "Nama hari libur / cuti bersama"
        bool isNationalHoliday "true = libur nasional, false = cuti bersama"
    }
```

---

## 3. Struktur Koleksi Cloud Firestore

Struktur dokumen menggunakan pola *user-scoped subcollections* agar isolasi data dan aturan keamanan (*Security Rules*) sangat kuat dan efisien:

```text
users (collection)
 └── {uid} (document)
      ├── uid: "abc123xyz"
      ├── name: "Daffa Taufiqurahman"
      ├── email: "daffa@student.uny.ac.id"
      ├── nim: "24051130086"
      ├── studyProgram: "Teknologi Informasi"
      ├── createdAt: Timestamp
      ├── updatedAt: Timestamp
      │
      ├── schedules (subcollection)
      │    └── {scheduleId} (document)
      │         ├── id: "sch_01"
      │         ├── userId: "abc123xyz"
      │         ├── courseName: "Pengembangan Aplikasi Mobile"
      │         ├── lecturer: "Dzul Fadli Rahman, M.Sc."
      │         ├── dayOfWeek: 2
      │         ├── startTime: "07:30"
      │         ├── endTime: "10:50"
      │         ├── classroom: "Lab Rekayasa Perangkat Lunak"
      │         ├── color: 4280634243
      │         ├── notes: "Praktikum membawa laptop & kabel USB"
      │         ├── createdAt: Timestamp
      │         └── updatedAt: Timestamp
      │
      └── tasks (subcollection)
           └── {taskId} (document)
                ├── id: "tsk_01"
                ├── userId: "abc123xyz"
                ├── title: "Proyek Akhir KampusKu & PPT"
                ├── courseName: "Pengembangan Aplikasi Mobile"
                ├── description: "Menyelesaikan kode Flutter, ZIP, dan 16 slide PPT"
                ├── deadline: Timestamp
                ├── priority: "high"
                ├── isCompleted: false
                ├── completedAt: null
                ├── createdAt: Timestamp
                └── updatedAt: Timestamp
```

### Rancangan Firestore Security Rules (`firestore.rules`)
Menggantikan *Test Mode* terbuka agar setiap pengguna hanya dapat membaca dan memodifikasi dokumen miliknya sendiri, serta tidak ada kata sandi yang boleh dikirim ke dokumen profil:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isOwner(userId) {
      return request.auth != null && request.auth.uid == userId;
    }

    match /users/{userId} {
      allow read: if isOwner(userId);
      allow create, update: if isOwner(userId)
        && !('password' in request.resource.data);
      allow delete: if isOwner(userId);

      match /schedules/{scheduleId} {
        allow read, write: if isOwner(userId);
      }

      match /tasks/{taskId} {
        allow read, write: if isOwner(userId);
      }
    }
  }
}
```

---

## 4. Skema Tabel SQLite Lokal (`kampusku_cache.db`)

SQLite dikelola melalui class singleton `DatabaseService` (`sqflite` + `path`). Karena SQLite tidak memiliki tipe `BOOLEAN` dan `DATETIME` native, `bool` disimpan sebagai `INTEGER` (`0` atau `1`) dan `DateTime` disimpan sebagai `TEXT` dalam format standar ISO-8601.

### Tabel `schedules_cache`
```sql
CREATE TABLE schedules_cache (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  course_name TEXT NOT NULL,
  lecturer TEXT NOT NULL,
  day_of_week INTEGER NOT NULL,
  start_time TEXT NOT NULL,
  end_time TEXT NOT NULL,
  classroom TEXT NOT NULL,
  color INTEGER NOT NULL,
  notes TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX idx_schedules_user ON schedules_cache(user_id, day_of_week);
```

### Tabel `tasks_cache`
```sql
CREATE TABLE tasks_cache (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  title TEXT NOT NULL,
  course_name TEXT NOT NULL,
  description TEXT NOT NULL,
  deadline TEXT NOT NULL,
  priority TEXT NOT NULL,
  is_completed INTEGER NOT NULL DEFAULT 0,
  completed_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX idx_tasks_user ON tasks_cache(user_id, deadline);
```

---

## 5. Skema Kunci SharedPreferences

| Kunci (`Key`) | Tipe Data | Nilai Default | Deskripsi |
| :--- | :--- | :--- | :--- |
| `pref_theme_mode` | `String` | `'light'` | Pilihan tema antarmuka: `'light'`, `'dark'`, atau `'system'` |
| `pref_reminder_enabled` | `bool` | `true` | Mengaktifkan/menonaktifkan pengingat tenggat & notifikasi lokal |
| `pref_reminder_h1_day` | `bool` | `true` | Opsi pengingat H-1 (24 jam sebelum tenggat) |
| `pref_reminder_h1_hour` | `bool` | `true` | Opsi pengingat 1 jam sebelum tenggat |

---

## 6. Strategi Sinkronisasi & Penanganan Offline

1. **Isolasi Multi-Akun**: Seluruh operasi baca dan tulis SQLite wajib menyertakan `user_id` pengguna yang sedang login (`where: 'user_id = ?', whereArgs: [uid]`). Saat pengguna menekan *Logout*, state memori di seluruh `Provider` langsung dikosongkan (`clearState()`), sehingga pengguna berikutnya yang login pada perangkat yang sama hanya akan menarik data dengan `uid` barunya sendiri.
2. **Alur Baca (*Online-First with Seamless SQLite Fallback*)**:
   - Ketika halaman dibuka atau di-refresh, Repository memanggil Firestore dengan batas waktu yang wajar.
   - Jika berhasil: Repository menjalankan transaksi *batch* SQLite (`DELETE FROM ... WHERE user_id = ?` lalu `INSERT OR REPLACE` seluruh dokumen terbaru milik `uid` tersebut) sehingga data yang dihapus di perangkat lain juga bersih dari cache lokal dan tidak pernah ada duplikasi baris.
   - Jika gagal (tidak ada sinyal / mode pesawat): Repository menangkap exception jaringan tanpa crash, lalu membaca data dari SQLite untuk `uid` aktif dan mengembalikan daftar cache tersebut beserta status `isOfflineData = true` agar layar menampilkan *banner* kecil *"Menampilkan data tersimpan (Mode Offline)"*.
3. **Alur Tulis (*Write-Through Cache*)**:
   - Operasi Tambah, Edit, Tandai Selesai, dan Hapus dikirim ke Cloud Firestore menggunakan ID dokumen yang konsisten.
   - Begitu Firestore mengonfirmasi penulisan, baris yang sama langsung di-*upsert* (`ConflictAlgorithm.replace`) atau dihapus pada SQLite, lalu `Provider` memanggil `notifyListeners()`.
   - Kejujuran Arsitektur: Offline CRUD (antrean mutasi saat tanpa sinyal) tidak diaktifkan untuk menghindari konflik *merge* yang berisiko merusak data; jika pengguna mencoba menambah/mengubah data saat benar-benar terputus dari internet, aplikasi menampilkan `SnackBar` peringatan yang jelas sementara seluruh jadwal dan tugas di cache SQLite tetap dapat dibaca dengan lancar.
