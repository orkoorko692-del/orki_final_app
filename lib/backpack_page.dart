import 'dart:math' as math;
import 'package:flutter/material.dart';

class BackpackItem {
  final String name;
  final int price;
  final bool isDiamond;
  final bool hasPrice;
  final String assetHint;
  BackpackItem({
    required this.name,
    this.price = 0,
    this.isDiamond = false,
    this.hasPrice = true,
    required this.assetHint,
  });
}

class BackpackPage extends StatefulWidget {
  const BackpackPage({super.key});
  @override
  State<BackpackPage> createState() => _BackpackPageState();
}

class _BackpackPageState extends State<BackpackPage> {
  final List<String> _tabs = ['Headwear', 'Mounts', 'Bubbles', 'Floating', 'Special'];
  int _tab = 0;

  final Map<String, List<BackpackItem>> _data = {
    'Headwear': [
      BackpackItem(name: 'Star Ring', price: 288888, assetHint: 'hw_star_ring'),
      BackpackItem(name: 'Love Frame', price: 288888, assetHint: 'hw_love_frame'),
      BackpackItem(name: 'Purple Dragon', price: 199999, assetHint: 'hw_dragon'),
      BackpackItem(name: 'Me Heart', price: 111111, assetHint: 'hw_me'),
      BackpackItem(name: 'Crown Heart', price: 255555, assetHint: 'hw_crown'),
      BackpackItem(name: 'Golden Wing', price: 199999, assetHint: 'hw_wing'),
      BackpackItem(name: 'Rose Crown', price: 222222, assetHint: 'hw_rose'),
      BackpackItem(name: 'Love Bride', price: 111111, assetHint: 'hw_bride'),
      BackpackItem(name: 'Sakura Ring', price: 3888, assetHint: 'hw_sakura'),
      BackpackItem(name: 'Flame Ring', price: 55555, assetHint: 'hw_flame'),
      BackpackItem(name: 'Tiger Ring', price: 66666, assetHint: 'hw_tiger'),
      BackpackItem(name: 'Flower Ring', price: 79999, assetHint: 'hw_flower'),
      BackpackItem(name: 'Twin Heart', price: 88888, assetHint: 'hw_twin_heart'),
      BackpackItem(name: 'Moon Ring', price: 88888, assetHint: 'hw_moon'),
      BackpackItem(name: 'Kiss Ring', price: 111111, assetHint: 'hw_kiss'),
      BackpackItem(name: 'Gold Ring', price: 77777, assetHint: 'hw_gold'),
      BackpackItem(name: 'White Wing', price: 4999, assetHint: 'hw_white_wing'),
      BackpackItem(name: 'Royal Love', price: 111111, assetHint: 'hw_royal_love'),
    ],
    'Mounts': [
      BackpackItem(name: 'Blue Coupe', price: 366666, assetHint: 'mnt_blue_car'),
      BackpackItem(name: 'Red Phoenix', price: 666666, assetHint: 'mnt_phoenix'),
      BackpackItem(name: 'Smile Bubble', price: 666666, assetHint: 'mnt_smile'),
      BackpackItem(name: 'Green Plane', price: 299999, assetHint: 'mnt_plane'),
      BackpackItem(name: 'Pink Lambo', price: 299999, assetHint: 'mnt_pink'),
      BackpackItem(name: 'Green Camaro', price: 199999, assetHint: 'mnt_camaro'),
      BackpackItem(name: 'Blue Peacock', price: 155555, assetHint: 'mnt_peacock'),
      BackpackItem(name: 'Green Bike', price: 111111, assetHint: 'mnt_green_bike'),
      BackpackItem(name: 'Purple Truck', price: 233333, assetHint: 'mnt_truck'),
      BackpackItem(name: 'Neo Bike', price: 222222, assetHint: 'mnt_neo_bike'),
      BackpackItem(name: 'Red Sports', price: 222222, assetHint: 'mnt_red_car'),
      BackpackItem(name: 'Black G-Wagon', price: 222222, assetHint: 'mnt_gwagon'),
      BackpackItem(name: 'Black-Green', price: 777777, assetHint: 'mnt_black_green'),
      BackpackItem(name: 'White Bike', price: 122222, assetHint: 'mnt_white_bike'),
      BackpackItem(name: 'Black SUV', price: 122222, assetHint: 'mnt_suv'),
      BackpackItem(name: 'Space Jet', price: 188888, assetHint: 'mnt_jet'),
      BackpackItem(name: 'Maroon Mustang', price: 111111, assetHint: 'mnt_mustang'),
      BackpackItem(name: 'White Mercedes', price: 250000, assetHint: 'mnt_mercedes'),
      BackpackItem(name: 'Unicorn', price: 777777, assetHint: 'mnt_unicorn'),
      BackpackItem(name: 'Blue Scorpion', price: 888888, assetHint: 'mnt_scorpion'),
    ],
    'Bubbles': [
      BackpackItem(name: 'Red Heart Bubble', price: 140000, assetHint: 'bb_red'),
      BackpackItem(name: 'Pink Flower Bubble', price: 140000, assetHint: 'bb_pink'),
      BackpackItem(name: 'Sovereign', isDiamond: true, hasPrice: false, assetHint: 'bb_sovereign'),
      BackpackItem(name: 'Emperor', isDiamond: true, hasPrice: false, assetHint: 'bb_emperor'),
      BackpackItem(name: 'King', isDiamond: true, hasPrice: false, assetHint: 'bb_king'),
      BackpackItem(name: 'Duke', isDiamond: true, hasPrice: false, assetHint: 'bb_duke'),
      BackpackItem(name: 'Marquis', isDiamond: true, hasPrice: false, assetHint: 'bb_marquis'),
      BackpackItem(name: 'Count', isDiamond: true, hasPrice: false, assetHint: 'bb_count'),
      BackpackItem(name: 'Viscount', isDiamond: true, hasPrice: false, assetHint: 'bb_viscount'),
    ],
    'Floating': [
      BackpackItem(name: 'Purple Star', price: 50000, assetHint: 'fl_star'),
      BackpackItem(name: 'Gold Moon', price: 80000, assetHint: 'fl_moon'),
      BackpackItem(name: 'Pink Heart', price: 100000, assetHint: 'fl_heart'),
    ],
    'Special': [
      BackpackItem(name: 'Close Friend', price: 2000000, assetHint: 'sp_close'),
      BackpackItem(name: 'Engagement Ring', price: 10000000, assetHint: 'sp_ring'),
      BackpackItem(name: 'Bosom Friend', price: 5000000, assetHint: 'sp_bosom'),
      BackpackItem(name: 'Expandable Card', price: 5000000, assetHint: 'sp_expand'),
      BackpackItem(name: 'Separation Card', price: 10000000, assetHint: 'sp_separate'),
    ],
  };

