import 'date_helper.dart';

class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _nimRegex = RegExp(r'^[0-9]{6,18}$');

  static String? requiredField(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldLabel wajib diisi';
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    if (value.trim().length < 3) {
      return 'Nama lengkap minimal 3 karakter';
    }
    return null;
  }

  static String? validateNim(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'NIM wajib diisi';
    }
    if (!_nimRegex.hasMatch(value.trim())) {
      return 'NIM harus berupa angka (6-18 digit)';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi kata sandi wajib diisi';
    }
    if (value != password) {
      return 'Konfirmasi kata sandi tidak sesuai';
    }
    return null;
  }

  /// Memvalidasi jam selesai harus lebih besar dari jam mulai.
  static String? validateTimeRange(String startTime, String endTime) {
    final int startMinutes = DateHelper.timeStringToMinutes(startTime);
    final int endMinutes = DateHelper.timeStringToMinutes(endTime);
    if (startMinutes < 0 || endMinutes < 0) {
      return 'Format jam perkuliahan tidak valid';
    }
    if (endMinutes <= startMinutes) {
      return 'Jam selesai harus lebih besar dari jam mulai';
    }
    return null;
  }
}
