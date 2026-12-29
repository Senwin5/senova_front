
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final String username;

  const ProfileScreen({
    super.key,
    this.username = 'Senova User',
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color senovaPurple = Color(0xFF5420A8);
  static const Color senovaDark = Color(0xFF240052);
  static const Color senovaBackground = Color(0xFFF8F5FC);

  String bio =
      'I enjoy meeting new people, exploring new places and having meaningful conversations.';

  final List<String> interests = [
    'Music',
    'Travel',
    'Movies',
    'Photography',
    'Fitness',
    'Food',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      appBar: AppBar(
        backgroundColor: senovaBackground,
        elevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: senovaDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Profile editing will be connected soon.'),
                ),
              );
            },
            icon: const Icon(
              Icons.edit_outlined,
              color: senovaPurple,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          child: Column(
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 25),
              _buildProfileStats(),
              const SizedBox(height: 25),
              _buildSectionTitle('About Me'),
              const SizedBox(height: 10),
              _buildAboutCard(),
              const SizedBox(height: 24),
              _buildSectionTitle('My Interests'),
              const SizedBox(height: 12),
              _buildInterests(),
              const SizedBox(height: 25),
              _buildProfileCompletion(),
              const SizedBox(height: 25),
              _buildSectionTitle('Account'),
              const SizedBox(height: 12),
              _buildAccountOptions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [senovaPurple, senovaDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 115,
                width: 115,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://i.pravatar.cc/300?img=12',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: senovaPurple,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            widget.username,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_rounded,
                color: Colors.lightBlueAccent,
                size: 17,
              ),
              SizedBox(width: 5),
              Text(
                'SENOVA Member',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Photo upload will be connected soon.'),
                ),
              );
            },
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Change Photo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white70),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileStats() {
    return Row(
      children: [
        _statCard('250', 'Coins', Icons.monetization_on_rounded),
        const SizedBox(width: 10),
        _statCard('0', 'Likes', Icons.favorite_rounded),
        const SizedBox(width: 10),
        _statCard('0', 'Matches', Icons.people_alt_rounded),
      ],
    );
  }

  Widget _statCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: senovaPurple, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: senovaDark,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: senovaDark,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        bio,
        style: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 14,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildInterests() {
    return Wrap(
      spacing: 9,
      runSpacing: 10,
      children: interests.map((interest) {
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFEDE6F8),
            borderRadius: BorderRadius.circular(25),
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
    );
  }

  Widget _buildProfileCompletion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile completion',
                style: TextStyle(
                  color: senovaDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '75%',
                style: TextStyle(
                  color: senovaPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 0.75,
              minHeight: 8,
              backgroundColor: Color(0xFFEDE6F8),
              valueColor: AlwaysStoppedAnimation<Color>(senovaPurple),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Complete your profile to help people get to know you.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountOptions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        children: [
          _accountTile(
            Icons.account_circle_outlined,
            'Edit Profile',
            'Update your personal information',
          ),
          _accountTile(
            Icons.photo_library_outlined,
            'My Photos',
            'Manage your profile pictures',
          ),
          _accountTile(
            Icons.settings_outlined,
            'Settings',
            'Manage your account preferences',
          ),
          _accountTile(
            Icons.account_balance_wallet_outlined,
            'Coins Wallet',
            'View your coin balance and history',
          ),
          _accountTile(
            Icons.help_outline_rounded,
            'Help & Support',
            'Get assistance with SENOVA',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _accountTile(
    IconData icon,
    String title,
    String subtitle, {
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),
          leading: Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFF1ECF9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: senovaPurple),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: senovaDark,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 11,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 15,
            color: Colors.grey,
          ),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$title will be connected soon.'),
              ),
            );
          },
        ),
        if (!isLast)
          Divider(
            height: 1,
            indent: 70,
            color: Colors.grey.shade100,
          ),
      ],
    );
  }
}
