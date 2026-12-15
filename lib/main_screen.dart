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
  bool _hasUnreadMessage = false;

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
          BottomNavigationBarItem(
          icon: Image.asset('assets/nav_home.png', width: 26, height: 26),
          activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_home.png', size: 28),
            label: 'Home',
          ),
          BottomNavigationBarItem(
          icon: Image.asset('assets/nav_game.png', width: 26, height: 26),
          activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_game.png', size: 28),
            label: 'Game',
          ),
          BottomNavigationBarItem(
          icon: Stack(clipBehavior: Clip.none, children: [Image.asset('assets/nav_message.png', width: 26, height: 26), if (_hasUnreadMessage) Positioned(right: -2, top: -2, child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)))]),
          activeIcon: Stack(clipBehavior: Clip.none, children: [const _SpinningGradientIcon(assetPath: 'assets/nav_message.png', size: 28), if (_hasUnreadMessage) Positioned(right: -2, top: -2, child: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)))]),
            label: 'Message',
          ),
          BottomNavigationBarItem(
          icon: Image.asset('assets/nav_me.png', width: 26, height: 26),
          activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_me.png', size: 28),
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
          width: 38,
          height: 38,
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


class _SpinningGradientIcon extends StatefulWidget {
  final String assetPath;
  final double size;
  const _SpinningGradientIcon({required this.assetPath, this.size = 30});

  @override
  State<_SpinningGradientIcon> createState() => _SpinningGradientIconState();
}

class _SpinningGradientIconState extends State<_SpinningGradientIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) {
            return SweepGradient(
              colors: const [
                Color(0xFF4A148C),
                Color(0xFFE040FB),
                Color(0xFF4A148C),
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(_controller.value * 2 * 3.1415926),
            ).createShader(bounds);
          },
          child: Image.asset(
            widget.assetPath,
            width: widget.size,
            height: widget.size,
          ),
        );
      },
    );
  }
}
