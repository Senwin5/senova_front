
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:senova_front/welcome/welcome_screen.dart';
import 'package:senova_front/welcome/onboarding_screen.dart';
import 'package:senova_front/welcome/splash_screen.dart';

import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/home_screen/home_screen.dart';
import 'package:senova_front/screens/profile/edit_profile_screen.dart';
import 'package:senova_front/screens/profile/profile_screen.dart';
import 'package:senova_front/screens/profile/profile_photo_screen.dart';
import 'package:senova_front/screens/profile/dating_preferences_screen.dart';
import 'package:senova_front/screens/blueprint/blueprint_screen.dart';

import 'package:senova_front/services/auth_service.dart';
import 'package:senova_front/services/profile_service.dart';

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
        '/welcome': (context) => const WelcomeScreen(),
        '/auth': (context) => const AuthGate(),
        '/profile': (context) => const ProfileScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/profile-photos': (context) => const ProfilePhotoScreen(),
        '/dating-preferences': (context) =>
            const DatingPreferencesScreen(),
        '/blueprint': (context) => const BlueprintScreen(),
      },
    );
  }
}

// ============================================================
// AUTHENTICATION GATE
// ============================================================

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> _loginFuture;

  @override
  void initState() {
    super.initState();
    _loginFuture = AuthService.isLoggedIn();
  }

  void _retry() {
    setState(() {
      _loginFuture = AuthService.isLoggedIn();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _loginFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (snapshot.hasError) {
          return ErrorScreen(
            message: 'Could not check your login status.',
            onRetry: _retry,
          );
        }

        if (snapshot.data != true) {
          return const LoginScreen();
        }

        return const OnboardingGate();
      },
    );
  }
}

// ============================================================
// PROFILE AND BLUEPRINT ONBOARDING GATE
// ============================================================

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late Future<Map<String, dynamic>> _profileFuture;
  late Future<Map<String, dynamic>> _blueprintFuture;
  late Future<String> _usernameFuture;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  void _loadAccount() {
    _profileFuture = ProfileService.getProfile();
    _blueprintFuture = ProfileService.getBlueprint();
    _usernameFuture = AuthService.getUsername();
  }

  void _retry() {
    if (!mounted) return;

    setState(() {
      _loadAccount();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _profileFuture,
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (profileSnapshot.hasError) {
          return ErrorScreen(
            message: profileSnapshot.error.toString(),
            onRetry: _retry,
          );
        }

        final profile = profileSnapshot.data ?? {};

        final profileComplete =
            profile['is_profile_complete'] == true;

        if (!profileComplete) {
          return ProfileSetupRequiredScreen(
            profile: profile,
            onProfileUpdated: _retry,
          );
        }

        return FutureBuilder<Map<String, dynamic>>(
          future: _blueprintFuture,
          builder: (context, blueprintSnapshot) {
            if (blueprintSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const LoadingScreen();
            }

            if (blueprintSnapshot.hasError) {
              return ErrorScreen(
                message: blueprintSnapshot.error.toString(),
                onRetry: _retry,
              );
            }

            final blueprint = blueprintSnapshot.data ?? {};

            final blueprintComplete =
                blueprint['is_completed'] == true;

            if (!blueprintComplete) {
              return BlueprintScreen(
                requiredForOnboarding: true,
                onCompleted: _retry,
              );
            }

            return FutureBuilder<String>(
              future: _usernameFuture,
              builder: (context, usernameSnapshot) {
                if (usernameSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const LoadingScreen();
                }

                return HomeScreen(
                  username: usernameSnapshot.data ?? 'User',
                );
              },
            );
          },
        );
      },
    );
  }
}

// ============================================================
// PROFILE SETUP REQUIRED SCREEN
// ============================================================

class ProfileSetupRequiredScreen extends StatelessWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onProfileUpdated;

  const ProfileSetupRequiredScreen({
    super.key,
    required this.profile,
    required this.onProfileUpdated,
  });

  static const purple = Color(0xFF5426A8);

  @override
  Widget build(BuildContext context) {
    final photos = profile['photos'] is List
        ? profile['photos'] as List
        : [];

    final hasPhotos = photos.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: purple,
                  size: 55,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Let’s complete your profile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Before discovering meaningful connections, '
                  'we need a few details about you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 30),

                _setupItem(
                  Icons.person_outline,
                  'Personal details',
                  'Add your name, bio and other information',
                  () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                          profile: profile,
                        ),
                      ),
                    );

                    onProfileUpdated();
                  },
                ),

                const SizedBox(height: 12),

                _setupItem(
                  Icons.photo_camera_outlined,
                  'Profile photos',
                  hasPhotos
                      ? 'Your photo may still need approval'
                      : 'Upload a photo of yourself',
                  () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfilePhotoScreen(),
                      ),
                    );

                    onProfileUpdated();
                  },
                ),

                const SizedBox(height: 25),

                const Text(
                  'Your primary photo must be approved before '
                  'your profile can be marked complete.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                TextButton.icon(
                  onPressed: onProfileUpdated,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Check profile completion'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _setupItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: purple.withValues(alpha: 0.1),
          child: Icon(icon, color: purple),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}

// ============================================================
// LOADING SCREEN
// ============================================================

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          color: Color(0xFF5426A8),
        ),
      ),
    );
  }
}

// ============================================================
// ERROR SCREEN
// ============================================================

class ErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorScreen({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: Colors.grey,
              ),

              const SizedBox(height: 16),

              const Text(
                'Unable to load your account',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                message,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
 