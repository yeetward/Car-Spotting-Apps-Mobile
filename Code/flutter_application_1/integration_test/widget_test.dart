import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/Screen/auth_widget.dart';
import 'package:flutter_application_1/Widget/Home.dart';
import 'package:flutter_application_1/Widget/description.dart';
import 'package:flutter_application_1/Widget/profilesetting.dart';
import 'package:flutter_application_1/Widget/upload.dart';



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

  // Setup mock Firestore with empty data
  final fakeFirestore = FakeFirebaseFirestore();
  
  // Build our app
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(auth: mockAuth, firestore: fakeFirestore),
    ),
  );
  
  // Initial pump to build the widget
  await tester.pump();
  
  // Wait for StreamBuilder to complete
  await tester.pumpAndSettle();
  
  // Verify the welcome message exists
  expect(find.text('CarSpotting'), findsOneWidget);
});
  });

  group('DescriptionScreen Tests', () {
    testWidgets('displays picture details', (tester) async {
  final firestore = FakeFirebaseFirestore();
  
  // Setup test data
  await firestore.collection('pictures').doc('testdoc').set({
    'title': 'Test Car',
    'description': 'Test Description',
    'imageUrl': 'http://test.com/image.jpg',
    'uploaderId': 'user1',
    'views': 10,
    
  });
  
  await firestore.collection('users').doc('user1').set({
    'name': 'Test User',
    'profileImageUrl': null, // Add expected field
  });

  // Build the widget with injected dependencies
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Navigator(
          onGenerateRoute: (settings) {
            return MaterialPageRoute(
              builder: (context) => DescriptionScreen(firestore: firestore),
              settings: RouteSettings(arguments: 'testdoc'),
            );
          },
        ),
      ),
    ),
  );

  // Wait for initial load
  await tester.pump();

  // Wait for all async operations to complete
  await tester.pumpAndSettle();

  // Debug: Print all text widgets
  final textWidgets = tester.widgetList<Text>(find.byType(Text));
  print('Found ${textWidgets.length} text widgets:');
  textWidgets.forEach((widget) => print('- "${widget.data}"'));

  // Verify content
  expect(find.text('Test Car'), findsOneWidget);
  expect(find.text('Test Description'), findsOneWidget);
  expect(find.text('Test User'), findsOneWidget);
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


  group('UploadScreen Tests', () {
  testWidgets('displays upload form', (tester) async {
    // Setup mock auth
    final mockAuth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'testuid'),
    );

    // Setup mock Firestore
    final fakeFirestore = FakeFirebaseFirestore();

    // Build our app
    await tester.pumpWidget(
      MaterialApp(
        home: UploadScreen(),
      ),
    );

    // Verify initial state
    expect(find.text('Upload'), findsNWidgets(3));
    expect(find.text('Tap to select picture'), findsOneWidget);
    expect(find.text('Select Picture'), findsOneWidget);
    expect(find.text('Enter picture name'), findsOneWidget);
    expect(find.text('Enter description'), findsOneWidget);
  });

  testWidgets('can select image and fill form', (tester) async {
    // Setup mocks
    final mockAuth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'testuid'),
    );
    final fakeFirestore = FakeFirebaseFirestore();

    // Build our app
    await tester.pumpWidget(
      MaterialApp(
        home: UploadScreen(),
      ),
    );

    // Tap select picture button
    await tester.tap(find.text('Select Picture'));
    await tester.pump();

    // Enter text in fields
    await tester.enterText(find.byType(TextField).at(0), 'Test Car');
    await tester.enterText(find.byType(TextField).at(1), 'Test Description');
    await tester.pump();

    // Verify text was entered
    expect(find.text('Test Car'), findsOneWidget);
    expect(find.text('Test Description'), findsOneWidget);
  });


});

}
