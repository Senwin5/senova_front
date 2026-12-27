import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/home_screen/home_screen.dart';
import 'package:senova_front/services/auth_service.dart';

void main() {
  runApp(const SenovaApp());
}

class SenovaApp extends StatelessWidget {
  const SenovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SENOVA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF5426A8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5426A8),
        ),
        useMaterial3: true,
      ),
      home: FutureBuilder<bool>(
        future: AuthService.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return snapshot.data == true
              ? const HomeScreen(username: 'User',)
              : const LoginScreen();
        },
      ),
    );
  }
}