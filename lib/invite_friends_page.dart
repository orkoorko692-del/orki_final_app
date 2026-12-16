import 'dart:math' as math;
import 'package:flutter/material.dart';

class InviteFriendsPage extends StatefulWidget {
  const InviteFriendsPage({super.key});
  @override
  State<InviteFriendsPage> createState() => _InviteFriendsPageState();
}

class _InviteFriendsPageState extends State<InviteFriendsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _shine;
  bool _usdSelected = true;
  bool _nextLevelTab = true;
  bool _rankThis = true;
  bool _globalRank = true;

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
      backgroundColor: const Color(0xFFF3ECFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Invite Friends to Earn Coins',
            style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
                _buildHeroSection(),
                _buildLiveFeed(),
                _buildTotalRewardCard(),
                _buildStatsSection(),
                _buildNextLevelSection(),
                _buildRankSection(),
              ],
            ),
          ),
          // স্টিকি Invite users বাটন
          Positioned(
            left: 24,
            right: 24,
            bottom: 16,
            child: _ShiningButton(
              shine: _shine,
              label: 'Invite users',
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  // ---------- হিরো সেকশন ----------
  Widget _buildHeroSection() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF8A4FFF).withOpacity(0.25),
            const Color(0xFFD7BFFF),
            const Color(0xFFF3ECFF),
          ],
        ),
      ),
      child: Column(
        children: [
          // টগল Golds | USD
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _usdSelected = false),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: _usdSelected ? const Color(0xFFD7BFFF) : const Color(0xFF7B3FE4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('Golds',
                            style: TextStyle(
                                color: _usdSelected ? const Color(0xFF6A1B9A) : Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _usdSelected = true),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: _usdSelected ? const Color(0xFF7B3FE4) : const Color(0xFFD7BFFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('USD',
                            style: TextStyle(
                                color: _usdSelected ? Colors.white : const Color(0xFF6A1B9A),
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // হিরো ব্যানার
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: AnimatedBuilder(
              animation: _shine,
              builder: (context, _) {
                final t = _shine.value;
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment(-1 + 2 * t, 0),
                      end: Alignment(1 + 2 * t, 0),
                      colors: const [
                        Color(0xFF8A4FFF),
                        Color(0xFFD7BFFF),
                        Color(0xFF8A4FFF),
                        Color(0xFF6A1B9A),
                      ],
                    ),
                  ),
                  child: Column(
                    children: const [
                      Text('Invite friends to recharge',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('Earn monthly 1500\$',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                    ],
                  ),
                );
              },
            ),
          ),
          // ট্রেজার বক্স (কাস্টম আঁকা + ভাসমান কয়েন)
          SizedBox(
            height: 200,
            child: AnimatedBuilder(
              animation: _shine,
              builder: (context, _) {
                return CustomPaint(
                  painter: _TreasurePainter(t: _shine.value),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
          // কাউন্টডাউন
          const Text('Task reset countdown',
              style: TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.w600)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _countBox('15', 'Day'),
                _countBox('14', 'Hour'),
                _countBox('59', 'Min'),
                _countBox('30', 'Sec'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _countBox(String num, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(color: const Color(0xFF8A4FFF), borderRadius: BorderRadius.circular(6)),
            child: Text(num, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 3),
          Text(label, style: const TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }

  // ---------- লাইভ ফিড ----------
  Widget _buildLiveFeed() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: AnimatedBuilder(
        animation: _shine,
        builder: (context, _) {
          final t = _shine.value;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment(-1 + 2 * t, 0),
                end: Alignment(1 + 2 * t, 0),
                colors: const [Color(0xFF8A4FFF), Color(0xFFD7BFFF), Color(0xFF8A4FFF)],
              ),
            ),
            child: Row(
              children: const [
                CircleAvatar(radius: 10, backgroundColor: Colors.white24, child: Icon(Icons.person, size: 12, color: Colors.white)),
                SizedBox(width: 8),
                Expanded(
                  child: Text('RANJHA reached Lv1! Accumulated 0.5 USD',
                      style: TextStyle(color: Colors.white, fontSize: 11), overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------- Total Reward কার্ড ----------
  Widget _buildTotalRewardCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const CircleAvatar(radius: 26, backgroundColor: Color(0xFFD7BFFF), child: Icon(Icons.person, color: Colors.white)),
                  Positioned(
                    bottom: -8,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFF6A1B9A), borderRadius: BorderRadius.circular(8)),
                      child: const Center(child: Text('Lv. 0', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Total Reward', style: TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.bold, fontSize: 15)),
                  SizedBox(height: 4),
                  Text('\$0', style: TextStyle(color: Color(0xFFFF9800), fontWeight: FontWeight.w900, fontSize: 22)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '*Rewards ≥ \$10 can be withdrawn. Rewards < \$10 will be automatically converted into golds after the event ends.',
            style: TextStyle(color: Color(0xFF6A1B9A), fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  // ---------- স্ট্যাট সেকশন ----------
  Widget _buildStatsSection() {
    return AnimatedBuilder(
      animation: _shine,
      builder: (context, _) {
        final t = _shine.value;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(1 + 2 * t, 0),
              colors: const [Color(0xFF8A4FFF), Color(0xFF6A1B9A), Color(0xFF8A4FFF)],
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: const [
                        Text('Number of invitees\nin this period', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 12)),
                        SizedBox(height: 6),
                        Text('0', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 44, color: Colors.white24),
                  Expanded(
                    child: Column(
                      children: const [
                        Text('Golds recharged\nby friends', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 12)),
                        SizedBox(height: 6),
                        Text('0', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text('View details >', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        );
      },
    );
  }

  // ---------- Next level সেকশন ----------
  Widget _buildNextLevelSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          // ট্যাব
          Row(
            children: [
              Expanded(child: _tabButton('Next level', _nextLevelTab, () => setState(() => _nextLevelTab = true))),
              Expanded(child: _tabButton('All levels', !_nextLevelTab, () => setState(() => _nextLevelTab = false))),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Next level reward', style: TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          // ট্রেজার আইকন + Lv.1 + $0.5
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFC107), width: 2),
                ),
                child: const Icon(Icons.card_giftcard, color: Color(0xFFE65100), size: 50),
              ),
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFF6A1B9A), borderRadius: BorderRadius.circular(8)),
                  child: const Text('Lv.1', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
              Positioned(
                bottom: -10,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0xFF8A4FFF), borderRadius: BorderRadius.circular(8)),
                    child: const Text('\$0.5', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Complete any task to upgrade:', style: TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _taskCard('Invite friends to recharge 3,600,000 golds', '( 0 / 3,600,000 )', 0, 3600000, '3,600,000'),
          const SizedBox(height: 10),
          _taskCard('Invite 1 friends', '( 0 / 1 )', 0, 1, '1'),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '*When countdown ends, invited-friend\'s not bound for long enough 16 days will continue accumulate the recharge reward.',
              style: TextStyle(color: Color(0xFF6A1B9A), fontSize: 11, height: 1.4),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _tabButton(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF8E1) : const Color(0xFF8A4FFF),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: Center(
          child: Text(label,
              style: TextStyle(color: selected ? const Color(0xFF6A1B9A) : Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _taskCard(String title, String counter, int progress, int max, String maxLabel) {
    return AnimatedBuilder(
      animation: _shine,
      builder: (context, _) {
        final t = _shine.value;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(1 + 2 * t, 0),
              colors: const [Color(0xFF8A4FFF), Color(0xFF6A1B9A), Color(0xFF8A4FFF)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              Text(counter, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: max == 0 ? 0 : progress / max,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$progress', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  Text(maxLabel, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------- র‍্যাংক সেকশন ----------
  Widget _buildRankSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _tabButton('Rank this period', _rankThis, () => setState(() => _rankThis = true))),
              Expanded(child: _tabButton('Rank last period', !_rankThis, () => setState(() => _rankThis = false))),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _globalRank = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: _globalRank ? const Color(0xFF8A4FFF) : const Color(0xFFEDE3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text('Global',
                            style: TextStyle(
                                color: _globalRank ? Colors.white : const Color(0xFF6A1B9A),
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _globalRank = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: !_globalRank ? const Color(0xFF8A4FFF) : const Color(0xFFEDE3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text('Local',
                            style: TextStyle(
                                color: !_globalRank ? Colors.white : const Color(0xFF6A1B9A),
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _rankRow(1, 'HEADSHOT', '\$2'),
          _rankRow(2, 'RANJHA', '\$2'),
          _rankRow(3, 'Diit Li', '\$0.5'),
          _rankRow(4, 'shubam', '\$0.5'),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _rankRow(int rank, String name, String reward) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 24, child: Text('$rank', style: const TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.bold))),
          const CircleAvatar(radius: 16, backgroundColor: Color(0xFFD7BFFF), child: Icon(Icons.person, size: 18, color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: const TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.w600))),
          Text(reward, style: const TextStyle(color: Color(0xFFFF9800), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

/// শাইনিং গ্লসি বাটন
class _ShiningButton extends StatelessWidget {
  final AnimationController shine;
  final String label;
  final VoidCallback onTap;
  const _ShiningButton({required this.shine, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shine,
      builder: (context, _) {
        final t = shine.value;
        return GestureDetector(
          onTap: onTap,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                begin: Alignment(-1 + 2 * t, 0),
                end: Alignment(1 + 2 * t, 0),
                colors: const [
                  Color(0xFF8A4FFF),
                  Color(0xFFD7BFFF),
                  Color(0xFF8A4FFF),
                  Color(0xFF6A1B9A),
                ],
              ),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
            ),
            child: Center(
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        );
      },
    );
  }
}

/// কাস্টম আঁকা ট্রেজার বক্স + ভাসমান কয়েন
class _TreasurePainter extends CustomPainter {
  final double t;
  _TreasurePainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    // বক্সের বডি
    final boxRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy + 20), width: 120, height: 70),
      const Radius.circular(10),
    );
    canvas.drawRRect(boxRect, Paint()..color = const Color(0xFF8A4FFF));
    canvas.drawRRect(
      boxRect,
      Paint()
        ..color = const Color(0xFF6A1B9A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // ঢাকনা (উপরে খোলা)
    final lid = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(c.dx, c.dy - 25), width: 130, height: 30),
      const Radius.circular(10),
    );
    canvas.drawRRect(lid, Paint()..color = const Color(0xFFB388FF));

    // ভেতরের সোনালি কয়েন
    final coinPaint = Paint()..color = const Color(0xFFFFC107);
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(c.dx - 30 + i * 15, c.dy - 6), 8, coinPaint);
    }

    // ভাসমান কয়েন
    for (int i = 0; i < 8; i++) {
      final angle = t * math.pi * 2 + i * 0.8;
      final dx = 70 * math.cos(angle);
      final dy = 30 * math.sin(angle);
      canvas.drawCircle(Offset(c.dx + dx, c.dy - 30 + dy), 7, coinPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TreasurePainter old) => old.t != t;
}
