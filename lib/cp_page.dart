import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'couple_shop_page.dart';

class CpPage extends StatefulWidget {
  const CpPage({super.key});
  @override
  State<CpPage> createState() => _CpPageState();
}

class _CpPageState extends State<CpPage> with SingleTickerProviderStateMixin {
  late AnimationController _shine;
  int _bottomTab = 0; // 0 = Blessing, 1 = Comment
  final TextEditingController _commentCtrl = TextEditingController();
  final List<String> _comments = [];

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _shine.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  void _openGiftSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _GiftBoxSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ---------- হিরো সেকশন ----------
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF8BBD0), Color(0xFFFFE4EC), Color(0xFFF3ECFF)],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      const Icon(Icons.help_outline, color: Colors.white, size: 22),
                      const SizedBox(width: 12),
                    ],
                  ),
                  // ভিজিটর / হার্ট কাউন্ট
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(children: const [
                          Icon(Icons.visibility, color: Colors.white70, size: 14),
                          SizedBox(width: 4),
                          Text('27', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ]),
                        Row(children: const [
                          Icon(Icons.favorite, color: Colors.white70, size: 14),
                          SizedBox(width: 4),
                          Text('400.9M', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // দুই অ্যাভাটার + হার্ট + ECG
                  SizedBox(
                    height: 130,
                    child: AnimatedBuilder(
                      animation: _shine,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _CpHeartPainter(t: _shine.value),
                          child: const SizedBox.expand(),
                        );
                      },
                    ),
                  ),
                  const Text('♥ 0', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  const SizedBox(height: 6),
                  // কাউন্টডাউন
                  const Text('203 D  04 : 38 : 08',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w300, letterSpacing: 1.5)),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          // ---------- ৩টা আইকন বাটন ----------
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _iconButton('Couple Shop', Icons.storefront, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CoupleShopPage()));
                }),
                _iconButton('Comment', Icons.comment, () => setState(() => _bottomTab = 1)),
                _iconButton('Blessing', Icons.card_giftcard, () => _openGiftSheet()),
              ],
            ),
          ),
          // ---------- নিচের ট্যাব ----------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _bottomTab = 0),
                  child: Text('Blessing(21500)',
                      style: TextStyle(
                          color: _bottomTab == 0 ? Colors.black87 : Colors.black38,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: () => setState(() => _bottomTab = 1),
                  child: Text('Comment(${_comments.length})',
                      style: TextStyle(
                          color: _bottomTab == 1 ? Colors.black87 : Colors.black38,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                const Icon(Icons.help_outline, color: Colors.black26, size: 18),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // ---------- ট্যাব কনটেন্ট ----------
          Expanded(
            child: _bottomTab == 0 ? _buildBlessingList() : _buildCommentList(),
          ),
        ],
      ),
    );
  }

  Widget _iconButton(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [Color(0xFFD7BFFF), Color(0xFF8A4FFF)]),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.black87, fontSize: 12)),
        ],
      ),
    );
  }

  // ---------- Blessing লিস্ট ----------
  Widget _buildBlessingList() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        // রিং কার্ড
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 70,
            height: 70,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEDE3FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.diamond, color: Color(0xFF8A4FFF), size: 34),
          ),
        ),
        // স্লিপিং কার্ড লিস্ট
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: List.generate(3, (i) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: const [
                    CircleAvatar(radius: 12, backgroundColor: Colors.black26, child: Icon(Icons.person, size: 14, color: Colors.white)),
                    SizedBox(width: 8),
                    Expanded(child: Text('ORKO sends the best wishes', style: TextStyle(color: Colors.black87, fontSize: 12))),
                    Text('❤️', style: TextStyle(fontSize: 14)),
                  ],
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        // স্টুলে অ্যাভাটার
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(4, (i) {
            return Column(
              children: [
                const Text('❤️', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 4),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF8A4FFF),
                  child: const Icon(Icons.person, color: Colors.white),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFF8A4FFF), borderRadius: BorderRadius.circular(6)),
                  child: const Text('ORKO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  // ---------- Comment লিস্ট (ফেসবুকের মতো) ----------
  Widget _buildCommentList() {
    return Column(
      children: [
        Expanded(
          child: _comments.isEmpty
              ? const Center(child: Text('No comments yet', style: TextStyle(color: Colors.black38)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _comments.length,
                  itemBuilder: (context, i) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(radius: 16, backgroundColor: Color(0xFFD7BFFF), child: Icon(Icons.person, size: 18, color: Colors.white)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: const Color(0xFFF2F4F8), borderRadius: BorderRadius.circular(14)),
                              child: Text(_comments[i], style: const TextStyle(color: Colors.black87, fontSize: 13)),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: const Color(0xFFF2F4F8), borderRadius: BorderRadius.circular(24)),
                  child: TextField(
                    controller: _commentCtrl,
                    style: const TextStyle(color: Colors.black87, fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Write a comment...',
                      hintStyle: TextStyle(color: Colors.black38),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  final txt = _commentCtrl.text.trim();
                  if (txt.isNotEmpty) {
                    setState(() {
                      _comments.add(txt);
                      _commentCtrl.clear();
                    });
                  }
                },
                child: const Icon(Icons.send, color: Color(0xFF8A4FFF), size: 26),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// হার্ট + ECG + দুই অ্যাভাটার আঁকা
class _CpHeartPainter extends CustomPainter {
  final double t;
  _CpHeartPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 10);
    final beat = 1.0 + 0.08 * math.sin(t * math.pi * 2);

    // ECG লাইন
    final ecg = Paint()
      ..color = Colors.pinkAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(c.dx - 60, c.dy - 6)
      ..lineTo(c.dx - 30, c.dy - 6)
      ..lineTo(c.dx - 20, c.dy - 16)
      ..lineTo(c.dx - 10, c.dy + 4)
      ..lineTo(c.dx, c.dy - 6)
      ..lineTo(c.dx + 30, c.dy - 6)
      ..lineTo(c.dx + 60, c.dy - 6);
    canvas.drawPath(path, ecg);

    // মাঝখানে গোলাপি হার্ট
    final heart = Path()
      ..moveTo(c.dx, c.dy + 8)
      ..cubicTo(c.dx - 18 * beat, c.dy - 10 * beat, c.dx - 10, c.dy - 22, c.dx, c.dy - 10)
      ..cubicTo(c.dx + 10, c.dy - 22, c.dx + 18 * beat, c.dy - 10 * beat, c.dx, c.dy + 8)
      ..close();
    canvas.drawPath(heart, Paint()..color = Colors.pinkAccent);
    canvas.drawPath(
      heart,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // দুই পাশে সাদা বর্ডারের অ্যাভাটার
    final left = Offset(c.dx - 80, c.dy - 4);
    final right = Offset(c.dx + 80, c.dy - 4);
    canvas.drawCircle(left, 28, Paint()..color = Colors.white);
    canvas.drawCircle(right, 28, Paint()..color = Colors.white);
    canvas.drawCircle(left, 24, Paint()..color = const Color(0xFFBDBDBD));
    canvas.drawCircle(right, 24, Paint()..color = const Color(0xFFCE93D8));
    canvas.drawCircle(left, 10, Paint()..color = Colors.white70);
    canvas.drawCircle(right, 10, Paint()..color = Colors.white70);
  }

  @override
  bool shouldRepaint(covariant _CpHeartPainter old) => old.t != t;
}

/// গিফট বক্স (বটম শিট)
class _GiftBoxSheet extends StatefulWidget {
  const _GiftBoxSheet();
  @override
  State<_GiftBoxSheet> createState() => _GiftBoxSheetState();
}

class _GiftBoxSheetState extends State<_GiftBoxSheet> {
  int _selected = 0;
  final List<Map<String, dynamic>> _gifts = [
    {'name': 'Dual Scepters', 'price': 300000, '3d': true},
    {'name': 'Elif archar', 'price': 50000, '3d': false},
    {'name': 'Kumys', 'price': 500, '3d': false},
    {'name': 'Star', 'price': 400, '3d': false},
    {'name': 'Dollar Rain', 'price': 9999, '3d': true},
    {'name': 'Eid Lamp', 'price': 1000, '3d': false},
    {'name': 'Happy clown', 'price': 200000, '3d': true},
    {'name': 'airplane', 'price': 10000, '3d': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.62,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // উপরের ব্যানার
          Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6A1B9A), Color(0xFF3F51B5)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('🏅', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Send 100 more gifts to earn this medal',
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.tealAccent.shade400, borderRadius: BorderRadius.circular(20)),
                  child: const Text('One-click gift\n🪙30,000,000',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          // ব্যালেন্স + ট্যাব
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: const [
                Text('🪙', style: TextStyle(fontSize: 14)),
                SizedBox(width: 4),
                Text('92,736', style: TextStyle(color: Colors.amber, fontSize: 14, fontWeight: FontWeight.bold)),
                SizedBox(width: 16),
                Text('Recharge>', style: TextStyle(color: Colors.amber, fontSize: 13)),
              ],
            ),
          ),
          // ট্যাব লিস্ট
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                _tabChip('Gift', true),
                _tabChip('Activity', false),
                _tabChip('Couple', false),
                _tabChip('Honor', false),
                _tabChip('SVIP', false),
                _tabChip('Court', false),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // গিফট গ্রিড
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.82,
              ),
              itemCount: _gifts.length,
              itemBuilder: (context, i) {
                final g = _gifts[i];
                final selected = _selected == i;
                return GestureDetector(
                  onTap: () => setState(() => _selected = i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF25252B),
                      borderRadius: BorderRadius.circular(10),
                      border: selected ? Border.all(color: Colors.greenAccent, width: 2) : null,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Center(
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF8A4FFF).withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.card_giftcard, color: Colors.amber),
                                ),
                              ),
                              if (g['3d'] == true)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(4)),
                                    child: const Text('3D', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(g['name'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 10)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6, top: 2),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('🪙', style: TextStyle(fontSize: 9)),
                              const SizedBox(width: 2),
                              Text('${g['price']}', style: const TextStyle(color: Colors.amber, fontSize: 10)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // নিচের ফিক্সড বার
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFF25252B), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: const [
                      Text('To ', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      Text('xiang', style: TextStyle(color: Colors.greenAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                      Icon(Icons.expand_less, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: const Color(0xFF25252B), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: const [
                      Text('1', style: TextStyle(color: Colors.white, fontSize: 13)),
                      Icon(Icons.expand_less, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(color: Colors.greenAccent, borderRadius: BorderRadius.circular(8)),
                  child: const Text('Send', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabChip(String label, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: Center(
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : Colors.white38,
                fontSize: 13,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
      ),
    );
  }
}
