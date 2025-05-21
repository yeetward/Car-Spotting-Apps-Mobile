import 'package:flutter/material.dart';
import 'package:flutter_application_1/Login.dart';
import 'package:flutter_application_1/Signup.dart';
import 'package:flutter_application_1/Home.dart';
import 'package:flutter_application_1/Description.dart';
import 'package:flutter_application_1/ProfileSetting.dart';
import 'package:flutter_application_1/Upload.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/auth_screens.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/firebase_options.dart';
import 'package:flutter_application_1/auth_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo Sharing App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.active) {
                User? user = snapshot.data;
                if (user != null) {
                  return  HomeScreen();
                } else {
                  return  AuthScreen();
                }
              }
              return const CircularProgressIndicator();
            }),
      routes: {
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignupScreen(),
        '/home': (context) => HomeScreen(),
        '/description': (context) => CarDetailsScreen(),
        '/profile': (context) => ProfileScreen(),
        '/upload': (context) => UploadScreen(),
        '/auth': (context) => AuthScreen(),
      },
    );
  }
}