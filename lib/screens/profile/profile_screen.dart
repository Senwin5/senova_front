
import 'package:flutter/material.dart';
import 'package:senova_front/screens/profile/dating_preferences_screen.dart';
import 'package:senova_front/screens/profile/edit_profile_screen.dart';
import 'package:senova_front/screens/profile/profile_photo_screen.dart';
import 'package:senova_front/services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const purple = Color(0xFF5426A8);

  Map<String, dynamic> _profile = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await ProfileService.getProfile();

      if (!mounted) return;

      setState(() {
        _profile = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

    if (mounted) {
      setState(() => _loading = true);
      await _loadProfile();
    }
  }

  String _value(String key) {
    final value = _profile[key];
    if (value == null || value.toString().trim().isEmpty) {
      return 'Not added';
    }
    return value.toString();
  }

  String _pretty(String value) {
    if (value == 'Not added') return value;

    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: purple.withValues(alpha: 0.1),
          child: Icon(icon, color: purple),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _photoPreview() {
    final photos = _profile['photos'];

    if (photos is! List || photos.isEmpty) {
      return Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: purple.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_a_photo_outlined, size: 40, color: purple),
            SizedBox(height: 8),
            Text('Add your profile photos'),
          ],
        ),
      );
    }

    final primary = photos.firstWhere(
      (item) => item is Map && item['is_primary'] == true,
      orElse: () => photos.first,
    );

    final path = primary is Map ? primary['image']?.toString() : null;

    if (path == null || path.isEmpty) {
      return const SizedBox.shrink();
    }

    final url = path.startsWith('http')
        ? path
        : 'https://senova-production.up.railway.app$path';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        width: double.infinity,
        height: 220,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          height: 160,
          color: Colors.grey.shade200,
          child: const Icon(Icons.broken_image_outlined),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final complete = _profile['is_profile_complete'] == true;
    final photos = _profile['photos'] is List
        ? _profile['photos'] as List
        : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My profile'),
        backgroundColor: Colors.white,
        foregroundColor: purple,
        actions: [
          IconButton(
            onPressed: _loadProfile,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _photoPreview(),
            const SizedBox(height: 18),

            Text(
              _value('display_name'),
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),

            Row(
              children: [
                Icon(
                  complete ? Icons.verified : Icons.info_outline,
                  color: complete ? Colors.green : Colors.orange,
                  size: 19,
                ),
                const SizedBox(width: 7),
                Text(
                  complete ? 'Profile complete' : 'Profile incomplete',
                  style: TextStyle(
                    color: complete ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            if (!complete) ...[
              const SizedBox(height: 12),
              const Text(
                'Complete your details and upload a primary photo that '
                'has been approved to finish your profile.',
              ),
            ],

            const SizedBox(height: 20),

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _open(
                  EditProfileScreen(profile: _profile),
                ),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'About me',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _detail('Gender', _pretty(_value('gender'))),
                    _detail(
                      'Relationship goal',
                      _pretty(_value('relationship_goal')),
                    ),
                    _detail('Nationality', _value('nationality')),
                    _detail('State', _value('state')),
                    _detail('City', _value('city')),
                    _detail('Complexion', _pretty(_value('complexion'))),
                    _detail('Occupation', _value('occupation')),
                    _detail('Education', _value('education')),
                    _detail(
                      'Height',
                      _profile['height_cm'] == null
                          ? 'Not added'
                          : '${_profile['height_cm']} cm',
                    ),
                    _detail(
                      'Age',
                      _profile['age'] == null
                          ? 'Not available'
                          : '${_profile['age']} years',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Photos (${photos.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            _action(
              'Manage photos',
              'Upload and view your profile photos',
              Icons.photo_library_outlined,
              () => _open(const ProfilePhotoScreen()),
            ),

            const SizedBox(height: 10),

            _action(
              'Dating preferences',
              'Choose who you want to meet',
              Icons.favorite_outline,
              () => _open(const DatingPreferencesScreen()),
            ),
          ],
        ),
      ),
    );
  }
}
