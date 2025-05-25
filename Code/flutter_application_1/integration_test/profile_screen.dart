// test/utils/auth_utils_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/utilsfile/auth_utils.dart';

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
}