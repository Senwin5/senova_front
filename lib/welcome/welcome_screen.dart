// ignore_for_file: deprecated_member_use

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/authentications/register_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  static const Color senovaPurple = Color(0xFF5420A8);
  static const Color senovaDark = Color(0xFF240052);
  static const Color senovaLight = Color(0xFFF8F5FC);

  late AnimationController _rotationController;
  late AnimationController _floatController;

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
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaLight,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    children: [
                      const SizedBox(height: 28),

                      // BRAND
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8B4DE0), senovaDark],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: senovaPurple.withOpacity(0.25),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: Colors.white,
                              size: 29,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'SENOVA',
                            style: TextStyle(
                              fontSize: 31,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              color: senovaDark,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // ANIMATED HERO
                      _buildIllustration(),

                      const SizedBox(height: 24),

                      const Text(
                        'Discover Someone Special',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 27,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          color: senovaDark,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 13),

                      const Text(
                        'Meet interesting people, build meaningful connections.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Color(0xFF77718A),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // CREATE ACCOUNT
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF7839D0),
                                senovaPurple,
                                senovaDark,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: senovaPurple.withOpacity(0.3),
                                blurRadius: 17,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () => _openRegister(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 13),
                                Icon(Icons.arrow_forward_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // LOGIN
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: OutlinedButton(
                          onPressed: () => _openLogin(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: senovaPurple,
                            side: const BorderSide(
                              color: senovaPurple,
                              width: 1.6,
                            ),
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'I Already Have an Account',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(Icons.login_rounded),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 27),

                      // TERMS
                      const Text(
                        'By continuing, you agree to our',
                        style: TextStyle(
                          color: Color(0xFF888197),
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 7),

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

  // ANIMATED CIRCULAR ILLUSTRATION

  Widget _buildIllustration() {
    return SizedBox(
      height: 310,
      width: 310,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft purple glow
          Container(
            width: 245,
            height: 245,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFDCC4FF).withOpacity(0.8),
                  const Color(0xFFF0E5FF).withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // Rotating outer ring
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationController.value * 2 * math.pi,
                child: CustomPaint(
                  size: const Size(280, 280),
                  painter: _OrbitPainter(),
                ),
              );
            },
          ),

          // Orbiting dots
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: -_rotationController.value * 2 * math.pi,
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    children: [
                      Positioned(top: 8, left: 126, child: _orbitDot()),
                      Positioned(bottom: 8, right: 126, child: _orbitDot()),
                      Positioned(left: 8, top: 126, child: _orbitDot()),
                      Positioned(right: 8, bottom: 126, child: _orbitDot()),
                    ],
                  ),
                ),
              );
            },
          ),

          // IMAGE IN THE CENTRE
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 5),
              boxShadow: [
                BoxShadow(
                  color: senovaPurple.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/senova_welcome.png',
                width: 190,
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const ColoredBox(
                    color: Color(0xFF5420A8),
                    child: Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 80,
                    ),
                  );
                },
              ),
            ),
          ),

          // Decorative sparkles
          const Positioned(
            top: 28,
            right: 35,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFFB77AE8),
              size: 27,
            ),
          ),

          const Positioned(
            bottom: 35,
            left: 30,
            child: Icon(Icons.star_rounded, color: Color(0xFF9A65E8), size: 25),
          ),
        ],
      ),
    );
  }

  Widget _orbitDot() {
    return Container(
      width: 13,
      height: 13,
      decoration: BoxDecoration(
        color: const Color(0xFF8B45D8),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(color: senovaPurple.withOpacity(0.3), blurRadius: 8),
        ],
      ),
    );
  }
}

// CUSTOM ORBIT RING
class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    final paint = Paint()
      ..color = const Color(0xFF9B6ADD).withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    canvas.drawCircle(center, radius, paint);

    final dashPaint = Paint()
      ..color = const Color(0xFF5420A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      final start = Offset(
        center.dx + math.cos(angle) * (radius - 1),
        center.dy + math.sin(angle) * (radius - 1),
      );
      final end = Offset(
        center.dx + math.cos(angle) * (radius + 1),
        center.dy + math.sin(angle) * (radius + 1),
      );
      canvas.drawLine(start, end, dashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
