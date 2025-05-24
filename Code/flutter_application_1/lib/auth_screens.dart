import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_widget.dart';

class AuthScreen extends StatelessWidget {
  final FirebaseAuth auth;
  
  const AuthScreen({Key? key, required this.auth}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(),
          child: Center(
            child: AuthWidget(auth: auth),
          ),
        ),
      ),
    );
  }
}