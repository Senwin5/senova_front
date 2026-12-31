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

// ============================================================
// COLORS
// ============================================================

class SenovaColors {
  static const purple = Color(0xFF5426A8);
  static const deepPurple = Color(0xFF32105F);
  static const lavender = Color(0xFFF1EBF8);
  static const background = Color(0xFFFCFAFF);
  static const text = Color(0xFF292333);
  static const grey = Color(0xFF77717F);
  static const border = Color(0xFFE9E3EF);
}

// ============================================================
// MAIN
// ============================================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  await GoogleSignIn.instance.initialize(
    serverClientId: '402298229747-mimt71iiirbdba2cgn37f4lktpdjmttg.apps.googleusercontent.com',
  );

  runApp(const SenovaApp());
}

// ============================================================
// APP
// ============================================================

class SenovaApp extends StatelessWidget {
  const SenovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SENOVA',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: SenovaColors.background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: SenovaColors.purple,
          primary: SenovaColors.purple,
          secondary: SenovaColors.deepPurple,
          surface: Colors.white,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: SenovaColors.background,
          foregroundColor: SenovaColors.deepPurple,
          elevation: 0,
          centerTitle: true,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: SenovaColors.purple,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SenovaColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SenovaColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: SenovaColors.purple,
              width: 1.5,
            ),
          ),
        ),
      ),

      home: const SplashScreen(),

      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/auth': (context) => const AuthGate(),
        '/profile': (context) => const ProfileScreen(),
        '/edit-profile': (context) => const EditProfileScreen(),
        '/profile-photos': (context) => const ProfilePhotoScreen(),
        '/dating-preferences': (context) => const DatingPreferencesScreen(),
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
// ONBOARDING GATE
// ============================================================

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late Future<Map<String, dynamic>> _profileFuture;
  Future<Map<String, dynamic>>? _preferencesFuture;
  Future<Map<String, dynamic>>? _blueprintFuture;
  late Future<String> _usernameFuture;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  void _loadAccount() {
    _profileFuture = ProfileService.getProfile();
    _preferencesFuture = null;
    _blueprintFuture = null;
    _usernameFuture = AuthService.getUsername();
  }

  void _retry() {
    if (!mounted) return;

    setState(() {
      _loadAccount();
    });
  }

  Widget _buildBlueprintGate() {
    _blueprintFuture ??= ProfileService.getBlueprint();

    return FutureBuilder<Map<String, dynamic>>(
      future: _blueprintFuture!,
      builder: (context, blueprintSnapshot) {
        if (blueprintSnapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (blueprintSnapshot.hasError) {
          return ErrorScreen(
            message: blueprintSnapshot.error.toString(),
            onRetry: _retry,
          );
        }

        final blueprint = blueprintSnapshot.data ?? {};
        final blueprintComplete = blueprint['is_completed'] == true;

        debugPrint('MY BLUEPRINT DATA: $blueprint');
        debugPrint('IS BLUEPRINT COMPLETE: $blueprintComplete');

        if (!blueprintComplete) {
          return BlueprintScreen(
            requiredForOnboarding: true,
            onCompleted: _retry,
          );
        }

        return FutureBuilder<String>(
          future: _usernameFuture,
          builder: (context, usernameSnapshot) {
            if (usernameSnapshot.connectionState == ConnectionState.waiting) {
              return const LoadingScreen();
            }

            return HomeScreen(username: usernameSnapshot.data ?? 'User');
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _profileFuture,
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (profileSnapshot.hasError) {
          return ErrorScreen(
            message: profileSnapshot.error.toString(),
            onRetry: _retry,
          );
        }

        final profile = profileSnapshot.data ?? {};
        final profileComplete = profile['is_profile_complete'] == true;

        // STEP 1: COMPLETE PROFILE
        if (!profileComplete) {
          return ProfileSetupRequiredScreen(
            profile: profile,
            onProfileUpdated: _retry,
          );
        }

        // STEP 2: LOAD DATING PREFERENCES
        _preferencesFuture ??= ProfileService.getPreferences();

        return FutureBuilder<Map<String, dynamic>>(
          future: _preferencesFuture!,
          builder: (context, preferencesSnapshot) {
            if (preferencesSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const LoadingScreen();
            }

            if (preferencesSnapshot.hasError) {
              return ErrorScreen(
                message: preferencesSnapshot.error.toString(),
                onRetry: _retry,
              );
            }

            final preferences = preferencesSnapshot.data ?? {};

            final preferencesComplete = preferences['is_completed'] == true;

            debugPrint('MY PREFERENCES DATA: $preferences');
            debugPrint('PREFERENCES COMPLETE: $preferencesComplete');

            if (!preferencesComplete) {
              return DatingPreferencesScreen(
                requiredForOnboarding: true,
                onCompleted: _retry, 
              );
            }

            // STEP 3: COMPLETE CONNECTION BLUEPRINT
            return _buildBlueprintGate();
          },
        );
      },
    );
  }
}

// ============================================================
// PROFILE SETUP SCREEN
// ============================================================

class ProfileSetupRequiredScreen extends StatelessWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onProfileUpdated;

  const ProfileSetupRequiredScreen({
    super.key,
    required this.profile,
    required this.onProfileUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final photos = profile['photos'] is List ? profile['photos'] as List : [];

    final hasPhotos = photos.isNotEmpty;

    return Scaffold(
      backgroundColor: SenovaColors.background,

      appBar: AppBar(
        title: const Text(
          'SENOVA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: SenovaColors.deepPurple,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: SenovaColors.purple,
                size: 38,
              ),

              const SizedBox(height: 20),

              const Text(
                'Complete your profile',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: SenovaColors.deepPurple,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Tell us a little about yourself before '
                'discovering meaningful connections.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: SenovaColors.grey,
                ),
              ),

              const SizedBox(height: 30),

              _setupItem(
                icon: Icons.person_outline,
                title: 'Personal details',
                subtitle: 'Add your name, bio and other information',
                onTap: () async {
                  final result = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(profile: profile),
                    ),
                  );

                  if (!context.mounted) return;

                  if (result == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Personal details saved successfully!'),
                        backgroundColor: SenovaColors.purple,
                      ),
                    );

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfilePhotoScreen(),
                      ),
                    );

                    if (!context.mounted) return;

                    onProfileUpdated();
                  }
                },
              ),

              const SizedBox(height: 14),

              _setupItem(
                icon: Icons.photo_camera_outlined,
                title: 'Profile photos',
                subtitle: hasPhotos
                    ? 'Manage your uploaded photos'
                    : 'Upload a photo of yourself',
                onTap: () async {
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

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: SenovaColors.lavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: SenovaColors.purple),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Add your personal details and a primary '
                        'photo to complete your profile.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: SenovaColors.deepPurple,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onProfileUpdated,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Check profile completion'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _setupItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: SenovaColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: SenovaColors.lavender,
          child: Icon(icon, color: SenovaColors.purple),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: SenovaColors.text,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: SenovaColors.grey, fontSize: 12),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: SenovaColors.purple,
          size: 15,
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
      backgroundColor: SenovaColors.background,
      body: Center(
        child: CircularProgressIndicator(
          color: SenovaColors.purple,
          strokeWidth: 3,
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

  const ErrorScreen({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SenovaColors.background,

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 45,
                color: SenovaColors.purple,
              ),

              const SizedBox(height: 18),

              const Text(
                'Unable to load your account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: SenovaColors.deepPurple,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: SenovaColors.grey,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: 160,
                child: ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
