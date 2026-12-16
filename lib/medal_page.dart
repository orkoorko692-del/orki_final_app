import 'dart:math' as math;
import 'package:flutter/material.dart';

class HonorMedal {
  final String name;
  final String ribbon;
  final int number;
  final bool unlocked;
  final Color color;
  HonorMedal({required this.name, required this.ribbon, required this.number, required this.unlocked, required this.color});
}

class RoomTrophy {
  final String label;
  final String value;
  final Color color;
  RoomTrophy({required this.label, required this.value, required this.color});
}

class HonorTitleItem {
  final String name;
  final String banner;
  final Color color;
  HonorTitleItem({required this.name, required this.banner, required this.color});
}

class MedalPage extends StatefulWidget {
  const MedalPage({super.key});
  @override
  State<MedalPage> createState() => _MedalPageState();
}

class _MedalPageState extends State<MedalPage> {
  int _tab = 0;

  final List<HonorMedal> _honorMedals = [
    HonorMedal(name: 'Flying couple', ribbon: 'FLYING COUPLE', number: 1000, unlocked: false, color: Colors.grey),
    HonorMedal(name: 'Dynasty of Us', ribbon: 'DYNASTY OF US', number: 100, unlocked: true, color: Colors.amber),
    HonorMedal(name: 'Dual Scepters', ribbon: 'DUAL SCEPTERS', number: 100, unlocked: false, color: Colors.grey),
    HonorMedal(name: 'My Queen', ribbon: 'MY QUEEN', number: 100, unlocked: false, color: Colors.grey),
    HonorMedal(name: 'Our Story', ribbon: 'OUR STORY', number: 500, unlocked: false, color: Colors.grey),
    HonorMedal(name: 'Sandcastle', ribbon: 'SANDCASTLE', number: 500, unlocked: false, color: Colors.grey),
    HonorMedal(name: 'Lunar Tide', ribbon: 'LUNAR TIDE', number: 50, unlocked: false, color: Colors.grey),
    HonorMedal(name: 'Into the Blue', ribbon: 'INTO THE BLUE', number: 20, unlocked: true, color: Colors.blueAccent),
  ];

  final List<RoomTrophy> _roomTrophies = [
    RoomTrophy(label: '30M Room Trophy', value: '30', color: Colors.green),
    RoomTrophy(label: '50M Room Trophy', value: '50', color: Colors.blue),
    RoomTrophy(label: '100M Room Trophy', value: '100', color: Colors.purple),
    RoomTrophy(label: '200M Room Trophy', value: '200', color: Colors.orange),
    RoomTrophy(label: '300M Room Trophy', value: '300', color: Colors.red),
    RoomTrophy(label: '500M Room Trophy', value: '500', color: Colors.black87),
    RoomTrophy(label: '1000M Room Trophy', value: '1000', color: Colors.pinkAccent),
    RoomTrophy(label: '2000M Room Trophy', value: '2000', color: Colors.deepOrange),
    RoomTrophy(label: '2000B Room Trophy', value: '2000', color: Colors.blueGrey),
    RoomTrophy(label: '2500B Room Trophy', value: '2500', color: Colors.teal),
    RoomTrophy(label: '3000B Room Trophy', value: '3000', color: Colors.green),
    RoomTrophy(label: '3500B Room Trophy', value: '3500', color: Colors.blue),
    RoomTrophy(label: '4000B Room Trophy', value: '4000', color: Colors.indigo),
    RoomTrophy(label: '4500B Room Trophy', value: '4500', color: Colors.purple),
    RoomTrophy(label: '5000B Room Trophy', value: '5000', color: Colors.deepPurple),
    RoomTrophy(label: '5500B Room Trophy', value: '5500', color: Colors.redAccent),
    RoomTrophy(label: '6000B Room Trophy', value: '6000', color: Colors.blueAccent),
    RoomTrophy(label: '6500B Room Trophy', value: '6500', color: Colors.red),
    RoomTrophy(label: '7000B Room Trophy', value: '7000', color: Colors.orangeAccent),
    RoomTrophy(label: '7500B Room Trophy', value: '7500', color: Colors.grey),
    RoomTrophy(label: '8000B Room Trophy', value: '8000', color: Colors.black),
    RoomTrophy(label: '8500B Room Trophy', value: '8500', color: Colors.brown),
    RoomTrophy(label: '9000B Room Trophy', value: '9000', color: Colors.amber),
    RoomTrophy(label: '9500B Room Trophy', value: '9500', color: Colors.cyan),
    RoomTrophy(label: '10000B Room Trophy', value: '10000', color: Colors.lightGreen),
  ];

