import 'package:flutter/material.dart';
import 'package:senova_front/screens/home_screen/home_screen.dart';
import 'package:senova_front/services/auth_service.dart';
import 'register_screen.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await AuthService.login(email: _email.text.trim(), password: _password.text);
      final user = result is Map && result['user'] is Map ? result['user'] as Map : {};
      final username = (user['username'] ?? _email.text.trim().split('@').first).toString();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(username: username)),
        (_) => false,
      );
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 56,
                          width: 56,
                          decoration: BoxDecoration(color: const Color(0xFF512DA8), borderRadius: BorderRadius.circular(17)),
                          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 29),
                        ),
                        const SizedBox(width: 14),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SENOVA', style: TextStyle(fontSize: 20, letterSpacing: 2.4, fontWeight: FontWeight.w900, color: Color(0xFF33204F))),
                            Text('A better way to stay connected', style: TextStyle(fontSize: 12, color: Color(0xFF777181))),
                          ],
                        ),
                        const Spacer(),
                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF2EAD72), shape: BoxShape.circle)),
                      ],
                    ),
                    const SizedBox(height: 66),
                    const Text('Welcome back', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF241B35))),
                    const SizedBox(height: 9),
                    const Text('Sign in to continue to your SENOVA account.', style: TextStyle(color: Color(0xFF777181), height: 1.5)),
                    const SizedBox(height: 34),
                    const Text('Email address', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF443A52))),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(hintText: 'you@example.com', prefixIcon: Icon(Icons.email_outlined)),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Enter your email';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    const Text('Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF443A52))),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        ),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Enter your password' : null,
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: _loading ? null : _login,
                      child: _loading
                          ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Sign in'),
                    ),
                    const SizedBox(height: 22),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text("New to SENOVA? ", style: TextStyle(color: Color(0xFF777181))),
                          TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                            child: const Text('Create an account', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 42),
                    const Center(
                      child: Text('SECURE  •  SIMPLE  •  SENOVA', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: Color(0xFF9A93A4), fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
