
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() =>
      _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  final List<_OnboardingData> pages = [
    _OnboardingData(
      title: 'Discover Amazing People',
      description:
          'Meet new friends, explore interesting profiles and build meaningful connections with people around the world.',
      buttonText: 'Next',
      image: 'assets/images/onboarding_discover.png',
    ),
    _OnboardingData(
      title: 'Enjoy Crystal Clear Calls',
      description:
          'Talk, video call and stay closer to the people who matter. Your conversations are just one tap away.',
      buttonText: 'Next',
      image: 'assets/images/onboarding_chat.png',
    ),
    _OnboardingData(
      title: 'Earn Rewards',
      description:
          'Get SENOVA coins, enjoy exciting features and unlock more ways to connect with the community.',
      buttonText: 'Get Started',
      image: 'assets/images/onboarding_rewards.png',
    ),
  ];

  Future<void> _nextPage() async {
    if (currentPage < pages.length - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      await _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      'senova_onboarding_completed',
      true,
    );

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/welcome');
  }

  Future<void> _skipOnboarding() async {
    await _finishOnboarding();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF240052),
      body: SafeArea(
        child: Column(
          children: [
            // TOP NAVIGATION
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 14,
              ),
              child: Row(
                children: [
                  const Text(
                    'SENOVA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _skipOnboarding,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // THREE SEPARATE ONBOARDING IMAGES
            Expanded(
              flex: 6,
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildIllustration(pages[index]);
                },
              ),
            ),

            // WHITE INFORMATION PANEL
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  28,
                  32,
                  28,
                  24,
                ),
                decoration: const BoxDecoration(
                  color: Color(0xFFFCFAFF),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(34),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      pages[currentPage].title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF260052),
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      pages[currentPage].description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF777080),
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),

                    const Spacer(),

                    // PAGE INDICATORS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        pages.length,
                        (index) {
                          final active = currentPage == index;

                          return AnimatedContainer(
                            duration: const Duration(
                              milliseconds: 250,
                            ),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            width: active ? 25 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFF6B25D9)
                                  : const Color(0xFFD8CBEA),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 25),

                    // NEXT / GET STARTED BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5B19C9),
                          foregroundColor: Colors.white,
                          elevation: 5,
                          shadowColor:
                              const Color(0xFF5B19C9)
                                  .withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              pages[currentPage].buttonText,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_forward_rounded,
                            ),
                          ],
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
    );
  }

  // DISPLAY THE CORRECT IMAGE FOR EACH PAGE
  Widget _buildIllustration(_OnboardingData data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF240052),
            Color(0xFF3D087C),
            Color(0xFF5B20B5),
          ],
        ),
      ),
      child: Center(
        child: Image.asset(
          data.image,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  size: 60,
                  color: Colors.white,
                ),
                SizedBox(height: 12),
                Text(
                  'Image not found',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardingData {
  final String title;
  final String description;
  final String buttonText;
  final String image;

  const _OnboardingData({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.image,
  });
}
