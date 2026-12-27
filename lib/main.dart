
import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/home_screen/home_screen.dart';
import 'package:senova_front/services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5426A8),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> loginFuture;

  @override
  void initState() {
    super.initState();
    loginFuture = AuthService.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: loginFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    loginFuture = AuthService.isLoggedIn();
                  });
                },
                child: const Text('Retry login check'),
              ),
            ),
          );
        }

        if (snapshot.data == true) {
          return FutureBuilder<String>(
            future: AuthService.getUsername(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              return HomeScreen(
                username: userSnapshot.data ?? 'User',
              );
            },
          );
        }

        return const LoginScreen();
      },
    );
  }
}
