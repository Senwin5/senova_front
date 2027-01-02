// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:senova_front/screens/chat/individual_chat_screen.dart';
import 'package:senova_front/screens/coins/coins_store_screen.dart';
import 'package:senova_front/services/api_service.dart';

import 'package:senova_front/services/discovery_service.dart';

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

  List<DiscoverProfile> profiles = [];
  // EXISTING CONVERSATIONS, INDEXED BY OTHER USER'S PROFILE ID
  Map<String, Map<String, dynamic>> existingConversations = {};
  bool isLoadingChats = false;

  bool isLoadingProfiles = true;
  bool isSubmittingAction = false;

  String? discoveryError;

  DiscoverProfile get currentProfile {
    if (profiles.isEmpty) {
      throw StateError('No discovery profiles available.');
    }

    final safeIndex = profileIndex.clamp(0, profiles.length - 1);
    return profiles[safeIndex];
  }

  String get firstName {
    final value = widget.username.trim();
    return value.isEmpty ? 'there' : value.split(' ').first;
  }

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  // LOAD PROFILES FROM DJANGO
  Future<void> _loadProfiles() async {
    setState(() {
      isLoadingProfiles = true;
      discoveryError = null;
    });

    try {
      final data = await DiscoveryService.getProfiles();

      if (!mounted) return;

      setState(() {
        profiles = data
            .map((json) => DiscoverProfile.fromJson(json))
            .where((profile) => profile.id.isNotEmpty)
            .toList();

        profileIndex = 0;
        isLoadingProfiles = false;
        discoveryError = null;
      });

      // LOAD EXISTING CONVERSATIONS
      await _loadExistingConversations();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingProfiles = false;
        discoveryError = e.toString();
      });
    }
  }

  Future<void> _loadExistingConversations() async {
    if (mounted) {
      setState(() {
        isLoadingChats = true;
      });
    }

    try {
      final response = await ApiService.get(
        '/api/senova/chats/',
        authenticated: true,
      );

      final List<dynamic> results;

      if (response is Map && response['results'] is List) {
        results = response['results'] as List;
      } else if (response is List) {
        results = response;
      } else {
        throw Exception('Invalid conversations response.');
      }

      final Map<String, Map<String, dynamic>> conversations = {};

      for (final item in results) {
        if (item is! Map) continue;

        final chat = Map<String, dynamic>.from(item);

        final otherProfile = chat['other_profile'];

        if (otherProfile is! Map) continue;

        final profile = Map<String, dynamic>.from(otherProfile);

        final profileId = profile['id']?.toString() ?? '';

        final conversationId = chat['id']?.toString() ?? '';

        if (profileId.isNotEmpty && conversationId.isNotEmpty) {
          conversations[profileId] = chat;
        }
      }

      if (!mounted) return;

      setState(() {
        existingConversations = conversations;
        isLoadingChats = false;
      });
    } catch (e) {
      debugPrint('Could not load existing conversations: $e');

      if (!mounted) return;

      setState(() {
        isLoadingChats = false;
      });
    }
  }

  Future<void> _openProfileChat(DiscoverProfile profile) async {
    try {
      final response = await ApiService.post(
        '/api/senova/chats/direct/${profile.id}/',
        {},
        authenticated: true,
      );

      if (!mounted) return;

      if (response is! Map || response['conversation_id'] == null) {
        throw Exception('Invalid conversation response from server.');
      }

      final conversationId = response['conversation_id'].toString();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => IndividualChatScreen(
            conversationId: conversationId,
            userName: profile.name,
            userImage: profile.image,
            isVerified: profile.verified,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to start conversation: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // LIKE PROFILE USING DJANGO API
  Future<void> _likeProfile([DiscoverProfile? selectedProfile]) async {
    if (isSubmittingAction) return;

    if (profiles.isEmpty) return;

    final profile = selectedProfile ?? currentProfile;

    setState(() {
      isSubmittingAction = true;
    });

    try {
      final response = await ApiService.post(
        '/api/senova/profiles/${profile.id}/like/',
        {},
        authenticated: true,
      );

      if (!mounted) return;

      final isMatch = response is Map && response['is_match'] == true;
      debugPrint('LIKE RESPONSE: $response');

      setState(() {
        // Show the heart immediately after a successful like.
        profile.iLiked = true;

        // Keep the liked profile in the Discover list.
        isSubmittingAction = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isMatch
                ? "It's a match with ${profile.name}! ❤️"
                : 'You liked ${profile.name} ❤️',
          ),
          backgroundColor: senovaPurple,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSubmittingAction = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not send like: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
      builder: (sheetContext) {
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
                      backgroundColor: const Color(0xFFEDE5F8),
                      backgroundImage: profile.image.isNotEmpty
                          ? NetworkImage(profile.image)
                          : null,
                      child: profile.image.isEmpty
                          ? const Icon(
                              Icons.person,
                              color: senovaPurple,
                              size: 35,
                            )
                          : null,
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
                                  profile.age > 0
                                      ? '${profile.name}, ${profile.age}'
                                      : profile.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: senovaDark,
                                  ),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(left: 5),
                                child: Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF67B8FF),
                                  size: 19,
                                ),
                              ),

                              if (profile.iLiked)
                                const Padding(
                                  padding: EdgeInsets.only(left: 5),
                                  child: Icon(
                                    Icons.favorite_rounded,
                                    color: Colors.redAccent,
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
                          if (profile.occupation.isNotEmpty) ...[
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
                  profile.bio.isEmpty ? 'No bio available.' : profile.bio,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),

                if (profile.interests.isNotEmpty) ...[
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
                ],

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: isSubmittingAction
                        ? null
                        : () {
                            Navigator.pop(sheetContext);
                            _likeProfile(profile);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: RefreshIndicator(
                color: senovaPurple,
                backgroundColor: Colors.white,
                onRefresh: _loadProfiles,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                  child: Column(
                    children: [
                      _buildDiscoverHeading(),
                      const SizedBox(height: 16),
                      _buildDiscoveryContent(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DISCOVERY LOADING, ERROR, EMPTY AND PROFILE STATES
  Widget _buildDiscoveryContent() {
    if (isLoadingProfiles) {
      return const SizedBox(
        height: 350,
        child: Center(child: CircularProgressIndicator(color: senovaPurple)),
      );
    }

    if (discoveryError != null) {
      return Container(
        height: 350,
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off_rounded, color: senovaPurple, size: 55),
            const SizedBox(height: 15),
            const Text(
              'Unable to load profiles',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: senovaDark,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              discoveryError!,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadProfiles,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: senovaPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (profiles.isEmpty) {
      return Container(
        height: 350,
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.people_outline_rounded,
              color: senovaPurple,
              size: 60,
            ),
            const SizedBox(height: 15),
            const Text(
              'No profiles available right now',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: senovaDark,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check back later for new people to discover.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _loadProfiles,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
              style: OutlinedButton.styleFrom(foregroundColor: senovaPurple),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (int index = 0; index < profiles.length; index++) ...[
          _buildProfileCard(profiles[index]),
          const SizedBox(height: 12),
          _buildProfileActionButtons(profiles[index]),
          const SizedBox(height: 25),
        ],
      ],
    );
  }

  Widget _buildProfileActionButtons(DiscoverProfile profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // PASS
          _actionButton(
            icon: Icons.close_rounded,
            color: Colors.white,
            iconColor: Colors.redAccent,
            size: 56,
            onTap: isSubmittingAction
                ? null
                : () {
                    setState(() {
                      profiles.removeWhere((p) => p.id == profile.id);
                      if (profileIndex >= profiles.length) {
                        profileIndex = profiles.isEmpty
                            ? 0
                            : profiles.length - 1;
                      }
                    });
                  },
          ),

          // CHAT
          _actionButton(
            icon: Icons.chat_bubble_rounded,
            color: Colors.white,
            iconColor: senovaPurple,
            size: 56,
            onTap: isSubmittingAction ? null : () => _openProfileChat(profile),
          ),

          // LIKE
          _actionButton(
            icon: Icons.favorite_rounded,
            color: senovaPurple,
            iconColor: Colors.white,
            size: 68,
            onTap: isSubmittingAction ? null : () => _likeProfile(profile),
          ),

          // SUPER LIKE
          _actionButton(
            icon: Icons.star_rounded,
            color: Colors.white,
            iconColor: const Color(0xFFFFB928),
            size: 56,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Super Like is not connected yet.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 8),
      child: Row(
        children: [
          Text(
            'Hi, $firstName',
            style: const TextStyle(
              color: senovaDark,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),

          // NOTIFICATIONS BUTTON
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notifications coming soon.')),
              );
            },
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEAE3F3)),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: senovaPurple,
                size: 22,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // COINS BUTTON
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
          isLoadingProfiles ? 'Loading...' : '',
          style: const TextStyle(
            color: Colors.black45,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard(DiscoverProfile profile) {
    return GestureDetector(
      onTap: () => _openProfileDetails(profile),

      child: Container(
        height: 600,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2B1742),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: senovaDark.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (profile.image.isNotEmpty)
              Image.network(
                profile.image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) {
                  return const Center(
                    child: Icon(Icons.person, color: Colors.white, size: 100),
                  );
                },
              )
            else
              const Center(
                child: Icon(Icons.person, color: Colors.white, size: 100),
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
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  profile.iLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: profile.iLiked ? Colors.redAccent : Colors.white,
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
                          profile.age > 0
                              ? '${profile.name}, ${profile.age}'
                              : profile.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 31,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            shadows: [
                              Shadow(
                                color: Colors.black45,
                                blurRadius: 10,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF67B8FF),
                        size: 23,
                      ),
                    ],
                  ),

                  if (profile.location.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white70,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            profile.distance.isEmpty
                                ? profile.location
                                : '${profile.location} · ${profile.distance}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (profile.occupation.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      profile.occupation,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],

                  if (profile.bio.isNotEmpty) ...[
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
                  ],

                  if (profile.interests.isNotEmpty) ...[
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
                  ],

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

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required double size,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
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
      ),
    );
  }
}

// DISCOVERY PROFILE MODEL
class DiscoverProfile {
  final String id;
  final String name;
  final int age;
  final String location;
  final String distance;
  final String occupation;
  final String bio;
  final String image;
  final bool verified;
  bool iLiked;
  final List<String> interests;

  DiscoverProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.location,
    required this.distance,
    required this.occupation,
    required this.bio,
    required this.image,
    required this.verified,
    required this.iLiked,
    required this.interests,
  });

  factory DiscoverProfile.fromJson(Map<String, dynamic> json) {
    final photos = json['photos'] is List ? json['photos'] as List : [];

    String imageUrl = '';

    // GET PRIMARY PHOTO
    for (final photo in photos) {
      if (photo is Map && photo['is_primary'] == true) {
        imageUrl = photo['image']?.toString() ?? '';
        break;
      }
    }

    // IF NO PRIMARY PHOTO, USE FIRST PHOTO
    if (imageUrl.isEmpty && photos.isNotEmpty) {
      final firstPhoto = photos.first;

      if (firstPhoto is Map) {
        imageUrl = firstPhoto['image']?.toString() ?? '';
      }
    }

    // FIX CLOUDINARY IMAGE URL
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      imageUrl = 'https://res.cloudinary.com/jbbxepjh/$imageUrl';
    }

    final rawInterests = json['interests'] is List
        ? json['interests'] as List
        : [];

    final interests = rawInterests
        .whereType<Map>()
        .map((item) => item['name']?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toList();

    final city = json['city']?.toString() ?? '';
    final state = json['state']?.toString() ?? '';

    final location = [
      city,
      state,
    ].where((value) => value.isNotEmpty).join(', ');

    return DiscoverProfile(
      id: json['id']?.toString() ?? '',
      name: json['display_name']?.toString() ?? 'Senova Member',
      age: (json['age'] as num?)?.toInt() ?? 0,
      location: location.isEmpty ? 'Location unavailable' : location,
      distance: '',
      occupation: json['occupation']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      image: imageUrl,
      verified: json['is_verified'] == true,
      iLiked: json['i_liked'] == true,
      interests: interests,
    );
  }
}
