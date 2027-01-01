
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required String username});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color senovaPurple = Color(0xFF5420A8);
  static const Color senovaDark = Color(0xFF240052);
  static const Color senovaBackground = Color(0xFFF8F5FC);

  bool pushNotifications = true;
  bool emailNotifications = false;
  bool showOnlineStatus = true;
  bool showReadReceipts = true;
  bool locationEnabled = true;
  bool privateProfile = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      appBar: AppBar(
        backgroundColor: senovaBackground,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(
            color: senovaDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            _buildHeader(),
            const SizedBox(height: 25),

            _sectionTitle('Account'),
            _settingsGroup([
              _navigationTile(
                Icons.person_outline_rounded,
                'Personal Information',
                'Manage your account details',
              ),
              _navigationTile(
                Icons.lock_outline_rounded,
                'Change Password',
                'Update your password',
              ),
              _navigationTile(
                Icons.verified_user_outlined,
                'Account Verification',
                'Manage your verification status',
              ),
            ]),

            const SizedBox(height: 24),

            _sectionTitle('Notifications'),
            _settingsGroup([
              _switchTile(
                Icons.notifications_active_outlined,
                'Push Notifications',
                'Receive notifications on your device',
                pushNotifications,
                (value) {
                  setState(() => pushNotifications = value);
                },
              ),
              _switchTile(
                Icons.email_outlined,
                'Email Notifications',
                'Receive updates through email',
                emailNotifications,
                (value) {
                  setState(() => emailNotifications = value);
                },
              ),
            ]),

            const SizedBox(height: 24),

            _sectionTitle('Privacy'),
            _settingsGroup([
              _switchTile(
                Icons.circle,
                'Show Online Status',
                'Let others know when you are online',
                showOnlineStatus,
                (value) {
                  setState(() => showOnlineStatus = value);
                },
              ),
              _switchTile(
                Icons.done_all_rounded,
                'Read Receipts',
                'Let people know when you read messages',
                showReadReceipts,
                (value) {
                  setState(() => showReadReceipts = value);
                },
              ),
              _switchTile(
                Icons.location_on_outlined,
                'Location Services',
                'Allow location-based discovery',
                locationEnabled,
                (value) {
                  setState(() => locationEnabled = value);
                },
              ),
              _switchTile(
                Icons.visibility_off_outlined,
                'Private Profile',
                'Limit who can discover your profile',
                privateProfile,
                (value) {
                  setState(() => privateProfile = value);
                },
              ),
            ]),

            const SizedBox(height: 24),

            _sectionTitle('Support'),
            _settingsGroup([
              _navigationTile(
                Icons.help_outline_rounded,
                'Help Centre',
                'Find answers to common questions',
              ),
              _navigationTile(
                Icons.support_agent_rounded,
                'Contact Support',
                'Get help from our support team',
              ),
              _navigationTile(
                Icons.description_outlined,
                'Terms & Conditions',
                'Read our terms of service',
              ),
              _navigationTile(
                Icons.privacy_tip_outlined,
                'Privacy Policy',
                'Learn how we protect your data',
              ),
            ]),

            const SizedBox(height: 24),

            _sectionTitle('More'),
            _settingsGroup([
              _navigationTile(
                Icons.info_outline_rounded,
                'About SENOVA',
                'App information and version',
              ),
            ]),

            const SizedBox(height: 25),

            SizedBox(
              height: 53,
              child: OutlinedButton.icon(
                onPressed: _showLogoutDialog,
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Log Out',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade600,
                  side: BorderSide(color: Colors.red.shade200),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            Center(
              child: Text(
                'SENOVA v1.0.0',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [senovaPurple, senovaDark],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.settings_rounded,
            color: Colors.white,
            size: 35,
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Preferences',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Customize your SENOVA experience.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: senovaDark,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _settingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(children: children),
    );
  }

  Widget _navigationTile(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      leading: _iconContainer(icon),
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
        size: 14,
        color: Colors.grey,
      ),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title will be connected soon.'),
          ),
        );
      },
    );
  }

  Widget _switchTile(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 5,
      ),
      leading: _iconContainer(icon),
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
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeTrackColor: senovaPurple,
      ),
    );
  }

  Widget _iconContainer(IconData icon) {
    return Container(
      height: 42,
      width: 42,
      decoration: BoxDecoration(
        color: const Color(0xFFF1ECF9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: senovaPurple,
        size: 21,
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Log Out?',
            style: TextStyle(
              color: senovaDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out of your SENOVA account?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Connect this action to your authentication logout service.',
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }
}
