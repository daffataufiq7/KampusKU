import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/holiday_model.dart';

class HolidayApiException implements Exception {
  final String message;
  const HolidayApiException(this.message);

  @override
  String toString() => message;
}

class HolidayService {
  final http.Client _client;

  HolidayService({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil daftar Hari Libur Nasional Indonesia dari REST API publik via HTTPS.
  Future<List<HolidayModel>> fetchHolidays({int? year}) async {
    final int targetYear = year ?? DateTime.now().year;
    final Uri uri = ApiConfig.holidaysByYearUri(targetYear);

    if (uri.scheme.toLowerCase() != 'https') {
      throw const HolidayApiException(
        'Konfigurasi endpoint API wajib menggunakan protokol aman HTTPS.',
      );
    }

    try {
      final Map<String, String> headers = <String, String>{
        'Accept': 'application/json',
        if (ApiConfig.apiKey.isNotEmpty)
          'Authorization': 'Bearer ${ApiConfig.apiKey}',
      };

      final http.Response response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw HolidayApiException(
          'Server mengembalikan status HTTP ${response.statusCode}. Silakan coba lagi.',
        );
      }

      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> rawList;

      if (decoded is Map<String, dynamic>) {
        if (decoded['data'] is List<dynamic>) {
          rawList = decoded['data'] as List<dynamic>;
        } else {
          throw const FormatException(
            'Struktur objek JSON tidak memuat daftar hari libur yang valid.',
          );
        }
      } else if (decoded is List<dynamic>) {
        rawList = decoded;
      } else {
        throw const FormatException('Respons server bukan format JSON valid.');
      }

      final List<HolidayModel> holidays =
          rawList
              .whereType<Map<String, dynamic>>()
              .map(HolidayModel.fromJson)
              .toList()
            ..sort(
              (HolidayModel a, HolidayModel b) => a.date.compareTo(b.date),
            );

      return holidays;
    } on TimeoutException {
      throw const HolidayApiException(
        'Waktu permintaan ke server hari libur habis (timeout). Periksa koneksi internet Anda.',
      );
    } on SocketException {
      throw const HolidayApiException(
        'Tidak dapat terhubung ke internet. Pastikan jaringan aktif lalu tekan Coba Lagi.',
      );
    } on FormatException {
      throw const HolidayApiException(
        'Format data JSON dari server hari libur tidak valid.',
      );
    } on HolidayApiException {
      rethrow;
    } catch (_) {
      throw const HolidayApiException(
        'Terjadi kendala saat memuat data hari libur nasional.',
      );
    }
  }
}
