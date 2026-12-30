
import 'package:flutter/material.dart';

class SenovaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const SenovaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color senovaPurple = Color(0xFF5420A8);

  static const List<BottomNavigationBarItem> _items = [
    BottomNavigationBarItem(
      icon: Icon(Icons.explore_outlined),
      activeIcon: Icon(Icons.explore_rounded),
      label: 'Discover',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.favorite_border_rounded),
      activeIcon: Icon(Icons.favorite_rounded),
      label: 'Likes',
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
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: senovaPurple,
      unselectedItemColor: Colors.grey.shade500,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      elevation: 12,
      showUnselectedLabels: true,
      items: _items,
    );
  }
}
