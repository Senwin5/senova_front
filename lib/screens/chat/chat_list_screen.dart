import 'package:flutter/material.dart';
import 'package:senova_front/services/api_service.dart';

import 'individual_chat_screen.dart';

const Color senovaPurple = Color(0xFF5420A8);
const Color senovaDark = Color(0xFF240052);
const Color senovaBackground = Color(0xFFF8F5FC);

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class ChatUser {
  final String conversationId;
  final String name;
  final String message;
  final String time;
  final String image;
  final int unread;
  final bool online;
  final bool verified;

  ChatUser({
    required this.conversationId,
    required this.name,
    required this.message,
    required this.time,
    required this.image,
    required this.unread,
    required this.online,
    required this.verified,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    final profile = json['other_profile'] is Map
        ? Map<String, dynamic>.from(json['other_profile'])
        : <String, dynamic>{};

    final photos = profile['photos'] is List ? profile['photos'] as List : [];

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

    // HANDLE CLOUDINARY AND RELATIVE IMAGE URLS
    if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      if (imageUrl.startsWith('/')) {
        imageUrl = '${ApiService.baseUrl}$imageUrl';
      } else {
        imageUrl = 'https://res.cloudinary.com/jbbxepjh/$imageUrl';
      }
    }

    final latestMessage = json['last_message'] is Map
        ? Map<String, dynamic>.from(json['last_message'])
        : <String, dynamic>{};

    return ChatUser(
      conversationId: json['id']?.toString() ?? '',
      name: profile['display_name']?.toString() ?? 'Unknown',
      message: latestMessage['content']?.toString() ?? 'Start a conversation',
      time: '',
      image: imageUrl,
      unread: (json['unread_count'] as num?)?.toInt() ?? 0,
      online: false,
      verified: profile['is_verified'] == true,
    );
  }
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchController = TextEditingController();

  int selectedTab = 0;

  List<ChatUser> _chats = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  List<ChatUser> get filteredChats {
    final query = _searchController.text.toLowerCase();

    return _chats.where((chat) {
      final matchesSearch = chat.name.toLowerCase().contains(query);

      final matchesTab =
          selectedTab == 0 || (selectedTab == 1 && chat.unread > 0);

      return matchesSearch && matchesTab;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadChats() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await ApiService.get(
        '/api/senova/chats/',
        authenticated: true,
      );

      final List<dynamic> results;

      if (response is Map && response['results'] is List) {
        results = response['results'] as List<dynamic>;
      } else if (response is List) {
        results = response;
      } else {
        throw Exception('Unexpected chat API response.');
      }

      final chats = results
          .whereType<Map>()
          .map((item) => ChatUser.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (!mounted) return;

      setState(() {
        _chats = chats;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: senovaBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildQuickActions(),
            _buildTabs(),
            Expanded(child: _buildChatList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 15),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Messages',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: senovaDark,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Your conversations, all in one place',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          _headerButton(Icons.edit_outlined, () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('New message coming soon')),
            );
          }),
          const SizedBox(width: 10),
          _headerButton(Icons.more_horiz, () {
            _showMoreOptions();
          }),
        ],
      ),
    );
  }

  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(icon, color: senovaDark, size: 21),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search conversations...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: const Icon(Icons.search, color: senovaPurple),
            suffixIcon: Icon(Icons.tune, color: Colors.grey.shade500),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final onlineUsers = _chats.where((chat) => chat.online).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 23, 22, 14),
          child: Text(
            'ONLINE NOW',
            style: TextStyle(
              color: senovaDark,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 17),
            itemCount: onlineUsers.length,
            itemBuilder: (context, index) {
              final user = onlineUsers[index];

              return GestureDetector(
                onTap: () => _openChat(user),
                child: Container(
                  width: 76,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    children: [
                      _buildAvatar(user, size: 58, showBorder: true),
                      const SizedBox(height: 7),
                      Text(
                        user.name.split(' ').first,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: senovaDark,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
      child: Row(
        children: [
          _tabButton('All Messages', 0),
          const SizedBox(width: 12),
          _tabButton('Unread', 1),
          const Spacer(),
          Text(
            '${_chats.length} chats',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final selected = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? senovaPurple : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildChatList() {
    final chats = filteredChats;
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: senovaPurple),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 45,
                color: Colors.grey,
              ),
              const SizedBox(height: 12),
              const Text(
                'Unable to load conversations',
                style: TextStyle(
                  color: senovaDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _loadChats,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    if (chats.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 55,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            const Text(
              'No conversations found',
              style: TextStyle(color: senovaDark, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              'Your conversations will appear here.',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 5, 18, 20),
      itemCount: chats.length,
      separatorBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(left: 82),
        child: Divider(color: Colors.grey.shade200, height: 1),
      ),
      itemBuilder: (context, index) {
        final chat = chats[index];

        return InkWell(
          onTap: () => _openChat(chat),
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
            child: Row(
              children: [
                _buildAvatar(chat, size: 58),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              chat.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: senovaDark,
                              ),
                            ),
                          ),
                          if (chat.verified) ...[
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.verified,
                              color: senovaPurple,
                              size: 15,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        chat.message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: chat.unread > 0
                              ? senovaDark
                              : Colors.grey.shade500,
                          fontWeight: chat.unread > 0
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      chat.time,
                      style: TextStyle(
                        color: chat.unread > 0
                            ? senovaPurple
                            : Colors.grey.shade400,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (chat.unread > 0)
                      Container(
                        width: 21,
                        height: 21,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: senovaPurple,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${chat.unread}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(
    ChatUser user, {
    double size = 55,
    bool showBorder = false,
  }) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(showBorder ? 2.5 : 0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: showBorder
                ? Border.all(color: senovaPurple, width: 1.5)
                : null,
          ),
          child: ClipOval(
            child: Image.network(
              user.image,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, _, _) => Container(
                color: Colors.purple.shade50,
                child: const Icon(Icons.person, color: senovaPurple),
              ),
            ),
          ),
        ),
        if (user.online)
          Positioned(
            right: 1,
            bottom: 1,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: const Color(0xFF21C77A),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openChat(ChatUser user) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IndividualChatScreen(
          conversationId: user.conversationId,
          userName: user.name,
          userImage: user.image,
          isOnline: user.online,
          isVerified: user.verified,
        ),
      ),
    );

    if (!mounted) return;

    await _loadChats();
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Chat Options',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: senovaDark,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(
                    Icons.mark_chat_unread_outlined,
                    color: senovaPurple,
                  ),
                  title: const Text('Unread messages'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      selectedTab = 1;
                    });
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.settings_outlined,
                    color: senovaPurple,
                  ),
                  title: const Text('Chat settings'),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