  final List<HonorTitleItem> _honorTitles = [
    HonorTitleItem(name: 'Weekly Star Top1', banner: 'Weekly Star Top1', color: Colors.redAccent),
    HonorTitleItem(name: 'Weekly Star Top2', banner: 'Weekly Star Top2', color: Colors.blueAccent),
    HonorTitleItem(name: 'Weekly Star Top3', banner: 'Weekly Star Top3', color: Colors.green),
    HonorTitleItem(name: 'Monthly Recharge Top1', banner: 'Monthly Recharge Super Reward', color: Colors.redAccent),
    HonorTitleItem(name: 'Monthly Recharge Top2', banner: 'Monthly Recharge Super Reward', color: Colors.blueAccent),
    HonorTitleItem(name: 'Monthly Recharge Top3', banner: 'Weekly Recharge Star', color: Colors.teal),
    HonorTitleItem(name: 'Wealth TOP2', banner: 'Wealth TOP2', color: Colors.redAccent),
    HonorTitleItem(name: 'Weekly CP Top1', banner: 'Weekly CP TOP1', color: Colors.redAccent),
    HonorTitleItem(name: 'Weekly CP Top2', banner: 'Weekly CP TOP2', color: Colors.blueAccent),
    HonorTitleItem(name: 'Weekly CP Top3', banner: 'Weekly CP TOP3', color: Colors.green),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Medal', style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ট্যাব বার
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F4F8),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                _tabItem('Honor Medal', 0),
                _tabItem('Room Medal', 1),
                _tabItem('Honor Title', 2),
              ],
            ),
          ),
          Expanded(
            child: _tab == 0
                ? _buildHonorMedals()
                : _tab == 1
                    ? _buildRoomTrophies()
                    : _buildHonorTitles(),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(String label, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected ? const [BoxShadow(color: Colors.black12, blurRadius: 4)] : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.black87 : Colors.black45,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Honor Medals ----------
  Widget _buildHonorMedals() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _honorMedals.length,
      itemBuilder: (context, i) {
        final m = _honorMedals[i];
        return Column(
          children: [
            Expanded(child: _AnimatedMedal(medal: m, index: i)),
            const SizedBox(height: 4),
            Text(m.name, style: const TextStyle(color: Colors.black87, fontSize: 12)),
          ],
        );
      },
    );
  }

  // ---------- Room Trophies ----------
  Widget _buildRoomTrophies() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _roomTrophies.length,
      itemBuilder: (context, i) {
        final t = _roomTrophies[i];
        return Column(
          children: [
            Expanded(child: _AnimatedTrophy(trophy: t, index: i)),
            const SizedBox(height: 4),
            Text(t.label, style: const TextStyle(color: Colors.black87, fontSize: 11), textAlign: TextAlign.center),
          ],
        );
      },
    );
  }

  // ---------- Honor Titles ----------
  Widget _buildHonorTitles() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
      ),
      itemCount: _honorTitles.length,
      itemBuilder: (context, i) {
        final t = _honorTitles[i];
        return Column(
          children: [
            Expanded(child: _AnimatedTitleBanner(item: t, index: i)),
            const SizedBox(height: 4),
            Text(t.name, style: const TextStyle(color: Colors.black87, fontSize: 12), textAlign: TextAlign.center),
          ],
        );
      },
    );
  }
}

/// অ্যানিমেটেড মেডেল (ঢাল + ডানা + সংখ্যা + রিবন)
class _AnimatedMedal extends StatefulWidget {
  final HonorMedal medal;
  final int index;
  const _AnimatedMedal({required this.medal, required this.index});
  @override
  State<_AnimatedMedal> createState() => _AnimatedMedalState();
}

