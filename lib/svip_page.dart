import 'dart:math' as math;
import 'package:flutter/material.dart';

class SvipLevel {
  final int level;
  final int unlockPoints;
  final int unlockUsd;
  final int rechargeBonus;
  final int? dailyGiftM;
  final String? mondayTreasure;
  final int unlockedCount;
  final Color badgeColor;
  SvipLevel({
    required this.level,
    required this.unlockPoints,
    required this.unlockUsd,
    required this.rechargeBonus,
    this.dailyGiftM,
    this.mondayTreasure,
    required this.unlockedCount,
    required this.badgeColor,
  });
}

class SvipPrivilege {
  final String name;
  final IconData icon;
  SvipPrivilege(this.name, this.icon);
}

class SvipPage extends StatefulWidget {
  const SvipPage({super.key});
  @override
  State<SvipPage> createState() => _SvipPageState();
}

class _SvipPageState extends State<SvipPage> with SingleTickerProviderStateMixin {
  late AnimationController _shine;
  int _selected = 0; // SVIP1

  final List<SvipPrivilege> _privileges = [
    SvipPrivilege('Room online users pinned', Icons.push_pin),
    SvipPrivilege('Exclusive Medal', Icons.military_tech),
    SvipPrivilege('Exclusive icon', Icons.verified),
    SvipPrivilege('Exclusive gifts', Icons.card_giftcard),
    SvipPrivilege('Special Broadcast', Icons.campaign),
    SvipPrivilege('GIF Avatar', Icons.gif_box),
    SvipPrivilege('Exclusive expression', Icons.emoji_emotions),
    SvipPrivilege('Removed from visitor list', Icons.visibility_off),
    SvipPrivilege('Colored Room Name', Icons.home),
    SvipPrivilege('Daily gifts', Icons.redeem),
    SvipPrivilege('Monday Treasures', Icons.inventory_2),
    SvipPrivilege('Exclusive headwear', Icons.face_retouching_natural),
    SvipPrivilege('0% Recharge bonus', Icons.savings),
    SvipPrivilege('Customized Banner', Icons.wallpaper),
    SvipPrivilege('Exclusive mounts', Icons.directions_car),
    SvipPrivilege('Hidden Gift board', Icons.visibility_off_outlined),
    SvipPrivilege('Anti-Go after', Icons.gps_fixed),
    SvipPrivilege('Treasure skin', Icons.diamond),
    SvipPrivilege('Customized Medal', Icons.workspace_premium),
    SvipPrivilege('Custom Nameplate', Icons.badge),
    SvipPrivilege('Anonymous on Ranking', Icons.emoji_events),
    SvipPrivilege('Exclusive ring', Icons.diamond_outlined),
    SvipPrivilege('Do Not Disturb mode', Icons.do_not_disturb),
    SvipPrivilege('Prevent being kicked out', Icons.shield),
    SvipPrivilege('Prevent removing mic', Icons.mic_off),
    SvipPrivilege('Special custom mount and hea...', Icons.tune),
    SvipPrivilege('Online global notification', Icons.notifications_active),
    SvipPrivilege('Letter ID', Icons.badge_outlined),
    SvipPrivilege('Unban account', Icons.person_add_alt_1),
    SvipPrivilege('Remove broadcast', Icons.volume_off),
    SvipPrivilege('Ban account', Icons.person_off),
  ];

