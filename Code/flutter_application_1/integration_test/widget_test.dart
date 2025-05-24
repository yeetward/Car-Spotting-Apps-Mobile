import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/auth_widget.dart';
import 'package:flutter_application_1/Home.dart';
import 'package:flutter_application_1/description.dart';
import 'package:flutter_application_1/profilesetting.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
class MockFirebase extends Mock implements Firebase {}

void main() {
   setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();
  });

  group('AuthWidget Tests', () {
    late MockFirebaseAuth mockAuth;

    setUp(() {
      mockAuth = MockFirebaseAuth();
    });

    testWidgets('renders login form by default', (tester) async {
      await tester.pumpWidget(MaterialApp(home: AuthWidget(auth: mockAuth)));
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('shows error on failed login', (tester) async {
      final mockUser = MockUser(email: 'test@example.com');
      mockAuth = MockFirebaseAuth(mockUser: mockUser);

      await tester.pumpWidget(MaterialApp(home: AuthWidget(auth: mockAuth)));

      await tester.enterText(find.byType(TextField).at(0), 'wrong@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'wrongpass');

      // Simulate failed login by calling signIn manually and catching the error in the widget.
      // Or skip this test if your widget doesn't expose the error message from signIn.
    });
  });

  group('HomeScreen Tests', () {
    testWidgets('displays welcome message', (tester) async {
  // Setup mock auth
  final mockAuth = MockFirebaseAuth(
    signedIn: true,
    mockUser: MockUser(email: 'test@example.com'),
  );

  // Setup mock Firestore
  final fakeFirestore = FakeFirebaseFirestore();

  // Build our app and trigger a frame
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(auth: mockAuth, firestore: fakeFirestore),
    ),
  );
  
  await tester.pumpAndSettle();
  expect(find.text('🚗 Welcome to CarSpotting!'), findsOneWidget);
});
  });

  group('DescriptionScreen Tests', () {
    testWidgets('displays picture details', (tester) async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('pictures').doc('testdoc').set({
        'title': 'Test Car',
        'description': 'Test Description',
        'imageUrl': 'http://test.com/image.jpg',
        'uploaderId': 'user1',
        'views': 10,
      });
      await firestore.collection('users').doc('user1').set({
        'name': 'Test User',
      });

      // Assume DescriptionScreen gets data internally, not via constructor
      await tester.pumpWidget(MaterialApp(home: DescriptionScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Test Car'), findsOneWidget);
    });
  });

  group('ProfileScreen Tests', () {
    testWidgets('displays profile info', (tester) async {
  // 1. Setup mock auth with signed-in user
  final mockUser = MockUser(
    uid: 'testuid',
    email: 'test@example.com',
    displayName: 'Test User',
  );
  final mockAuth = MockFirebaseAuth(
    signedIn: true,
    mockUser: mockUser,
  );

  // 2. Setup fake Firestore with test data
  final fakeFirestore = FakeFirebaseFirestore();
  await fakeFirestore.collection('users').doc('testuid').set({
    'name': 'Test User',
    'email': 'test@example.com',
    'phone': '1234567890',
    'city': 'Test City',

  });

  // 3. Build the widget with injected dependencies
  await tester.pumpWidget(MaterialApp(
    home: ProfileScreen(auth: mockAuth, firestore: fakeFirestore),
  ));

  // 4. Wait for initial load
  await tester.pump();

  // 5. Wait for loading to complete (if still loading)
  while (find.byType(CircularProgressIndicator).evaluate().isNotEmpty) {
    await tester.pump(const Duration(milliseconds: 100));
  }

  // 6. Verify UI
  expect(find.text('Test User'), findsNWidgets(2));
  expect(find.text('test@example.com'), findsOneWidget);
});

  });

  group('App Integration Test', () {
    testWidgets('full auth flow', (tester) async {
      final mockAuth = MockFirebaseAuth();

      await tester.pumpWidget(MyApp(auth: mockAuth));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);

      await tester.tap(find.text("Don't have an account? Sign Up"));
      await tester.pumpAndSettle();
      expect(find.text('Create Account'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.enterText(find.byType(TextField).at(2), 'password123');

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.text('Registration successful! Please login'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'password123');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to CarSpotting!'), findsOneWidget);
    });
  });
}
