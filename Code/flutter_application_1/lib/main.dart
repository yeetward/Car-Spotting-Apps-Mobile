import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'Widget/Home.dart';
import 'Screen/auth_screens.dart';
import 'Widget/Description.dart';
import 'Widget/ProfileSetting.dart';
import 'Widget/Upload.dart';
import 'Screen/auth_widget.dart';
import 'firebase/firebase_options.dart';


Future<void> main() async {
  // Ensures Flutter engine is initialized before Firebase
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //add delay 
  await Future.delayed(Duration(milliseconds: 300));


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final FirebaseAuth? auth;
  final FirebaseApp? firebaseApp;

  const MyApp({Key? key, this.auth, this.firebaseApp}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use provided FirebaseAuth 
    final FirebaseAuth firebaseAuth = auth ?? FirebaseAuth.instance;

    return MaterialApp(
      title: 'Photo Sharing App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),

      // Display different screens depending on user's authentication state
      home: StreamBuilder<User?>(
        stream: firebaseAuth.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.active) {
            User? user = snapshot.data;
            if (user != null) {
              return HomeScreen(auth: firebaseAuth);
            } else {
              return AuthScreen(auth: firebaseAuth);
            }
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),

      // Named route definitions
      routes: {
        '/home': (context) => HomeScreen(auth: firebaseAuth),
        '/description': (context) => DescriptionScreen(),
        '/profile': (context) => ProfileScreen(),
        '/upload': (context) => UploadScreen(),
        '/auth': (context) => AuthWidget(auth: firebaseAuth),
      },
    );
  }
}

