import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/Screen/auth_widget.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Custom Mock to simulate error on sign-in
class MockFirebaseAuthWithError extends MockFirebaseAuth {
  final bool throwOnSignIn;

  MockFirebaseAuthWithError({this.throwOnSignIn = false});

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    if (throwOnSignIn) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No user found for that email.',
      );
    }
    return super.signInWithEmailAndPassword(email: email, password: password);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
  });

  group('Firebase Auth Integration Tests', () {
    late MockFirebaseAuth mockAuth;

    testWidgets('Successful login flow', (WidgetTester tester) async {
      final mockUser = MockUser(
        isAnonymous: false,
        uid: 'someuid',
        email: 'test@example.com',
      );

      mockAuth = MockFirebaseAuth(signedIn: true, mockUser: mockUser);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthWidget(auth: mockAuth),
        ),
      );

      await tester.pump();

      await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(mockAuth.currentUser, isNotNull);
      expect(mockAuth.currentUser!.email, 'test@example.com');
    });

    testWidgets('Failed login shows error message', (WidgetTester tester) async {
      mockAuth = MockFirebaseAuthWithError(throwOnSignIn: true);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthWidget(auth: mockAuth),
        ),
      );

      await tester.pump();

      await tester.enterText(find.byType(TextField).at(0), 'wrong@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'wrongpassword');

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(find.text('No user found with this email'), findsOneWidget);
    });

    testWidgets('Successful registration flow', (WidgetTester tester) async {
      final mockUser = MockUser(
        isAnonymous: false,
        uid: 'newuseruid',
        email: 'new@example.com',
      );

      mockAuth = MockFirebaseAuth();

      await tester.pumpWidget(
        MaterialApp(
          home: AuthWidget(auth: mockAuth),
        ),
      );

      await tester.pump();

      await tester.tap(find.text("Don't have an account? Sign Up"));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'new@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.enterText(find.byType(TextField).at(2), 'password123');

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('Registration successful! Please login'), findsOneWidget);
    });
  });
}
