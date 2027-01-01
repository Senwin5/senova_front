
import 'package:flutter/material.dart';

import 'package:senova_front/screens/home_screen/home_screen.dart';
import 'package:senova_front/screens/coins/coins_store_screen.dart';
import 'package:senova_front/screens/chat/chat_list_screen.dart';
import 'package:senova_front/screens/settings/settings_screen.dart';

class SenovaBottomNav extends StatefulWidget {
  final String username;

  const SenovaBottomNav({
    super.key,
    required this.username,
  });

  @override
  State<SenovaBottomNav> createState() => _SenovaBottomNavState();
}

class _SenovaBottomNavState extends State<SenovaBottomNav> {
  int currentIndex = 0;

  static const Color senovaPurple = Color(0xFF5420A8);

  @override
  void initState() {
    super.initState();
    debugPrint('BOTTOM NAV: initState SUCCESS');
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('BOTTOM NAV: Building navigation');
    debugPrint('BOTTOM NAV: Current index = $currentIndex');

    final screens = [
      HomeScreen(username: widget.username),
      const CoinsStoreScreen(),
      const ChatListScreen(),
      SettingsScreen(username: widget.username),
    ];

    debugPrint('BOTTOM NAV: All four screens created');

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          debugPrint('BOTTOM NAV: Tapped tab $index');

          setState(() {
            currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: senovaPurple,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        elevation: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline_rounded),
            activeIcon: Icon(Icons.add_circle_rounded),
            label: 'Coins',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
