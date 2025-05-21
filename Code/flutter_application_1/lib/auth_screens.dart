import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/auth_widget.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: AuthWidget(), // Just the form widget
          ),
        ),
      ),
    );
  }
}