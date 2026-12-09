import 'package:flutter/foundation.dart';

import '../models/holiday_model.dart';
import '../services/holiday_service.dart';
import '../utils/date_helper.dart';

class HolidayProvider extends ChangeNotifier {
  final HolidayService _holidayService;

  final Map<int, List<HolidayModel>> _holidaysByYear =
      <int, List<HolidayModel>>{};
  bool _isLoading = false;
  String? _errorMessage;

  HolidayProvider({HolidayService? holidayService})
    : _holidayService = holidayService ?? HolidayService();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<HolidayModel> get allLoadedHolidays {
    final List<HolidayModel> merged = _holidaysByYear.values
        .expand((List<HolidayModel> list) => list)
        .toList();
    merged.sort((HolidayModel a, HolidayModel b) => a.date.compareTo(b.date));
    return merged;
  }

  List<HolidayModel> holidaysForYear(int year) {
    return _holidaysByYear[year] ?? const <HolidayModel>[];
  }

  /// Mengembalikan daftar hari libur nasional yang akan datang mulai hari ini.
  List<HolidayModel> get upcomingHolidays {
    final DateTime today = DateHelper.dateOnly(DateTime.now());
    return allLoadedHolidays
        .where((HolidayModel h) => !h.date.isBefore(today))
        .toList();
  }

  /// Mencari apakah tanggal tertentu bertepatan dengan hari libur nasional / cuti bersama.
  HolidayModel? holidayOnDate(DateTime date) {
    final DateTime target = DateHelper.dateOnly(date);
    final List<HolidayModel> yearList =
        _holidaysByYear[target.year] ?? const <HolidayModel>[];
    for (final HolidayModel item in yearList) {
      if (DateHelper.isSameDay(item.date, target)) {
        return item;
      }
    }
    return null;
  }

  /// Memuat data hari libur dari REST API untuk tahun tertentu (beserta tahun berikutnya
  /// apabila sedang berada di akhir tahun) dan mengembalikan Future untuk `FutureBuilder`.
  Future<List<HolidayModel>> fetchHolidaysForYear(
    int year, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _holidaysByYear.containsKey(year)) {
      return _holidaysByYear[year]!;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<HolidayModel> fetched = await _holidayService.fetchHolidays(
        year: year,
      );
      _holidaysByYear[year] = fetched;

      // Apabila sudah bulan November/Desember, muat juga tahun berikutnya secara latar
      // agar kartu "Libur Nasional Mendatang" di Dashboard selalu relevan.
      if (year == DateTime.now().year &&
          DateTime.now().month >= 11 &&
          !_holidaysByYear.containsKey(year + 1)) {
        try {
          final List<HolidayModel> nextYear = await _holidayService
              .fetchHolidays(year: year + 1);
          _holidaysByYear[year + 1] = nextYear;
        } catch (_) {}
      }

      _errorMessage = null;
      return fetched;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
