import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/services/auth_service.dart';


class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.email});
  final String email;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _resending = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _verify() async {
    if (_code.text.trim().length != 6) {
      _message('Enter the 6-digit verification code.');
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService.verifyOTP(email: widget.email, code: _code.text.trim());
      if (!mounted) return;
      _message('Email verified. You can now sign in.');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await AuthService.requestOTP(email: widget.email);
      _message('A new verification code has been sent.');
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.maybePop(context))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(color: const Color(0xFFEDE7F6), borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.mark_email_read_outlined, color: Color(0xFF512DA8), size: 31),
                  ),
                  const SizedBox(height: 30),
                  const Text('Verify your email', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800, color: Color(0xFF241B35))),
                  const SizedBox(height: 10),
                  const Text('We sent a 6-digit verification code to:', style: TextStyle(color: Color(0xFF777181), height: 1.5)),
                  const SizedBox(height: 5),
                  Text(widget.email, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF512DA8))),
                  const SizedBox(height: 30),
                  const Text('Verification code', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF443A52))),
                  const SizedBox(height: 9),
                  TextField(
                    controller: _code,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: 12),
                    decoration: const InputDecoration(hintText: '••••••', counterText: '', prefixIcon: Icon(Icons.password_outlined)),
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: _loading ? null : _verify,
                    child: _loading
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Verify email'),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: TextButton(
                      onPressed: _resending ? null : _resend,
                      child: _resending
                          ? const Text('Sending...')
                          : const Text("Didn't receive a code? Resend"),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text('Your account is protected with email verification.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF8A8294))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
