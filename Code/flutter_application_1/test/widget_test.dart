import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Your Home widget example (simplified)
class HomeScreen extends StatelessWidget {
  final FirebaseFirestore firestore;

  HomeScreen({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestore.collection('pictures').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('No pictures available');
        }
        return ListView(
          children: snapshot.data!.docs
              .map((doc) => Text(doc['title'] ?? 'No title'))
              .toList(),
        );
      },
    );
  }
}

// Mockito mocks
class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class MockCollectionReference extends Mock implements CollectionReference<Map<String, dynamic>> {}
class MockQuerySnapshot extends Mock implements QuerySnapshot<Map<String, dynamic>> {}
class MockQueryDocumentSnapshot extends Mock implements QueryDocumentSnapshot<Map<String, dynamic>> {}

void main() {
  testWidgets('HomeScreen shows "No pictures available" when empty',
      (WidgetTester tester) async {
    // Setup mocks
    final mockFirestore = MockFirebaseFirestore();
    final mockCollection = MockCollectionReference();
    final mockQuerySnapshot = MockQuerySnapshot();

    // Mock Firestore collection() method
    when(mockFirestore.collection('pictures')).thenReturn(mockCollection);

    // Mock snapshots() stream to emit empty QuerySnapshot
    when(mockCollection.snapshots())
        .thenAnswer((_) => Stream.value(mockQuerySnapshot));

    // Mock docs to be empty list
    when(mockQuerySnapshot.docs).thenReturn([]);

    // Build our widget with the mocked Firestore
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(firestore: mockFirestore),
      ),
    );

    // Wait for the StreamBuilder to rebuild
    await tester.pumpAndSettle();

    // Verify 'No pictures available' text is shown
    expect(find.text('No pictures available'), findsOneWidget);
  });

  testWidgets('HomeScreen shows titles from Firestore documents', (WidgetTester tester) async {
  final mockFirestore = MockFirebaseFirestore();
  final mockCollection = MockCollectionReference();
  final mockQuerySnapshot = MockQuerySnapshot();
  final mockDoc1 = MockQueryDocumentSnapshot();
  final mockDoc2 = MockQueryDocumentSnapshot();

  // 🔧 Ensure this returns the mockCollection
  when(mockFirestore.collection('pictures')).thenReturn(mockCollection);

  // 🔧 Return a stream emitting a snapshot
  when(mockCollection.snapshots()).thenAnswer((_) => Stream.value(mockQuerySnapshot));

  // 🔧 Set up docs
  when(mockQuerySnapshot.docs).thenReturn([mockDoc1, mockDoc2]);

  // 🔧 Set up individual doc data
  when(mockDoc1.data()).thenReturn({'title': 'Car 1'});
  when(mockDoc2.data()).thenReturn({'title': 'Car 2'});

  // 🔧 Set up [] operator for doc['title']
  when(mockDoc1['title']).thenReturn('Car 1');
  when(mockDoc2['title']).thenReturn('Car 2');

  // ✅ Build the widget
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(firestore: mockFirestore),
    ),
  );

  await tester.pumpAndSettle();

  // ✅ Check results
  expect(find.text('Car 1'), findsOneWidget);
  expect(find.text('Car 2'), findsOneWidget);
});

}