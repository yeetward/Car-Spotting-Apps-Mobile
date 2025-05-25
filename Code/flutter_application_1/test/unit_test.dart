// test/utils/auth_utils_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utilsfile/auth_utils.dart';
import 'package:flutter_application_1/utilsfile/date_utilis.dart';

void main() {
  group('AuthUtils.getErrorMessage', () {
    test('returns correct message for user-not-found', () {
      expect(
        AuthUtils.getErrorMessage('user-not-found'),
        'No user found with this email',
      );
    });

    test('returns correct message for wrong-password', () {
      expect(
        AuthUtils.getErrorMessage('wrong-password'),
        'Incorrect password',
      );
    });

    test('returns correct message for email-already-in-use', () {
      expect(
        AuthUtils.getErrorMessage('email-already-in-use'),
        'Email already in use',
      );
    });

    test('returns correct message for weak-password', () {
      expect(
        AuthUtils.getErrorMessage('weak-password'),
        'Password is too weak',
      );
    });

    test('returns correct message for invalid-email', () {
      expect(
        AuthUtils.getErrorMessage('invalid-email'),
        'Invalid email address',
      );
    });

    test('returns default message for unknown error code', () {
      expect(
        AuthUtils.getErrorMessage('unknown-error'),
        'Authentication failed. Please try again.',
      );
    });
  });

  group('DateUtils.formatDate', () {
    test('formats date correctly', () {
      final date = DateTime(2023, 5, 15);
      expect(DateUtils.formatDate(date), '15/5/2023');
    });

    test('returns "Unknown date" for null input', () {
      expect(DateUtils.formatDate(null), 'Unknown date');
    });

    test('handles single-digit day and month', () {
      final date = DateTime(2023, 1, 2);
      expect(DateUtils.formatDate(date), '2/1/2023');
    });
  });
}