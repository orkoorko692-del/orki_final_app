import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'leaderboard_screen.dart';
import 'royal_food_wheel_game.dart';

class GameTab extends StatelessWidget {
  const GameTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> games = [
      {
        'roundId': 1,
        'gameId': 'royal_food_wheel',
        'name': 'Royal Food Wheel',
        'image': '',
        'themeColor': Colors.amber,
        'items': [],
      },
    ];

    return Container(
      color: Colors.black87,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.amber, Colors.amber]),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10)],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.leaderboard, color: Colors.black),
                    SizedBox(width: 10),
                    Text('Top 20 Winners', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              children: [
                const Text('Real-Time Games', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                const SizedBox(height: 15),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.0
                  ),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    var game = games[index];
                    return _buildGameCard(context, game);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, Map<String, dynamic> game) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(
              builder: (context) => game['gameId'] == 'royal_food_wheel'
                  ? const RoyalFoodWheelGame()
                  : const RoyalFoodWheelGame(),
            )
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: game['themeColor'].withOpacity(0.5), width: 2),
          boxShadow: [BoxShadow(color: game['themeColor'].withOpacity(0.2), blurRadius: 10, spreadRadius: 1)],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: Image.asset(
                  game['image'] as String? ?? '',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: game['themeColor'].withOpacity(0.2),
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(
                        (game['items'] as List).first['image'] as String? ?? '',
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => Icon(Icons.games, size: 60, color: game['themeColor']),
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: game['themeColor'].withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
              ),
              child: Text(
                game['name'] as String? ?? 'Game', 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87), 
                textAlign: TextAlign.center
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

    // গোল্ডেন বর্ডার
    final borderPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.amber.shade300, Colors.amber.shade800, Colors.amber.shade300],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    // গ্লো
    final glowPaint = Paint()
      ..color = Colors.amber.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(Offset(cx, cy), r * 0.95, glowPaint);

    // ভেতরের ব্যাকগ্রাউন্ড
    final bgPaint = Paint()..color = const Color(0xFF2A2430);
    canvas.drawCircle(Offset(cx, cy), r * 0.85, bgPaint);

    // স্পোক (৮টা রেখা)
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

    // সেন্টার হাব
    final hubPaint = Paint()..color = const Color(0xFF0E0D12);
    canvas.drawCircle(Offset(cx, cy), r * 0.3, hubPaint);
    final hubBorder = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(cx, cy), r * 0.3, hubBorder);

    // ৮টা খাবারের ইমোজি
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

    // সেন্টারে 👑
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
