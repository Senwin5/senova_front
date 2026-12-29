import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/home_screen/home_screen.dart';
import 'package:senova_front/services/auth_service.dart';
import 'package:senova_front/welcome/onboarding_screen.dart';
import 'package:senova_front/welcome/splash_screen.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  await GoogleSignIn.instance.initialize();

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
        scaffoldBackgroundColor: const Color(0xFFFCFAFF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5426A8),
          primary: const Color(0xFF5426A8),
          secondary: const Color(0xFF9B65E8),
          surface: const Color(0xFFFCFAFF),
        ),
        fontFamily: 'Roboto',
      ),

      home: const SplashScreen(),

      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/auth': (context) => const AuthGate(),
      },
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
              child: CircularProgressIndicator(
                color: Color(0xFF5426A8),
              ),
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
                    child: CircularProgressIndicator(
                      color: Color(0xFF5426A8),
                    ),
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