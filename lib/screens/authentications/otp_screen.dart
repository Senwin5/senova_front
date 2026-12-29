import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    if (_loading || _resending) return;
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
    if (_loading || _resending) return;

    setState(() => _resending = true);

    try {
      await AuthService.requestOTP(email: widget.email);

      if (!mounted) return;
      _message('A new verification code has been sent.');
    } catch (e) {
      if (!mounted) return;
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F1FC),
      body: SafeArea(
        child: Column(
          children: [
            // PURPLE TOP SECTION
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 25, 45),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF240052),
                    Color(0xFF5420A8),
                    Color(0xFF7136CC),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Center(
                    child: Icon(
                      Icons.mark_email_read_rounded,
                      color: Colors.white,
                      size: 75,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Center(
                    child: Text(
                      'Verify Your Email',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'One more step to join SENOVA.',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 25),
                child: Column(
                  children: [
                    const Text(
                      'Check your inbox',
                      style: TextStyle(
                        color: Color(0xFF241B35),
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'We have sent a 6-digit verification code to:',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF777181),
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE3FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.email_outlined,
                            color: Color(0xFF5420A8),
                            size: 18,
                          ),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              widget.email,
                              style: const TextStyle(
                                color: Color(0xFF5420A8),
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        'Enter verification code',
                        style: TextStyle(
                          color: Color(0xFF443A52),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 13,
                        color: Color(0xFF5420A8),
                      ),
                      decoration: InputDecoration(
                        hintText: '000000',
                        hintStyle: const TextStyle(
                          color: Color(0xFFD3C6E2),
                          letterSpacing: 13,
                        ),
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: Color(0xFFE8E0F0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: Color(0xFFE8E0F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: Color(0xFF5420A8),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: (_loading || _resending) ? null : _verify,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5420A8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Verify Email',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Icon(Icons.verified_rounded),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Didn't receive the code?",
                          style: TextStyle(
                            color: Color(0xFF777181),
                            fontSize: 12,
                          ),
                        ),
                        TextButton(
                          onPressed: (_loading || _resending) ? null : _resend,
                          child: _resending
                              ? const SizedBox(
                                  height: 15,
                                  width: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Resend code',
                                  style: TextStyle(
                                    color: Color(0xFF5420A8),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    const Icon(
                      Icons.shield_outlined,
                      color: Color(0xFF8D6ABD),
                      size: 25,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your account is protected with secure email verification.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF9991A2),
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
