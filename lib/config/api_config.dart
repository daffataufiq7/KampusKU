class ApiConfig {
  ApiConfig._();

  /// Base URL REST API publik Hari Libur Nasional Indonesia (HTTPS, tanpa API Key).
  static const String holidayBaseUrl = 'https://tanggalmerah.upset.dev';

  /// Path endpoint pengambilan daftar hari libur per tahun.
  static const String holidaysPath = '/api/holidays';

  /// Batas waktu tunggu (timeout) maksimum untuk request HTTP.
  static const Duration requestTimeout = Duration(seconds: 12);

  /// Opsional: apabila di masa depan berpindah ke API berbayar yang memerlukan kunci,
  /// kunci diambil melalui `--dart-define=HOLIDAY_API_KEY=...` dan TIDAK di-hardcode.
  static const String apiKey = String.fromEnvironment(
    'HOLIDAY_API_KEY',
    defaultValue: '',
  );

  /// Membentuk URI lengkap endpoint hari libur berdasarkan tahun.
  static Uri holidaysByYearUri(int year) {
    return Uri.parse('$holidayBaseUrl$holidaysPath')
        .replace(queryParameters: <String, String>{'year': year.toString()});
  }
}
