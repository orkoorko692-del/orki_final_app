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
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 8,
        selectedItemColor: const Color(0xFF6A1B9A),
        unselectedItemColor: Colors.grey.shade500,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined, size: 26, color: Colors.grey),
            activeIcon: _ShinyGradientIcon(icon: Icons.home_rounded),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports_outlined, size: 26, color: Colors.grey),
            activeIcon: _ShinyGradientIcon(icon: Icons.sports_esports_rounded),
            label: 'Game',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded, size: 26, color: Colors.grey),
            activeIcon: _ShinyGradientIcon(icon: Icons.chat_bubble_rounded),
            label: 'Message',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded, size: 26, color: Colors.grey),
            activeIcon: _ShinyGradientIcon(icon: Icons.person_rounded),
            label: 'Me',
          ),
        ],
      ),
    );
  }
}


class _ShinyGradientIcon extends StatelessWidget {
  final IconData icon;
  const _ShinyGradientIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // ২০২৬ প্রিমিয়াম: সিলেক্টেড আইকনের পেছনে নরম গ্লো/পিল
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFE040FB).withOpacity(0.28),
                const Color(0xFF4A148C).withOpacity(0.10),
                Colors.transparent,
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),
        // পেছনের গ্লো ইফেক্ট
        Icon(
          icon,
          size: 29,
          color: const Color(0xFFD500F9).withOpacity(0.35),
        ),
        // অর্ধেক উজ্জ্বল বেগুনি + অর্ধেক গাঢ় বেগুনি শাইনিং গ্রেডিয়েন্ট
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) {
            return const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFE040FB), // উজ্জ্বল শাইনিং বেগুনি
                Color(0xFFAB47BC),
                Color(0xFF4A148C), // গাঢ় বেগুনি
              ],
              stops: [0.0, 0.45, 1.0],
            ).createShader(bounds);
          },
          child: Icon(
            icon,
            size: 28,
            color: Colors.white,
            shadows: const [
              Shadow(color: Color(0xFFE040FB), blurRadius: 10),
              Shadow(color: Color(0xFF4A148C), blurRadius: 8),
            ],
          ),
        ),
      ],
    );
  }
}
