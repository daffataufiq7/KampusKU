class HolidayModel {
  final DateTime date;
  final String name;
  final bool isNationalHoliday;

  const HolidayModel({
    required this.date,
    required this.name,
    required this.isNationalHoliday,
  });

  String get categoryLabel =>
      isNationalHoliday ? 'Libur Nasional' : 'Cuti Bersama';

  /// Factory constructor untuk parsing objek JSON dari REST API Hari Libur Nasional.
  /// Mendukung struktur respons `tanggalmerah.upset.dev` (`date`, `name`, `type`)
  /// maupun format umum (`holiday_date`, `holiday_name`, `is_national_holiday`).
  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    final String? rawDate =
        (json['date'] as String?) ?? (json['holiday_date'] as String?);
    final String? rawName =
        (json['name'] as String?) ?? (json['holiday_name'] as String?);

    if (rawDate == null || rawDate.trim().isEmpty) {
      throw const FormatException('Atribut tanggal hari libur tidak ditemukan');
    }
    if (rawName == null || rawName.trim().isEmpty) {
      throw const FormatException('Atribut nama hari libur tidak ditemukan');
    }

    final DateTime parsedDate = _parseHolidayDate(rawDate.trim());

    bool national = true;
    if (json.containsKey('type')) {
      national = (json['type'] as String?)?.toLowerCase() == 'holiday';
    } else if (json.containsKey('is_national_holiday')) {
      national = json['is_national_holiday'] == true;
    }

    return HolidayModel(
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      name: rawName.trim(),
      isNationalHoliday: national,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'date':
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'name': name,
      'isNationalHoliday': isNationalHoliday,
    };
  }

  static DateTime _parseHolidayDate(String raw) {
    final List<String> parts = raw.split('-');
    if (parts.length == 3) {
      final int? year = int.tryParse(parts[0]);
      final int? month = int.tryParse(parts[1]);
      final int? day = int.tryParse(parts[2]);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    final DateTime? fallback = DateTime.tryParse(raw);
    if (fallback != null) return fallback;
    throw FormatException('Format tanggal hari libur tidak valid: $raw');
  }
}
