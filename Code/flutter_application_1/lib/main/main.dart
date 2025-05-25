import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'Widget/Home.dart';
import 'Screen/auth_screens.dart';
import 'Widget/Description.dart';
import 'Widget/ProfileSetting.dart';
import 'Widget/Upload.dart';
import 'Screen/auth_widget.dart';
import 'firebase_options.dart';

class MyApp extends StatelessWidget {
  final FirebaseAuth? auth;
  final FirebaseApp? firebaseApp;

  const MyApp({Key? key, this.auth, this.firebaseApp}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FirebaseAuth firebaseAuth = auth ?? FirebaseAuth.instance;

    return MaterialApp(
      title: 'Photo Sharing App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Future.delayed(Duration(milliseconds: 300));
  runApp(const MyApp());
}