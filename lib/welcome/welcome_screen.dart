// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/authentications/register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const Color senovaPurple = Color(0xFF5420A8);
  static const Color senovaDark = Color(0xFF240052);
  static const Color senovaBackground = Color(0xFFF8F5FC);

  void _openRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterScreen()),
    );
  }

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const SizedBox(height: 25),

                      // SENOVA BRAND LOGO
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            color: senovaPurple,
                            size: 48,
                          ),
                          SizedBox(width: 9),
                          Text(
                            'SENOVA',
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              color: senovaDark,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // HERO ILLUSTRATION
                      _buildIllustration(),

                      const SizedBox(height: 20),

                      // WELCOME TITLE
                      const Text(
                        'Welcome to\nSENOVA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 42,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          color: senovaDark,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Container(
                        width: 145,
                        height: 5,
                        decoration: BoxDecoration(
                          color: senovaPurple,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      const SizedBox(height: 22),

                      const Text(
                        'Find Your Meaningful Connection',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: senovaDark,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Meet interesting people, build genuine '
                        'connections and discover something special.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                          color: Color(0xFF77718A),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // CREATE ACCOUNT
                      SizedBox(
                        width: double.infinity,
                        height: 62,
                        child: ElevatedButton(
                          onPressed: () => _openRegister(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: senovaPurple,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(35),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Create Account',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 18),
                              Icon(Icons.arrow_forward_rounded, size: 27),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // LOGIN
                      SizedBox(
                        width: double.infinity,
                        height: 62,
                        child: OutlinedButton(
                          onPressed: () => _openLogin(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: senovaPurple,
                            side: const BorderSide(
                              color: senovaPurple,
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(35),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'I Already Have an Account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Icon(Icons.arrow_forward_rounded, size: 25),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // OR DIVIDER
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1.5,
                              color: const Color(0xFFDCC5F8),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 15),
                            child: Text(
                              'or',
                              style: TextStyle(
                                color: senovaPurple,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1.5,
                              color: const Color(0xFFDCC5F8),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // TERMS
                      const Text(
                        'By continuing, you agree to our',
                        style: TextStyle(
                          color: Color(0xFF77718A),
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 5),

                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Terms and Privacy Policy will be available soon.',
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          'Terms & Privacy Policy',
                          style: TextStyle(
                            color: senovaPurple,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ILLUSTRATION
  Widget _buildIllustration() {
    return SizedBox(
      height: 270,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 270,
            height: 270,
            decoration: const BoxDecoration(
              color: Color(0xFFE9D9FF),
              shape: BoxShape.circle,
            ),
          ),

          Positioned(
            left: 5,
            top: 45,
            child: _floatingIcon(
              Icons.favorite_rounded,
              const Color(0xFF8B45D8),
            ),
          ),

          Positioned(
            right: 5,
            top: 55,
            child: _floatingIcon(
              Icons.chat_bubble_rounded,
              const Color(0xFF6A2BC0),
            ),
          ),

          Positioned(
            top: 10,
            right: 55,
            child: Icon(Icons.favorite, color: Colors.pink.shade300, size: 30),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _personIllustration(senovaPurple),
              Transform.translate(
                offset: const Offset(-17, 0),
                child: _personIllustration(const Color(0xFFB77AE8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _floatingIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 29),
    );
  }

  Widget _personIllustration(Color color) {
    return Container(
      width: 112,
      height: 155,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(100),
          bottom: Radius.circular(35),
        ),
      ),
      child: Icon(
        Icons.person,
        size: 115,
        color: Colors.white.withOpacity(0.9),
      ),
    );
  }
}
