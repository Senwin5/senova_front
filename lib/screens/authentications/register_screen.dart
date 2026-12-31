// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:senova_front/services/auth_service.dart';

import 'otp_screen.dart';
import 'login_screen.dart';

const Color senovaPurple = Color(0xFF5420A8);
const Color senovaDark = Color(0xFF240052);
const Color senovaLight = Color(0xFFF6F1FC);

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  //final _confirmPassword = TextEditingController();
  DateTime? _dateOfBirth;

  bool _obscurePassword = true;
  bool _loading = false;
  bool _googleLoading = false;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final today = DateTime.now();

    final maximumDate = DateTime(today.year - 18, today.month, today.day);

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: maximumDate,
      firstDate: DateTime(1920),
      lastDate: maximumDate,
      helpText: 'Select your date of birth',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: senovaPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF241B35),
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null) {
      setState(() {
        _dateOfBirth = selectedDate;
      });
    }
  }

  Future<void> _register() async {
    if (_loading || _googleLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await AuthService.register(
        username: _username.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        passwordConfirmation: _password.text,
        dateOfBirth: _dateOfBirth!.toIso8601String().split('T').first,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OtpScreen(email: _email.text.trim())),
      );
    } catch (e) {
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleRegister() async {
    if (_loading || _googleLoading) return;

    setState(() => _googleLoading = true);

    try {
      await AuthService.loginWithGoogle();

      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, '/auth', (route) => false);
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _googleLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaLight,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // PURPLE HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(26, 20, 26, 38),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF240052),
                      Color(0xFF5420A8),
                      Color(0xFF7136CC),
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(36),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _logo(),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Create Account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            Text(
                              'Enter your details to get started.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _stepIndicator('01', 'Create account', true),
                        const SizedBox(width: 10),
                        _stepLine(),
                        const SizedBox(width: 10),
                        _stepIndicator('02', 'Verify email', false),
                      ],
                    ),
                  ],
                ),
              ),

              // REGISTRATION FORM
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 30),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 15),

                      _fieldLabel('Username'),
                      const SizedBox(height: 8),
                      _input(
                        controller: _username,
                        hint: 'Choose a username',
                        icon: Icons.person_outline_rounded,
                        validator: _validateUsername,
                      ),

                      const SizedBox(height: 19),

                      _fieldLabel('Email address'),
                      const SizedBox(height: 8),
                      _input(
                        controller: _email,
                        hint: 'you@example.com',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),

                      const SizedBox(height: 19),

                      // DATE OF BIRTH
                      _fieldLabel('Date of birth'),
                      const SizedBox(height: 8),

                      FormField<DateTime>(
                        validator: (_) {
                          if (_dateOfBirth == null) {
                            return 'Please select your date of birth';
                          }
                          return null;
                        },
                        builder: (field) {
                          return InkWell(
                            onTap: _selectDateOfBirth,
                            borderRadius: BorderRadius.circular(15),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                hintText: 'Select your date of birth',
                                prefixIcon: const Icon(
                                  Icons.calendar_month_outlined,
                                  color: senovaPurple,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                errorText: field.errorText,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE8E0F0),
                                  ),
                                ),
                              ),
                              child: Text(
                                _dateOfBirth == null
                                    ? 'Select your date of birth'
                                    : '${_dateOfBirth!.day.toString().padLeft(2, '0')}/'
                                          '${_dateOfBirth!.month.toString().padLeft(2, '0')}/'
                                          '${_dateOfBirth!.year}',
                                style: TextStyle(
                                  color: _dateOfBirth == null
                                      ? Colors.grey
                                      : const Color(0xFF241B35),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 19),

                      _fieldLabel('Password'),
                      const SizedBox(height: 8),
                      _input(
                        controller: _password,
                        hint: 'Create a strong password',
                        icon: Icons.lock_outline_rounded,
                        obscure: _obscurePassword,
                        suffix: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Password is required';
                          }
                          if (v.length < 8) {
                            return 'Use at least 8 characters';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 28),

                      _primaryButton(
                        text: 'Create Account',
                        loading: _loading || _googleLoading,
                        onPressed: _register,
                      ),

                      const SizedBox(height: 22),

                      Center(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Already have an account?',
                              style: TextStyle(
                                color: Color(0xFF777181),
                                fontSize: 13,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'Sign in',
                                style: TextStyle(
                                  color: senovaPurple,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      const SizedBox(height: 18),

                      // DIVIDER
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: Color(0xFFE5DDEC)),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              'OR SIGN UP WITH',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: Color(0xFFE5DDEC)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // GOOGLE SIGN UP BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: (_loading || _googleLoading)
                              ? null
                              : _googleRegister,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF241B35),
                            side: const BorderSide(
                              color: Color(0xFFE5DDEC),
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _googleLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: senovaPurple,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'G',
                                      style: TextStyle(
                                        color: Color(0xFF4285F4),
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Continue with Google',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      const Center(
                        child: Text(
                          'SECURE  •  SIMPLE  •  SENOVA',
                          style: TextStyle(
                            color: Color(0xFFA49BAE),
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logo() {
    return Container(
      height: 49,
      width: 49,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        color: Colors.white,
        size: 27,
      ),
    );
  }

  Widget _stepIndicator(String number, String label, bool active) {
    return Row(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: active
              ? Colors.white
              : Colors.white.withOpacity(0.15),
          child: Text(
            number,
            style: TextStyle(
              color: active ? senovaPurple : Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _stepLine() {
    return Expanded(child: Container(height: 1, color: Colors.white30));
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF443A52),
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: senovaPurple, size: 21),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE8E0F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE8E0F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: senovaPurple, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String text,
    required bool loading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: senovaPurple,
          foregroundColor: Colors.white,
          disabledBackgroundColor: senovaPurple.withOpacity(0.6),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 23,
                width: 23,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    text,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
      ),
    );
  }
}