class _AnimatedMedalState extends State<_AnimatedMedal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))..repeat(reverse: true);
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
      builder: (context, _) {
        return CustomPaint(
          painter: _MedalPainter(medal: widget.medal, t: _controller.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _MedalPainter extends CustomPainter {
  final HonorMedal medal;
  final double t;
  _MedalPainter({required this.medal, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final baseColor = medal.unlocked ? medal.color : Colors.grey;

    // ডানা (বাঁ ও ডান)
    final wingPaint = Paint()..color = medal.unlocked ? Colors.amber.withOpacity(0.7) : Colors.grey.shade400;
    for (int i = 0; i < 4; i++) {
      final offset = 4.0 * i;
      final angle = (i * 0.25) + (t * 0.1);
      final left = Path()
        ..moveTo(c.dx - 20, c.dy - 10 + offset)
        ..quadraticBezierTo(c.dx - 50 - offset, c.dy - 40 + offset, c.dx - 40, c.dy + 10 + offset)
        ..close();
      final right = Path()
        ..moveTo(c.dx + 20, c.dy - 10 + offset)
        ..quadraticBezierTo(c.dx + 50 + offset, c.dy - 40 + offset, c.dx + 40, c.dy + 10 + offset)
        ..close();
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate((i.isEven ? -1 : 1) * (0.05 * math.sin(t * math.pi * 2) + angle * 0.05));
      canvas.translate(-c.dx, -c.dy);
      canvas.drawPath(left, wingPaint);
      canvas.drawPath(right, wingPaint);
      canvas.restore();
    }

    // ঢাল/হার্ট আকৃতি
    final shield = Path()
      ..moveTo(c.dx - 30, c.dy - 20)
      ..quadraticBezierTo(c.dx, c.dy - 45, c.dx + 30, c.dy - 20)
      ..lineTo(c.dx + 28, c.dy + 20)
      ..quadraticBezierTo(c.dx, c.dy + 50, c.dx - 28, c.dy + 20)
      ..close();
    canvas.drawPath(shield, Paint()..color = baseColor.withOpacity(0.85));
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // সংখ্যা
    final tp = TextPainter(
      text: TextSpan(
        text: '${medal.number}',
        style: TextStyle(
          color: medal.unlocked ? Colors.white : Colors.white70,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - 8));

    // রিবন
    final ribbonRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 36), width: 70, height: 14),
      const Radius.circular(4),
    );
    canvas.drawRRect(ribbonRect, Paint()..color = medal.unlocked ? Colors.amber.shade300 : Colors.grey.shade300);
    final rtp = TextPainter(
      text: TextSpan(
        text: medal.ribbon,
        style: TextStyle(color: Colors.black87, fontSize: 7, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    rtp.paint(canvas, Offset(c.dx - rtp.width / 2, c.dy + 30));
  }

  @override
  bool shouldRepaint(covariant _MedalPainter old) => old.t != t;
}

/// অ্যানিমেটেড রুম ট্রফি (ঢাল + সংখ্যা + Billion)
class _AnimatedTrophy extends StatefulWidget {
  final RoomTrophy trophy;
  final int index;
  const _AnimatedTrophy({required this.trophy, required this.index});
  @override
  State<_AnimatedTrophy> createState() => _AnimatedTrophyState();
}

class _AnimatedTrophyState extends State<_AnimatedTrophy> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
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
      builder: (context, _) {
        return CustomPaint(
          painter: _TrophyPainter(trophy: widget.trophy, t: _controller.value),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _TrophyPainter extends CustomPainter {
  final RoomTrophy trophy;
  final double t;
  _TrophyPainter({required this.trophy, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    // সোনালি লরেল পাতা (বাঁ ও ডান)
    final leafPaint = Paint()..color = Colors.amber.shade600;
    for (int i = 0; i < 5; i++) {
      final dy = -30.0 + i * 14;
      final pulse = 1.0 + 0.05 * math.sin(t * math.pi * 2 + i * 0.5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx - 42, c.dy + dy), width: 10 * pulse, height: 18),
        leafPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx + 42, c.dy + dy), width: 10 * pulse, height: 18),
        leafPaint,
      );
    }

    // ঢাল
    final shield = Path()
      ..moveTo(c.dx - 32, c.dy - 30)
      ..lineTo(c.dx + 32, c.dy - 30)
      ..lineTo(c.dx + 26, c.dy + 28)
      ..quadraticBezierTo(c.dx, c.dy + 42, c.dx - 26, c.dy + 28)
      ..close();
    canvas.drawPath(shield, Paint()..color = trophy.color.withOpacity(0.85));
    canvas.drawPath(
      shield,
      Paint()
        ..color = Colors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // সংখ্যা
    final tp = TextPainter(
      text: TextSpan(
        text: trophy.value,
        style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - 12));

    // Million/Billion লেখা
    final sub = trophy.label.contains('M ') ? 'Million' : 'Billion';
    final stp = TextPainter(
      text: TextSpan(
        text: sub,
        style: const TextStyle(color: Colors.amber, fontSize: 9, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    stp.paint(canvas, Offset(c.dx - stp.width / 2, c.dy + 8));
  }

  @override
  bool shouldRepaint(covariant _TrophyPainter old) => old.t != t;
}

/// অ্যানিমেটেড টাইটেল ব্যানার
class _AnimatedTitleBanner extends StatefulWidget {
  final HonorTitleItem item;
  final int index;
  const _AnimatedTitleBanner({required this.item, required this.index});
  @override
  State<_AnimatedTitleBanner> createState() => _AnimatedTitleBannerState();
}

class _AnimatedTitleBannerState extends State<_AnimatedTitleBanner> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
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
      builder: (context, _) {
        final glow = 0.5 + 0.5 * _controller.value;
        return CustomPaint(
          painter: _TitlePainter(item: widget.item, glow: glow),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _TitlePainter extends CustomPainter {
  final HonorTitleItem item;
  final double glow;
  _TitlePainter({required this.item, required this.glow});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    // ব্যানার
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: size.width * 0.85, height: 26),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = item.color.withOpacity(0.85));
    canvas.drawRRect(
      rect,
      Paint()
        ..color = Colors.amber.withOpacity(0.6 + 0.4 * glow)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // ব্যানারের লেখা
    final tp = TextPainter(
      text: TextSpan(
        text: item.banner,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '...',
    )..layout(maxWidth: rect.width - 12);
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _TitlePainter old) => old.glow != glow;
}
