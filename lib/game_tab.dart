import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'leaderboard_screen.dart';
import 'royal_food_wheel_game.dart';
import 'seafood_wheel_game.dart';
import 'fruit_game.dart';
import 'web_game_screen.dart';
import 'lucky77_game.dart';

class GameTab extends StatelessWidget {

  static const List<Map<String, String>> _extraGames = [
    {'name': 'Carrom', 'icon': '⚪', 'html': 'assets/games/carrom_game.html'},
    {'name': 'Snakes & Ladders', 'icon': '🐍', 'html': 'assets/games/snakes_ladders.html'},
    {'name': 'Ludo', 'icon': '🎲', 'html': 'assets/games/ludo_game.html'},
    {'name': 'Chess', 'icon': '♟', 'html': 'assets/games/chess_game.html'},
    {'name': 'Lucky 77', 'icon': '🎰', 'html': 'assets/games/lucky77_game.html'},
  ];

  const GameTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.leaderboard, color: Colors.black),
                    SizedBox(width: 10),
                    Text('Top 20 Winners',
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              children: [
                const Text('Real-Time Games',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                const SizedBox(height: 15),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: 8,
                  itemBuilder: (context, index) => _buildGameCard(context, index),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, int index) {
    final bool isSeafood = index == 1;
    final bool isFruit = index == 2;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          (index == 7 ? MaterialPageRoute(builder: (_) => const Lucky77Game()) : index >= 3 ? MaterialPageRoute(builder: (_) => WebGameScreen(title: _extraGames[index-3]["name"]!, htmlPath: _extraGames[index-3]["html"]!)) : MaterialPageRoute(builder: (_) => isSeafood ? const SeafoodWheelGame() : (isFruit ? const FruitGame() : const RoyalFoodWheelGame()))),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.amber.withOpacity(0.5), width: 2),
          boxShadow: [
            BoxShadow(
                color: Colors.amber.withOpacity(0.2), blurRadius: 10, spreadRadius: 1),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: Container(
                  color: const Color(0xFF1A0F30),
                  padding: const EdgeInsets.all(12),
                  child: index >= 3 ? Text(_extraGames[index-3]["icon"]!, style: const TextStyle(fontSize: 60)) : isSeafood
                        ? const Icon(Icons.waves, size: 90, color: Colors.cyanAccent)
                        : (isFruit
                            ? const Icon(Icons.apple, size: 90, color: Colors.redAccent)
                            : CustomPaint(
                            size: const Size(140, 140),
                            painter: _RoyalFoodWheelIconPainter(),
                          )),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
              ),
              child: Text(
                        index >= 3 ? _extraGames[index-3]['name']! : (isSeafood ? 'SeaFood' : (isFruit ? 'Fruit Game' : 'Royal Food Wheel')),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                        textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoyalFoodWheelIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    final borderPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.amber.shade300, Colors.amber.shade800, Colors.amber.shade300],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    final glowPaint = Paint()
      ..color = Colors.amber.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(Offset(cx, cy), r * 0.95, glowPaint);

    final bgPaint = Paint()..color = const Color(0xFF2A2430);
    canvas.drawCircle(Offset(cx, cy), r * 0.85, bgPaint);

    final spokePaint = Paint()
      ..color = Colors.amber
      ..strokeWidth = 3;
    for (int i = 0; i < 8; i++) {
      final angle = i * (math.pi / 4);
      final x1 = cx + (r * 0.3) * math.cos(angle);
      final y1 = cy + (r * 0.3) * math.sin(angle);
      final x2 = cx + (r * 0.85) * math.cos(angle);
      final y2 = cy + (r * 0.85) * math.sin(angle);
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), spokePaint);
    }

    final hubPaint = Paint()..color = const Color(0xFF0E0D12);
    canvas.drawCircle(Offset(cx, cy), r * 0.3, hubPaint);
    final hubBorder = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(cx, cy), r * 0.3, hubBorder);

    const emojis = ['🍆', '🍅', '🥔', '🥦', '🦀', '🍔', '🍢', '🍗'];
    for (int i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * (math.pi / 4);
      final ex = cx + (r * 0.62) * math.cos(angle);
      final ey = cy + (r * 0.62) * math.sin(angle);
      final tp = TextPainter(
        text: TextSpan(
          text: emojis[i],
          style: const TextStyle(fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(ex - tp.width / 2, ey - tp.height / 2));
    }

    final crownTp = TextPainter(
      text: const TextSpan(
        text: '👑',
        style: TextStyle(fontSize: 22),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    crownTp.paint(canvas, Offset(cx - crownTp.width / 2, cy - crownTp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
