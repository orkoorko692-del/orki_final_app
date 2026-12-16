import 'dart:math' as math;
import 'package:flutter/material.dart';

class RingItem {
  final String name;
  final int price;
  RingItem(this.name, this.price);
}

class CoupleShopPage extends StatefulWidget {
  const CoupleShopPage({super.key});
  @override
  State<CoupleShopPage> createState() => _CoupleShopPageState();
}

class _CoupleShopPageState extends State<CoupleShopPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _shine;

  final List<RingItem> _rings = [
    RingItem('Butterfly ring', 299999999),
    RingItem('Diamond ring', 100000000),
    RingItem('Gold ring', 599999999),
    RingItem('Heart-shaped diamond...', 100000000),
    RingItem('Crown ring', 399999999),
    RingItem('Love is eternal', 199999999),
    RingItem('My lifelong love', 399999999),
    RingItem('Deep love', 399999999),
    RingItem('Devoted love', 499999999),
    RingItem('Happy Halloween', 100000000),
    RingItem('Halloween ring', 100000000),
  ];

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4A148C), Color(0xFF6A1B9A), Color(0xFF8A4FFF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // অ্যাপবার
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text('Proposal',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 8),
              // Ring Collection Ranking ব্যানার
              AnimatedBuilder(
                animation: _shine,
                builder: (context, _) {
                  final t = _shine.value;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFD4A017), width: 2),
                      gradient: LinearGradient(
                        begin: Alignment(-1 + 2 * t, 0),
                        end: Alignment(1 + 2 * t, 0),
                        colors: const [Color(0xFF8A4FFF), Color(0xFFD7BFFF), Color(0xFF8A4FFF)],
                      ),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text('Ring Collection Ranking',
                              style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                        const CircleAvatar(radius: 12, backgroundColor: Colors.white24, child: Icon(Icons.person, size: 14, color: Colors.white)),
                        Transform.translate(
                          offset: const Offset(-6, 0),
                          child: const CircleAvatar(radius: 12, backgroundColor: Colors.black26, child: Icon(Icons.person, size: 14, color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              // রিং গ্রিড
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: _rings.length,
                  itemBuilder: (context, i) => _ringCard(_rings[i], i),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ringCard(RingItem ring, int index) {
    return AnimatedBuilder(
      animation: _shine,
      builder: (context, _) {
        final t = _shine.value;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFD7BFFF).withOpacity(0.9),
                const Color(0xFFB388FF).withOpacity(0.9),
                const Color(0xFF8A4FFF).withOpacity(0.9),
              ],
            ),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
                child: Text(ring.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF4A148C), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _RingPainter(t: t, index: index),
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🪙', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text('${ring.price}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// রিং আঁকার পেইন্টার (কাস্টম + অ্যানিমেশন)
class _RingPainter extends CustomPainter {
  final double t;
  final int index;
  _RingPainter({required this.t, required this.index});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final glow = 0.6 + 0.4 * math.sin(t * math.pi * 2 + index);

    // রিংয়ের গোল বডি
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..shader = SweepGradient(
        colors: const [Colors.amber, Colors.white, Colors.amber, Colors.orangeAccent, Colors.amber],
        transform: GradientRotation(t * math.pi * 2),
      ).createShader(Rect.fromCircle(center: c, radius: 18));
    canvas.drawCircle(c, 18, ringPaint);

    // রত্ন (উপরে)
    final gemColor = [Colors.pinkAccent, Colors.lightBlue, Colors.amber, Colors.purpleAccent][index % 4];
    final gem = Path()
      ..moveTo(c.dx, c.dy - 30)
      ..lineTo(c.dx + 8, c.dy - 22)
      ..lineTo(c.dx, c.dy - 14)
      ..lineTo(c.dx - 8, c.dy - 22)
      ..close();
    canvas.drawPath(gem, Paint()..color = gemColor.withOpacity(0.85));
    canvas.drawPath(
      gem,
      Paint()
        ..color = Colors.white.withOpacity(glow)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // ঝলক
    final spark = Paint()..color = Colors.white.withOpacity(0.5 + 0.5 * glow);
    canvas.drawCircle(Offset(c.dx + 16, c.dy - 22), 2, spark);
    canvas.drawCircle(Offset(c.dx - 18, c.dy - 10), 1.5, spark);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}
