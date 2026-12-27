import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'lucky777_game.dart';
import 'royal_food_wheel_game.dart';

class GamesPage extends StatelessWidget {
  const GamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0B1F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1433),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Games',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 16,
          childAspectRatio: 0.78,
        ),
        itemCount: 1, // এখন শুধু Lucky 777 (পরে আরও যোগ হবে)
        itemBuilder: (_, i) => _gameCard(
          context,
          title: 'Lucky 777',
          subtitle: 'SLOTS',
          icon: _slotMachineIcon(),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const Lucky777Game()),
            );
          },
        ),
      ),
    );
  }

  Widget _gameCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Widget icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A1B4A), Color(0xFF1A0F30)],
          ),
          border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.35), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE040FB).withOpacity(0.25),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            // NEW ব্যাজ
            Positioned(
              top: 8, left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('NEW',
                    style: TextStyle(
                        color: Colors.black87,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            // গেমের আইকন + নাম
            Column(
              children: [
                Expanded(
                  child: Center(child: icon),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xFFFFAB40).withOpacity(0.2),
                    border: Border.all(color: const Color(0xFFFFAB40), width: 1),
                  ),
                  child: Text(
                    subtitle,
                    style: const TextStyle(
                        color: Color(0xFFFFAB40),
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// সুন্দর স্লট মেশিন আইকন (CustomPainter)
  Widget _slotMachineIcon() {
    return SizedBox(
      width: 130, height: 130,
      child: CustomPaint(painter: _SlotIconPainter()),
    );
  }
}

class _SlotIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    // === গোল্ডেন বর্ডার ===
    final borderPaint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.amber.shade300, Colors.amber.shade800, Colors.amber.shade300],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    // === পেছনের গ্লো ===
    final glowPaint = Paint()
      ..color = Colors.amber.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(Offset(cx, cy), r * 0.95, glowPaint);

    // === স্লট বডি (মাঝের গাঢ় লাল বর্গ) ===
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: r * 1.5, height: r * 1.2),
      const Radius.circular(12),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFE53935), Color(0xFF8B0000)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    canvas.drawRRect(bodyRect, bodyPaint);

    // সাদা বর্ডার
    final whiteBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRRect(bodyRect, whiteBorder);

    // === ৭৭৭ ===
    final tp = TextPainter(
      text: const TextSpan(
        text: '7 7 7',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 2)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2 - 4));

    // === নিচে চেরি (৩টা) ===
    for (int i = -1; i <= 1; i++) {
      final cherryCenter = Offset(cx + i * 22, cy + r * 0.62);
      final cherryPaint = Paint()..color = Colors.red.shade700;
      canvas.drawCircle(cherryCenter, 7, cherryPaint);
      // ছোট পাতা
      final leafPaint = Paint()..color = Colors.green.shade700;
      canvas.drawCircle(
        Offset(cherryCenter.dx + 4, cherryCenter.dy - 5), 3, leafPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Royal Food Wheel আইকন
Widget _royalFoodWheelIcon() {
  return SizedBox(
    width: 130, height: 130,
    child: CustomPaint(painter: _RoyalFoodWheelIconPainter()),
  );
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
    final bgPaint = Paint()
      ..color = const Color(0xFF2A2430);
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

    // ৮টা খাবারের ইমোজি চারপাশে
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