  final List<SvipLevel> _levels = [
    SvipLevel(level: 1, unlockPoints: 2940000, unlockUsd: 98, rechargeBonus: 0, unlockedCount: 6, badgeColor: Colors.amber),
    SvipLevel(level: 2, unlockPoints: 2940000, unlockUsd: 98, rechargeBonus: 0, unlockedCount: 8, badgeColor: Colors.blueAccent),
    SvipLevel(level: 3, unlockPoints: 17640000, unlockUsd: 588, rechargeBonus: 6, dailyGiftM: 100, mondayTreasure: '50.0M', unlockedCount: 14, badgeColor: Colors.purpleAccent),
    SvipLevel(level: 4, unlockPoints: 74640000, unlockUsd: 2488, rechargeBonus: 12, dailyGiftM: 150, mondayTreasure: '80.0M', unlockedCount: 17, badgeColor: Colors.deepOrangeAccent),
    SvipLevel(level: 5, unlockPoints: 179640000, unlockUsd: 5988, rechargeBonus: 18, dailyGiftM: 200, mondayTreasure: '100.0M', unlockedCount: 21, badgeColor: Colors.redAccent),
    SvipLevel(level: 6, unlockPoints: 419640000, unlockUsd: 13988, rechargeBonus: 24, dailyGiftM: 250, mondayTreasure: '200.0M', unlockedCount: 23, badgeColor: Colors.amberAccent),
    SvipLevel(level: 7, unlockPoints: 839640000, unlockUsd: 27988, rechargeBonus: 30, dailyGiftM: 300, mondayTreasure: '300.0M', unlockedCount: 27, badgeColor: Colors.pinkAccent),
    SvipLevel(level: 8, unlockPoints: 1799640000, unlockUsd: 59988, rechargeBonus: 40, dailyGiftM: 350, mondayTreasure: '500.0M', unlockedCount: 30, badgeColor: Colors.deepPurpleAccent),
    SvipLevel(level: 9, unlockPoints: 2999640000, unlockUsd: 99988, rechargeBonus: 50, dailyGiftM: 400, mondayTreasure: '800.0M', unlockedCount: 31, badgeColor: Colors.orangeAccent),
    SvipLevel(level: 10, unlockPoints: 4499640000, unlockUsd: 149988, rechargeBonus: 60, dailyGiftM: 450, mondayTreasure: '1.0B', unlockedCount: 31, badgeColor: Colors.lightGreenAccent),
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
    final lvl = _levels[_selected];
    return Scaffold(
      backgroundColor: const Color(0xFF2A0B3E), // ডার্ক পার্পেল বেস
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildTabs(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHero(lvl),
                    _buildExclusivePrivileges(lvl),
                    _buildGifts(lvl),
                    _buildPrivilegesGrid(lvl),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('More SVIP privileges will be available in the future',
                          style: TextStyle(color: Colors.white38, fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Center(
              child: Text('SVIP', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const Icon(Icons.assignment_outlined, color: Colors.amber, size: 22),
          const SizedBox(width: 10),
          const Icon(Icons.help_outline, color: Colors.amber, size: 22),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _levels.length,
        itemBuilder: (context, i) {
          final selected = i == _selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _selected = i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  'SVIP${_levels[i].level}',
                  style: TextStyle(
                    color: selected ? Colors.amber : Colors.white54,
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHero(SvipLevel lvl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF4A148C).withOpacity(0.6),
            const Color(0xFF2A0B3E),
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // বাম দিকের তথ্য
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SVIP${lvl.level}',
                    style: const TextStyle(color: Colors.amber, fontSize: 26, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text('${lvl.unlockPoints} points(\$${lvl.unlockUsd}) to unlock SVIP${lvl.level + 1}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 4),
                const Icon(Icons.lock_outline, color: Colors.white54, size: 16),
                const SizedBox(height: 8),
                const Text('0', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: 0.1,
                    minHeight: 6,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Settlement Date: 2027/01/27 01:00', style: TextStyle(color: Colors.white60, fontSize: 10)),
                const SizedBox(height: 4),
                const Text('360,000 points(\$12) to keep level', style: TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ),
          // ডান দিকে ব্যাজ (কাস্টম আঁকা + অ্যানিমেশন)
          SizedBox(
            width: 150,
            height: 150,
            child: AnimatedBuilder(
              animation: _shine,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SvipBadgePainter(level: lvl.level, color: lvl.badgeColor, t: _shine.value),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExclusivePrivileges(SvipLevel lvl) {
    final hasHeadwear = lvl.level >= 3;
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🌿  ', style: TextStyle(color: Colors.amber)),
              Text('Exclusive Privileges', style: TextStyle(color: Colors.amber, fontSize: 14, fontWeight: FontWeight.bold)),
              Text('  🌿', style: TextStyle(color: Colors.amber)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: _privCard('Medal', _buildSmallBadge(lvl))),
              const SizedBox(width: 10),
              Expanded(child: _privCard('Nameplate', _buildNameplate(lvl))),
              if (hasHeadwear) ...[
                const SizedBox(width: 10),
                Expanded(child: _privCard('Headwear', _buildHeadwear(lvl))),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _privCard(String label, Widget child) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: const Color(0xFF3A1652),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF4A148C).withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: child),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallBadge(SvipLevel lvl) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Colors.amber, lvl.badgeColor]),
      ),
      child: Center(
        child: Text('${lvl.level}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildNameplate(SvipLevel lvl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.amber, lvl.badgeColor]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('SVIP${lvl.level}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildHeadwear(SvipLevel lvl) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: lvl.badgeColor, width: 3),
      ),
      child: const Icon(Icons.face, color: Colors.white70, size: 30),
    );
  }

  Widget _buildGifts(SvipLevel lvl) {
    if (lvl.level < 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          _giftCard('Daily gifts from the official team',
              'Collection time:Every day 00:00-23:59(KSA time)', '🪙${lvl.dailyGiftM}.0M'),
          if (lvl.mondayTreasure != null)
            _giftCard('Monday exclusive golds treasure',
                'Every Monday 00:00~23:59 (KSA time)', '🪙${lvl.mondayTreasure}'),
        ],
      ),
    );
  }

  Widget _giftCard(String title, String subtitle, String amount) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF3A1652),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF4A148C),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.card_giftcard, color: Colors.amber, size: 34),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFF2A0B3E), borderRadius: BorderRadius.circular(12)),
            child: Text(amount, style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivilegesGrid(SvipLevel lvl) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text('🌿  ', style: TextStyle(color: Colors.amber)),
            Text('SVIP Privileges', style: TextStyle(color: Colors.amber, fontSize: 14, fontWeight: FontWeight.bold)),
            Text('  🌿', style: TextStyle(color: Colors.amber)),
          ],
        ),
        const SizedBox(height: 6),
        Text('(${lvl.unlockedCount}/${_privileges.length})',
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 10),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.9,
          ),
          itemCount: _privileges.length,
          itemBuilder: (context, i) {
            final unlocked = i < lvl.unlockedCount;
            final p = _privileges[i];
            return AnimatedBuilder(
              animation: _shine,
              builder: (context, _) {
                final glow = unlocked ? (0.4 + 0.6 * _shine.value) : 0.0;
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A1652),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: unlocked ? Colors.amber.withOpacity(glow) : Colors.white12,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(p.icon, color: unlocked ? Colors.amber : Colors.white38, size: 26),
                      const SizedBox(height: 6),
                      Text(
                        p.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unlocked ? Colors.white : Colors.white38,
                          fontSize: 10,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// SVIP ব্যাজ আঁকার কাস্টম পেইন্টার (প্রতি লেভেলে আলাদা রঙ + অ্যানিমেশন)
class _SvipBadgePainter extends CustomPainter {
  final int level;
  final Color color;
  final double t;
  _SvipBadgePainter({required this.level, required this.color, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final pulse = 1.0 + 0.05 * math.sin(t * math.pi * 2);

    // ডানা
    final wingPaint = Paint()..color = Colors.amber.withOpacity(0.7);
    for (int i = 0; i < 3; i++) {
      final off = 6.0 * i;
      final l = Path()
        ..moveTo(c.dx - 20, c.dy)
        ..quadraticBezierTo(c.dx - 60 - off, c.dy - 30, c.dx - 40, c.dy + 10)
        ..close();
      final r = Path()
        ..moveTo(c.dx + 20, c.dy)
        ..quadraticBezierTo(c.dx + 60 + off, c.dy - 30, c.dx + 40, c.dy + 10)
        ..close();
      canvas.drawPath(l, wingPaint);
      canvas.drawPath(r, wingPaint);
    }

    // ঢাল
    final shield = Path()
      ..moveTo(c.dx - 32 * pulse, c.dy - 30)
      ..lineTo(c.dx + 32 * pulse, c.dy - 30)
      ..lineTo(c.dx + 24, c.dy + 30)
      ..quadraticBezierTo(c.dx, c.dy + 46, c.dx - 24, c.dy + 30)
      ..close();
    canvas.drawPath(shield, Paint()..color = color.withOpacity(0.85));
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
        text: '$level',
        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SvipBadgePainter old) => old.t != t || old.level != level;
}
