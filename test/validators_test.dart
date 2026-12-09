import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/utils/validators.dart';

void main() {
  group('Validators Unit Tests', () {
    test('validateEmail menerima email valid dan menolak email salah', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('bukan-email'), isNotNull);
      expect(Validators.validateEmail('daffa.2024@student.uny.ac.id'), isNull);
    });

    test('validateNim hanya menerima angka 6-18 digit', () {
      expect(Validators.validateNim(''), isNotNull);
      expect(Validators.validateNim('12345'), isNotNull);
      expect(Validators.validateNim('24051A30086'), isNotNull);
      expect(Validators.validateNim('24051130086'), isNull);
    });

    test('validatePassword & validateConfirmPassword memeriksa kesesuaian', () {
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('kampusku123'), isNull);
      expect(
        Validators.validateConfirmPassword('beda123', 'kampusku123'),
        isNotNull,
      );
      expect(
        Validators.validateConfirmPassword('kampusku123', 'kampusku123'),
        isNull,
      );
    });

    test('validateTimeRange memastikan jam selesai > jam mulai', () {
      expect(Validators.validateTimeRange('09:10', '07:30'), isNotNull);
      expect(Validators.validateTimeRange('09:10', '09:10'), isNotNull);
      expect(Validators.validateTimeRange('07:30', '09:10'), isNull);
    });
  });
}
