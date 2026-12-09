class AppConstants {
  AppConstants._();

  static const String appName = 'KampusKu';
  static const String appFullTitle = 'KampusKu: Jadwal dan Tugas Kuliah';
  static const String appTagline = 'Kuliah Teratur, Tugas Terukur';
  static const String appVersion = '1.0.0';
  static const String courseInfo = 'Pengembangan Aplikasi Mobile (TIN6145)';
  static const String universityName = 'Universitas Negeri Yogyakarta';
  static const String departmentName = 'S-1 Teknologi Informasi';
  static const String groupName = 'Kelompok 6';

  static const List<Map<String, String>> groupMembers = <Map<String, String>>[
    <String, String>{
      'name': 'Daffa Taufiqurahman',
      'nim': '24051130086',
      'role': 'Arsitektur, Autentikasi & Firebase Backend',
    },
    <String, String>{
      'name': 'Mitchel Artica',
      'nim': '24051130090',
      'role': 'UI/UX Design, Dashboard & Pengaturan',
    },
    <String, String>{
      'name': 'Angga Baihaqi',
      'nim': 'Anggota Kelompok 6',
      'role': 'Manajemen Jadwal Kuliah & Cache SQLite',
    },
    <String, String>{
      'name': 'Afriza Rizky Pratama',
      'nim': 'Anggota Kelompok 6',
      'role': 'Manajemen Tugas, Kalender & REST API Libur',
    },
  ];

  static const List<String> studyPrograms = <String>[
    'S-1 Teknologi Informasi',
    'S-1 Pendidikan Teknik Informatika',
    'S-1 Pendidikan Teknik Elektronika',
    'S-1 Teknik Elektro',
    'S-1 Pendidikan Teknik Mekatronika',
    'D-4 Teknik Elektronika',
  ];

  static const Map<int, String> dayNames = <int, String>{
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };
}
