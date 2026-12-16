import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class BroadcastItem {
  final String message;
  final String sender;
  final String avatar;
  final String time;
  final String badge;
  BroadcastItem({
    required this.message,
    this.sender = 'Six',
    this.avatar = '',
    this.time = 'now',
    this.badge = 'SVIP1',
  });
}

class BroadcastController {
  static final ValueNotifier<BroadcastItem?> latest = ValueNotifier(null);
  static void send(BroadcastItem item) {
    Future.delayed(const Duration(seconds: 5), () {
      latest.value = item;
    });
  }
}

class BroadcastSheet extends StatefulWidget {
  final List<BroadcastItem> initial;
  const BroadcastSheet({super.key, this.initial = const []});
  @override
  State<BroadcastSheet> createState() => _BroadcastSheetState();
}

class _BroadcastSheetState extends State<BroadcastSheet> {
  final TextEditingController _controller = TextEditingController();
  late List<BroadcastItem> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.initial.isEmpty
        ? [
            BroadcastItem(
              message: 'Happy victory day to all Bangladeshi users 🇧🇩🌸',
              sender: 'Six ❤️',
              time: '5min',
            ),
            BroadcastItem(
              message: 'বিজয়ের ৫৫তম বছরে স্বাগতম বাংলাদেশ 🇧🇩🌸',
              sender: 'Six ❤️',
              time: '6min',
            ),
          ]
        : List<BroadcastItem>.from(widget.initial);
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final item = BroadcastItem(message: text, sender: 'You', time: 'now');
    setState(() {
      _items.insert(0, item);
      _controller.clear();
    });
    BroadcastController.send(item);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Text('Broadcast',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final it = _items[i];
                final isOrange = it.time != 'now' && i < 2;
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isOrange
                          ? [const Color(0xFFFF7A18), const Color(0xFFFF2D1A)]
                          : [Colors.white, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black12),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.black12,
                        child: Icon(Icons.person, color: Colors.white.withOpacity(0.9)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it.message,
                                style: TextStyle(
                                    color: isOrange ? Colors.white : Colors.black87,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('${it.sender}  •  ${it.time}',
                                style: TextStyle(
                                    color: isOrange ? Colors.white70 : Colors.black45,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(it.badge,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Broadcast(50000 golds)',
                      hintStyle: const TextStyle(color: Colors.black45),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _send,
                  child: const Icon(Icons.send, color: Colors.black54, size: 28),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BroadcastBanner extends StatefulWidget {
  const BroadcastBanner({super.key});
  @override
  State<BroadcastBanner> createState() => _BroadcastBannerState();
}

class _BroadcastBannerState extends State<BroadcastBanner> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String? _msg;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    BroadcastController.latest.addListener(_onNew);
    _onNew();
  }

  void _onNew() {
    final item = BroadcastController.latest.value;
    if (item == null) return;
    setState(() => _msg = item.message);
    _controller.forward(from: 0);
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 7), () {
      if (mounted) setState(() => _msg = null);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    BroadcastController.latest.removeListener(_onNew);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_msg == null) return const SizedBox.shrink();

    final screenW = MediaQuery.of(context).size.width;
    const bannerW = 320.0;
    const manW = 60.0;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // ease-in-out দিয়ে ডান থেকে বাঁয়ে
        final t = Curves.easeInOut.transform(_controller.value);
        // start: man+banner পুরোটাই স্ক্রিনের ডানে বাইরে -> শেষে বাঁয়ে বাইরে
        final totalW = manW + bannerW;
        final startX = screenW;
        final endX = -totalW;
        final x = startX + (endX - startX) * t;

        // মানুষ টানছে — মাঝে মাঝে ধাক্কা
        final pullPhase = math.sin(t * math.pi * 8);
        final wobble = 3.0 * pullPhase;

        return Positioned(
          top: 190,
          left: 0,
          height: 50,
          child: Transform.translate(
            offset: Offset(x, 0),
            child: Row(
              children: [
                // দড়ি
                CustomPaint(
                  size: const Size(20, 20),
                  painter: _RopePainter(),
                ),
                // সাদা ফানি মানুষ (কাস্টম পেইন্টার)
                CustomPaint(
                  size: const Size(manW, 50),
                  painter: _PullingManPainter(wobble: wobble),
                ),
                // দড়ির শেষ প্রান্ত
                CustomPaint(
                  size: const Size(16, 20),
                  painter: _RopePainter(),
                ),
                // ব্যানার
                Container(
                  width: bannerW,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF7A18), Color(0xFFFF2D1A)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
                  ),
                  child: Text(
                    _msg!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// সাদা ফানি মানুষ — কষ্ট করে পেছনে হেলে দড়ি টানছে
class _PullingManPainter extends CustomPainter {
  final double wobble;
  _PullingManPainter({this.wobble = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cx = size.width * 0.55;
    final cy = size.height * 0.55;

    // শরীর হেলে আছে (পেছনে টানছে)
    final bodyPath = Path()
      ..moveTo(cx, cy - 10)
      ..lineTo(cx - 8, cy + 12 + wobble)
      ..lineTo(cx + 8, cy + 12 - wobble)
      ..close();
    canvas.drawPath(bodyPath, white);

    // মাথা (গোল)
    canvas.drawCircle(Offset(cx, cy - 16), 8, white);

    // চোখ (ফাঁকা কালো)
    final eyePaint = Paint()..color = Colors.black87;
    canvas.drawCircle(Offset(cx - 2.5, cy - 17), 1.2, eyePaint);
    canvas.drawCircle(Offset(cx + 2.5, cy - 17), 1.2, eyePaint);

    // হাত — দড়ি ধরে আছে (ডান দিকে)
    canvas.drawLine(Offset(cx + 5, cy - 4), Offset(cx + 18, cy + wobble), stroke);
    canvas.drawLine(Offset(cx - 2, cy - 2), Offset(cx + 12, cy + 6 + wobble), stroke);

    // পা — পেছনে ছড়ানো (টানার ভঙ্গি)
    canvas.drawLine(Offset(cx - 6, cy + 10), Offset(cx - 16, cy + 20 + wobble), stroke);
    canvas.drawLine(Offset(cx + 4, cy + 12), Offset(cx + 14, cy + 22 - wobble), stroke);
  }

  @override
  bool shouldRepaint(covariant _PullingManPainter old) => old.wobble != wobble;
}

/// দড়ি
class _RopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white70
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(0, size.height * 0.5)
      ..quadraticBezierTo(size.width * 0.5, size.height * 0.3, size.width, size.height * 0.5);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
