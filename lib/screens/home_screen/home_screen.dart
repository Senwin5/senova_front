// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/screens/coins/coins_store_screen.dart';
import 'package:senova_front/services/auth_service.dart';
import 'package:senova_front/widgets/senova_bottom_nav.dart';

const Color senovaPurple = Color(0xFF5420A8);
const Color senovaDark = Color(0xFF240052);
const Color senovaBackground = Color(0xFFF8F5FC);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.username});

  final String username;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  int currentCoins = 250;
  int profileIndex = 0;

  final List<DiscoverProfile> profiles = [
    DiscoverProfile(
      name: 'Sophia',
      age: 24,
      location: 'Lagos, Nigeria',
      distance: '2 km away',
      occupation: 'Fashion Designer',
      bio: 'Love travelling, good conversations, music and discovering beautiful places.',
      image: 'https://i.pravatar.cc/800?img=47',
      verified: true,
      interests: ['Travel', 'Music', 'Fashion', 'Food'],
    ),
    DiscoverProfile(
      name: 'Olivia',
      age: 26,
      location: 'Abuja, Nigeria',
      distance: '5 km away',
      occupation: 'Entrepreneur',
      bio: 'Building dreams, enjoying life and looking for someone genuine.',
      image: 'https://i.pravatar.cc/800?img=44',
      verified: true,
      interests: ['Business', 'Movies', 'Fitness'],
    ),
    DiscoverProfile(
      name: 'Amelia',
      age: 23,
      location: 'Lekki, Lagos',
      distance: '3 km away',
      occupation: 'Photographer',
      bio: 'I enjoy photography, sunsets, adventures and meaningful connections.',
      image: 'https://i.pravatar.cc/800?img=49',
      verified: false,
      interests: ['Photography', 'Art', 'Travel'],
    ),
    DiscoverProfile(
      name: 'Isabella',
      age: 25,
      location: 'Ikeja, Lagos',
      distance: '7 km away',
      occupation: 'Medical Professional',
      bio: 'Positive energy, laughter and genuine friendship are my thing.',
      image: 'https://i.pravatar.cc/800?img=45',
      verified: true,
      interests: ['Reading', 'Fitness', 'Music'],
    ),
  ];

  DiscoverProfile get currentProfile => profiles[profileIndex];

  String get firstName {
    final value = widget.username.trim();
    return value.isEmpty ? 'there' : value.split(' ').first;
  }

  Future<void> _logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _nextProfile() {
    setState(() {
      profileIndex = (profileIndex + 1) % profiles.length;
    });
  }

  void _likeProfile() {
    final name = currentProfile.name;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('You liked $name ❤️'),
        backgroundColor: senovaPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );

    _nextProfile();
  }

  void _passProfile() {
    _nextProfile();
  }

  void _openCoinsStore() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CoinsStoreScreen(currentCoins: currentCoins),
      ),
    );
  }

  void _openProfileDetails(DiscoverProfile profile) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundImage: NetworkImage(profile.image),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${profile.name}, ${profile.age}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: senovaDark,
                                  ),
                                ),
                              ),
                              if (profile.verified)
                                const Padding(
                                  padding: EdgeInsets.only(left: 5),
                                  child: Icon(
                                    Icons.verified_rounded,
                                    color: Colors.blue,
                                    size: 19,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            profile.location,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.occupation,
                            style: const TextStyle(
                              color: senovaPurple,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'About me',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: senovaDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  profile.bio,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Interests',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: senovaDark,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: profile.interests.map((interest) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0E8FA),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        interest,
                        style: const TextStyle(
                          color: senovaPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _likeProfile();
                    },
                    icon: const Icon(Icons.favorite_rounded),
                    label: const Text('Like Profile'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: senovaPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onBottomNavigation(int index) {
    setState(() {
      currentIndex = index;
    });

    if (index == 1) {
      _showComingSoon('Likes');
    } else if (index == 2) {
      _showComingSoon('Messages');
    } else if (index == 3) {
      _showComingSoon('Profile');
    }
  }

  void _showComingSoon(String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$section screen will be connected soon.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: senovaDark,
      ),
    );

    setState(() {
      currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildWelcome(),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  children: [
                    _buildDiscoverHeading(),
                    const SizedBox(height: 16),
                    _buildProfileCard(),
                    const SizedBox(height: 18),
                    _buildActionButtons(),
                    const SizedBox(height: 20),
                    _buildSafetyNote(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // SENOVA BOTTOM NAVIGATION
      bottomNavigationBar: SenovaBottomNav(
        currentIndex: currentIndex,
        onTap: _onBottomNavigation,
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 8),
      child: Row(
        children: [
          const Text(
            'SENOVA',
            style: TextStyle(
              color: senovaDark,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _openCoinsStore,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: const Color(0xFFEAE3F3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFFB928),
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$currentCoins',
                    style: const TextStyle(
                      color: senovaDark,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.add_circle, color: senovaPurple, size: 17),
                ],
              ),
            ),
          ),
          const SizedBox(width: 9),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: senovaDark),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, $firstName 👋',
                  style: const TextStyle(
                    color: senovaDark,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Someone amazing could be waiting for you.',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE5F8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconButton(
              onPressed: () {
                _showComingSoon('Filters');
              },
              icon: const Icon(Icons.tune_rounded, color: senovaPurple),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverHeading() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Discover people',
            style: TextStyle(
              color: senovaDark,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          '${profiles.length} people',
          style: const TextStyle(
            color: Colors.black45,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    final profile = currentProfile;

    return GestureDetector(
      onTap: () => _openProfileDetails(profile),
      child: Container(
        height: 470,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2B1742),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: senovaDark.withValues(alpha: 0.13),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              profile.image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) {
                return const Center(
                  child: Icon(Icons.person, color: Colors.white, size: 100),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.35),
                    Colors.transparent,
                    Colors.black.withOpacity(0.88),
                  ],
                  stops: const [0, 0.38, 1],
                ),
              ),
            ),
            Positioned(
              top: 17,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.32),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Color(0xFF69D6A1), size: 8),
                    SizedBox(width: 6),
                    Text(
                      'DISCOVER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 17,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
            Positioned(
              left: 19,
              right: 19,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${profile.name}, ${profile.age}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (profile.verified) ...[
                        const SizedBox(width: 7),
                        const Icon(
                          Icons.verified_rounded,
                          color: Color(0xFF67B8FF),
                          size: 23,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${profile.location} · ${profile.distance}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    profile.occupation,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    profile.bio,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: profile.interests.take(3).map((interest) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          interest,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        color: Colors.white70,
                        size: 15,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Tap to view full profile',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _actionButton(
          icon: Icons.close_rounded,
          color: Colors.white,
          iconColor: const Color(0xFFE65D75),
          size: 58,
          onTap: _passProfile,
        ),
        const SizedBox(width: 25),
        _actionButton(
          icon: Icons.favorite_rounded,
          color: senovaPurple,
          iconColor: Colors.white,
          size: 68,
          onTap: _likeProfile,
        ),
        const SizedBox(width: 25),
        _actionButton(
          icon: Icons.star_rounded,
          color: Colors.white,
          iconColor: const Color(0xFFFFB928),
          size: 58,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Super Like will be connected soon.'),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required double size,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 29),
      ),
    );
  }

  Widget _buildSafetyNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFE8F8),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(Icons.shield_outlined, color: senovaPurple, size: 21),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your safety matters. Connect with respect and keep your personal information private.',
              style: TextStyle(color: senovaDark, fontSize: 11, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class DiscoverProfile {
  final String name;
  final int age;
  final String location;
  final String distance;
  final String occupation;
  final String bio;
  final String image;
  final bool verified;
  final List<String> interests;

  const DiscoverProfile({
    required this.name,
    required this.age,
    required this.location,
    required this.distance,
    required this.occupation,
    required this.bio,
    required this.image,
    required this.verified,
    required this.interests,
  });
}
