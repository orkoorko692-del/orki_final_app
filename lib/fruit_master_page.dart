import 'dart:async';
import 'package:flutter/material.dart';

class FruitMasterPage extends StatefulWidget {
  const FruitMasterPage({super.key});

  @override
  State<FruitMasterPage> createState() => _FruitMasterPageState();
}

class _FruitMasterPageState extends State<FruitMasterPage> {
  double _progress = 0.0;
  bool _loaded = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // 4 seconds total: 100 steps * 40ms
    _timer = Timer.periodic(const Duration(milliseconds: 40), (t) {
      if (!mounted) return;
      setState(() {
        _progress += 0.01;
        if (_progress >= 1.0) {
          _progress = 1.0;
          _loaded = true;
          _timer?.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loaded) {
      return Scaffold(
        backgroundColor: const Color(0xFF1A0F2E),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/fruit_master.png',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              errorBuilder: (c, e, s) => const Center(
                child: Text('Fruit Master', style: TextStyle(color: Colors.white, fontSize: 22)),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Loading screen
    final percent = (_progress * 100).round();
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F2E),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'FRUIT MASTER',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                shadows: [Shadow(color: Colors.black, blurRadius: 8, offset: Offset(0, 2))],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: 240,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: _progress,
                  minHeight: 12,
                  backgroundColor: Colors.white12,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '$percent%',
              style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