  void _buyItem(BackpackItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} purchased!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _data[_tabs[_tab]] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      body: Column(
        children: [
          // উপরের সবুজ-সোনালি ব্যানার
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF2ECC71), Color(0xFFF5E6A8), Color(0xFFD4B24C)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // ট্যাব বার
                  SizedBox(
                    height: 44,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _tabs.length,
                            itemBuilder: (context, i) {
                              final selected = i == _tab;
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => setState(() => _tab = i),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Center(
                                    child: Text(
                                      _tabs[i],
                                      style: TextStyle(
                                        color: selected ? Colors.white : Colors.white70,
                                        fontSize: 15,
                                        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const Icon(Icons.help_outline, color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  // অ্যাভাটার + My বাটন
                  SizedBox(
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.black26,
                          child: Icon(Icons.person, color: Colors.white70, size: 36),
                        ),
                        Positioned(
                          right: 12,
                          bottom: 30,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF43B02A),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text('⭐', style: TextStyle(fontSize: 14)),
                                SizedBox(width: 4),
                                Text('My', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // গ্রিড
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.82,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => _buildItemCard(items[i], i),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(BackpackItem item, int index) {
    return GestureDetector(
      onTap: () => _buyItem(item),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            // প্রিভিউ আইকন + অ্যানিমেটেড আইটেম
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(color: Colors.black12, shape: BoxShape.circle),
                      child: const Icon(Icons.play_arrow, color: Colors.white, size: 14),
                    ),
                  ),
                  Center(
                    child: _AnimatedItemPlaceholder(
                      assetHint: item.assetHint,
                      tab: _tabs[_tab],
                      index: index,
                    ),
                  ),
                ],
              ),
            ),
            // দাম
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: item.hasPrice
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text('${item.price}',
                            style: const TextStyle(color: Color(0xFFD4A017), fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.diamond, color: item.isDiamond ? const Color(0xFFF5B301) : Colors.grey, size: 14),
                        const SizedBox(width: 4),
                        Text(item.name,
                            style: const TextStyle(color: Color(0xFFD4A017), fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// প্রতিটা আইটেমের জন্য কাস্টম অ্যানিমেটেড placeholder
/// (asset এলে Image.asset বসাব — এখন আঁকা + অ্যানিমেশন)
class _AnimatedItemPlaceholder extends StatefulWidget {
  final String assetHint;
  final String tab;
  final int index;
  const _AnimatedItemPlaceholder({required this.assetHint, required this.tab, required this.index});

  @override
  State<_AnimatedItemPlaceholder> createState() => _AnimatedItemPlaceholderState();
}

class _AnimatedItemPlaceholderState extends State<_AnimatedItemPlaceholder>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1800 + (widget.index % 5) * 200),
    )..repeat(reverse: true);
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
        final t = _controller.value;
        return CustomPaint(
          size: const Size(70, 70),
          painter: _ItemPainter(
            tab: widget.tab,
            index: widget.index,
            t: t,
          ),
        );
      },
    );
  }
}

class _ItemPainter extends CustomPainter {
  final String tab;
  final int index;
  final double t;
  _ItemPainter({required this.tab, required this.index, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    if (tab == 'Headwear') {
      // রিং/ফ্রেম — ঘূর্ণন + ঝলক
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = SweepGradient(
          colors: const [Colors.purpleAccent, Colors.pinkAccent, Colors.amber, Colors.purpleAccent],
          transform: GradientRotation(t * math.pi * 2),
        ).createShader(Rect.fromCircle(center: c, radius: 26));
      canvas.drawCircle(c, 26, paint);
      // ঝলক
      final spark = Paint()..color = Colors.amber.withOpacity(0.5 + 0.5 * t);
      canvas.drawCircle(Offset(c.dx + 20 * math.cos(t * math.pi * 2), c.dy + 20 * math.sin(t * math.pi * 2)), 2.5, spark);
    } else if (tab == 'Mounts') {
      // গাড়ির সিলুয়েট — ওঠানামা
      final dy = -4 * math.sin(t * math.pi * 2);
      final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.dx, c.dy + dy), width: 44, height: 16),
        const Radius.circular(6),
      );
      canvas.drawRRect(body, Paint()..color = Colors.blue.shade400);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(c.dx - 4, c.dy - 8 + dy), width: 22, height: 10),
          const Radius.circular(4),
        ),
        Paint()..color = Colors.blue.shade300,
      );
      canvas.drawCircle(Offset(c.dx - 14, c.dy + 8 + dy), 5, Paint()..color = Colors.black87);
      canvas.drawCircle(Offset(c.dx + 14, c.dy + 8 + dy), 5, Paint()..color = Colors.black87);
    } else if (tab == 'Bubbles') {
      // মেসেজ বাবল — পালস
      final scale = 0.9 + 0.1 * math.sin(t * math.pi * 2);
      final r = Rect.fromCenter(center: c, width: 46 * scale, height: 28 * scale);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), Paint()..color = Colors.pinkAccent.withOpacity(0.6));
      canvas.drawRRect(
        RRect.fromRectAndRadius(r.deflate(3), const Radius.circular(8)),
        Paint()
          ..color = Colors.pink.shade100.withOpacity(0.7)
          ..style = PaintingStyle.fill,
      );
    } else if (tab == 'Floating') {
      // ভাসমান তারা/বাবল
      final paint = Paint()..color = Colors.purpleAccent.withOpacity(0.6 + 0.4 * t);
      for (int i = 0; i < 5; i++) {
        final dx = 28 * math.cos(t * math.pi * 2 + i * 1.2);
        final dy = 14 * math.sin(t * math.pi * 2 + i * 1.2);
        canvas.drawCircle(Offset(c.dx + dx, c.dy + dy), 4, paint);
      }
    } else {
      // Special কার্ড — ঝলক
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 44, height: 30),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, Paint()..color = [Colors.blue, Colors.purple, Colors.orange, Colors.green][index % 4].withOpacity(0.6));
      canvas.drawRRect(
        rect.deflate(4),
        Paint()
          ..color = Colors.white.withOpacity(0.3 + 0.3 * t)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ItemPainter old) => old.t != t;
}
