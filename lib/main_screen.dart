import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'game_tab.dart';
import 'message_screen.dart';
import 'me_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const GameTab(),
    const MessageScreen(),
    const MeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) { setState(() { _currentIndex = index; }); },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white, // লাইট মোড
        selectedItemColor: const Color(0xFF7B1FA2),
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_home.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.home)),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_game.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.gamepad)),
            label: 'Game',
          ),
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_message.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.message)),
            label: 'Message',
          ),
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_me.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.person)),
            label: 'Me',
          ),
        ],
      ),
    );
  }
}
