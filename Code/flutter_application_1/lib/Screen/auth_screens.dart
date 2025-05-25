import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_widget.dart';

// AuthScreen is a StatelessWidget that serves as the authentication screen
class AuthScreen extends StatelessWidget {
  final FirebaseAuth auth; // FirebaseAuth instance for authentication services
  
  // Constructor with required FirebaseAuth instance
  const AuthScreen({Key? key, required this.auth}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(),
          child: Center(
            // Display the custom AuthWidget in the center of the screen
            // and pass the FirebaseAuth instance to it
            child: AuthWidget(auth: auth),
          ),
        ),
      ),
    );
  }
}