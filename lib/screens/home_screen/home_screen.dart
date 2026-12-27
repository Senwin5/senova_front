import 'package:flutter/material.dart';
import 'package:senova_front/screens/authentications/login_screen.dart';
import 'package:senova_front/services/auth_service.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.username});
  final String username;

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstName = username.trim().isEmpty ? 'there' : username.trim();
    return Scaffold(
      appBar: AppBar(
        title: const Text('SENOVA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF512DA8), Color(0xFF7652BD)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(30)),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: Color(0xFF69D6A1), size: 8),
                        SizedBox(width: 7),
                        Text('ACCOUNT ACTIVE', style: TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text('Welcome, $firstName', style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 9),
                  const Text('Your SENOVA space is ready. We’re glad to have you here.', style: TextStyle(color: Color(0xFFEDE7F6), height: 1.5, fontSize: 14)),
                  const SizedBox(height: 22),
                  const Icon(Icons.auto_awesome_rounded, color: Color(0xFFB9F0D2), size: 30),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('Your overview', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF241B35))),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _OverviewTile(
                    icon: Icons.verified_user_outlined,
                    title: 'Account',
                    value: 'Verified',
                    tint: const Color(0xFFE7F6EF),
                    iconColor: const Color(0xFF279B67),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OverviewTile(
                    icon: Icons.shield_outlined,
                    title: 'Security',
                    value: 'Protected',
                    tint: const Color(0xFFEDE7F6),
                    iconColor: const Color(0xFF512DA8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 27),
            const Text('Quick access', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF241B35))),
            const SizedBox(height: 14),
            _QuickAccessTile(
              icon: Icons.person_outline_rounded,
              title: 'My account',
              subtitle: 'Your SENOVA account is active',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account details will be added next.'))),
            ),
            const SizedBox(height: 11),
            _QuickAccessTile(
              icon: Icons.support_agent_rounded,
              title: 'Help and support',
              subtitle: 'Get assistance when you need it',
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support options will be added next.'))),
            ),
            const SizedBox(height: 11),
            _QuickAccessTile(
              icon: Icons.logout_rounded,
              title: 'Sign out',
              subtitle: 'Securely sign out of your account',
              onTap: () => _logout(context),
            ),
            const SizedBox(height: 28),
            const Center(
              child: Text('SENOVA  •  SECURELY CONNECTED', style: TextStyle(fontSize: 10, letterSpacing: 1.3, color: Color(0xFF9A93A4), fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTile extends StatelessWidget {
  const _OverviewTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.tint,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFECE8F1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 39, width: 39, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: iconColor)),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 12, color: Color(0xFF81798B))),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF332A40))),
        ],
      ),
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  const _QuickAccessTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFECE8F1))),
          child: Row(
            children: [
              Container(height: 43, width: 43, decoration: BoxDecoration(color: const Color(0xFFEDE7F6), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: const Color(0xFF512DA8))),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF332A40))),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF898293))),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9A93A4)),
            ],
          ),
        ),
      ),
    );
  }
}
