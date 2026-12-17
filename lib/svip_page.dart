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
  final String badgeAsset;
  SvipLevel({
    required this.level,
    required this.unlockPoints,
    required this.unlockUsd,
    required this.rechargeBonus,
    this.dailyGiftM,
    this.mondayTreasure,
    required this.unlockedCount,
    required this.badgeAsset,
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
  int _selected = 0;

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
    SvipLevel(level: 1, unlockPoints: 2940000, unlockUsd: 98, rechargeBonus: 0, unlockedCount: 6, badgeAsset: 'assets/svip/badge1.gif'),
    SvipLevel(level: 2, unlockPoints: 2940000, unlockUsd: 98, rechargeBonus: 0, unlockedCount: 8, badgeAsset: 'assets/svip/badge2.gif'),
    SvipLevel(level: 3, unlockPoints: 17640000, unlockUsd: 588, rechargeBonus: 6, dailyGiftM: 100, mondayTreasure: '50.0M', unlockedCount: 14, badgeAsset: 'assets/svip/badge3.gif'),
    SvipLevel(level: 4, unlockPoints: 74640000, unlockUsd: 2488, rechargeBonus: 12, dailyGiftM: 150, mondayTreasure: '80.0M', unlockedCount: 17, badgeAsset: 'assets/svip/badge4.gif'),
    SvipLevel(level: 5, unlockPoints: 179640000, unlockUsd: 5988, rechargeBonus: 18, dailyGiftM: 200, mondayTreasure: '100.0M', unlockedCount: 21, badgeAsset: 'assets/svip/badge5.gif'),
    SvipLevel(level: 6, unlockPoints: 419640000, unlockUsd: 13988, rechargeBonus: 24, dailyGiftM: 250, mondayTreasure: '200.0M', unlockedCount: 23, badgeAsset: 'assets/svip/badge6.gif'),
    SvipLevel(level: 7, unlockPoints: 839640000, unlockUsd: 27988, rechargeBonus: 30, dailyGiftM: 300, mondayTreasure: '300.0M', unlockedCount: 27, badgeAsset: 'assets/svip/badge7.gif'),
    SvipLevel(level: 8, unlockPoints: 1799640000, unlockUsd: 59988, rechargeBonus: 40, dailyGiftM: 350, mondayTreasure: '500.0M', unlockedCount: 30, badgeAsset: 'assets/svip/badge8.gif'),
    SvipLevel(level: 9, unlockPoints: 2999640000, unlockUsd: 99988, rechargeBonus: 50, dailyGiftM: 400, mondayTreasure: '800.0M', unlockedCount: 31, badgeAsset: 'assets/svip/badge9.gif'),
    SvipLevel(level: 10, unlockPoints: 4499640000, unlockUsd: 149988, rechargeBonus: 60, dailyGiftM: 450, mondayTreasure: '1.0B', unlockedCount: 31, badgeAsset: 'assets/svip/badge10.gif'),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF08030F), Color(0xFF140826), Color(0xFF08030F)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/svip_bg.png'),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
                child: Column(
                  children: [
                    _buildTopBar(),
                    _buildTabs(),
                    _buildHero(lvl),
                  ],
                ),
              ),
              // ---------- জোড়ের মাঝখানে পার্পেল শাইনিং লাইন (ডান → বাম) ----------
              SizedBox(
                height: 2,
                child: AnimatedBuilder(
                  animation: _shine,
                  builder: (context, _) {
                    // ডান (1.0) থেকে বাম (-1.0) — লুপে অনবরত
                    final pos = 1.0 - (_shine.value * 2.0);
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(pos, 0),
                          end: Alignment(pos - 0.35, 0),
                          colors: const [
                            Colors.transparent,
                            Color(0xFF8A2BE2),
                            Color(0xFFD580FF),
                            Color(0xFF8A2BE2),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF8A2BE2).withOpacity(0.7),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildExclusivePrivileges(lvl),
                      _buildGifts(lvl),
                      _buildPrivilegesGrid(lvl),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text('More SVIP privileges will be available in the future',
                            style: TextStyle(color: Colors.white38, fontSize: 11, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
          Expanded(
            child: Center(
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                ).createShader(bounds),
                child: Text('SVIP', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
              ),
            ),
          ),
          const Icon(Icons.assignment_outlined, color: Color(0xFFD4A017), size: 22),
          const SizedBox(width: 10),
          const Icon(Icons.help_outline, color: Color(0xFFD4A017), size: 22),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return SizedBox(
      height: 32,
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SVIP${_levels[i].level}',
                      style: TextStyle(
                        color: selected ? const Color(0xFFFFD700) : Colors.white54,
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    if (selected)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        width: 20,
                        height: 2,
                        color: const Color(0xFFFFD700),
                      ),
                  ],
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.6, -0.3),
          radius: 1.2,
          colors: [
            const Color(0xFFD4A017).withOpacity(0.3),
            const Color(0xFF140826).withOpacity(0.6),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                      ).createShader(bounds),
                      child: Text('SVIP${lvl.level}',
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
                    ),
                    const SizedBox(height: 6),
                    Text('${lvl.unlockPoints} points(\$${lvl.unlockUsd}) to unlock SVIP${lvl.level + 1}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
                    const SizedBox(height: 6),
                    const Icon(Icons.lock_outline, color: Color(0xFFD4A017), size: 16),
                    const SizedBox(height: 8),
                    const Text('0', style: TextStyle(color: Color(0xFFFFD700), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 120,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: 0.15,
                          minHeight: 5,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFD700)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Settlement Date: 2027/01/27 01:00', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
                    const SizedBox(height: 4),
                    const Text('360,000 points(\$12) to keep level', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
                  ],
                ),
                ),
              ),
              // ---------- ব্যাজের জায়গা (asset পরে বসবে) ----------
              Padding(
                padding: const EdgeInsets.only(top: 110, right: 35),
                child: SizedBox(
                  width: 230,
                  height: 230,
                  child: AnimatedBuilder(
                  animation: _shine,
                  builder: (context, _) {
                    return Center(
                      child: Image.asset(
                        lvl.badgeAsset,
                        width: 220,
                        height: 220,
                        errorBuilder: (context, error, stack) {
                          // asset না থাকলে placeholder
                          return CustomPaint(
                            painter: _SvipBadgePainter(level: lvl.level, t: _shine.value),
                            child: const SizedBox.expand(),
                          );
                        },
                      ),
                    );
                  },
                  ),
                ),
              ),
            ],
          ),
          // স্টেজ/চাদর (ট্রান্সপারেন্ট - ছবি উপরে বসবে)
          Container(
            height: 65,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.transparent,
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
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🌿  ', style: TextStyle(color: Color(0xFFD4A017))),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                ).createShader(bounds),
                child: const Text('Exclusive Privileges',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
              ),
              const Text('  🌿', style: TextStyle(color: Color(0xFFD4A017))),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(child: _privCard('Medal', _buildMedal(lvl))),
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
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFF140826),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4A017).withOpacity(0.6), width: 1.2),
        boxShadow: [
          BoxShadow(color: const Color(0xFFD4A017).withOpacity(0.15), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFF08030F),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: child),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(label, style: const TextStyle(color: Color(0xFFFFD700), fontSize: 10, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildMedal(SvipLevel lvl) {
    return Image.asset(
      lvl.badgeAsset,
      width: 180,
      height: 180,
      errorBuilder: (context, error, stack) {
        return Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFF8A4FFF)]),
            boxShadow: [BoxShadow(color: const Color(0xFFFFD700).withOpacity(0.4), blurRadius: 10)],
          ),
          child: Center(
            child: Text('${lvl.level}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
          ),
        );
      },
    );
  }

  Widget _buildNameplate(SvipLevel lvl) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFF8A4FFF)]),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: const Color(0xFFFFD700).withOpacity(0.4), blurRadius: 8)],
      ),
      child: Text('SVIP${lvl.level}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
    );
  }

  Widget _buildHeadwear(SvipLevel lvl) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4A017), width: 3),
        boxShadow: [BoxShadow(color: const Color(0xFFD4A017).withOpacity(0.4), blurRadius: 8)],
      ),
      child: const Icon(Icons.face, color: Colors.white70, size: 20),
    );
  }

  Widget _buildGifts(SvipLevel lvl) {
    if (lvl.level < 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          _giftCard('assets/svip_gift_purple.png', 'Daily gifts from the official team',
              'Collection time:Every day 00:00-23:59(KSA time)', '🪙${lvl.dailyGiftM}.0M'),
          if (lvl.mondayTreasure != null)
            _giftCard('assets/svip_gift_red.png', 'Monday exclusive golds treasure',
                'Every Monday 00:00~23:59 (KSA time)', '🪙${lvl.mondayTreasure}'),
        ],
      ),
    );
  }

  Widget _giftCard(String imageAsset, String title, String subtitle, String amount) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF140826),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4A017).withOpacity(0.5), width: 1.2),
        boxShadow: [BoxShadow(color: const Color(0xFFD4A017).withOpacity(0.12), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF08030F),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD4A017).withOpacity(0.4)),
            ),
            child: const Icon(Icons.card_giftcard, color: Color(0xFFFFD700), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF08030F),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD4A017).withOpacity(0.4)),
            ),
            child: Text(amount, style: const TextStyle(color: Color(0xFFFFD700), fontSize: 10, fontWeight: FontWeight.bold)),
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
          children: [
            const Text('🌿  ', style: TextStyle(color: Color(0xFFD4A017))),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
              ).createShader(bounds),
              child: const Text('SVIP Privileges',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
            ),
            const Text('  🌿', style: TextStyle(color: Color(0xFFD4A017))),
          ],
        ),
        const SizedBox(height: 6),
        Text('(${lvl.unlockedCount}/${_privileges.length})',
            style: const TextStyle(color: Colors.white54, fontSize: 10, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))])),
        const SizedBox(height: 10),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 0.85,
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
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF140826),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: unlocked ? const Color(0xFFFFD700).withOpacity(glow) : Colors.white12,
                    ),
                    boxShadow: unlocked
                        ? [BoxShadow(color: const Color(0xFFD4A017).withOpacity(0.15 * glow), blurRadius: 8)]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(p.icon, color: unlocked ? const Color(0xFFFFD700) : Colors.white38, size: 22),
                      const SizedBox(height: 6),
                      Text(
                        p.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unlocked ? Colors.white : Colors.white38,
                          fontSize: 9,
                          height: 1.2, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))]),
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

class _SvipBadgePainter extends CustomPainter {
  final int level;
  final double t;
  _SvipBadgePainter({required this.level, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final pulse = 1.0 + 0.05 * math.sin(t * math.pi * 2);

    final wingPaint = Paint()..color = const Color(0xFFD4A017).withOpacity(0.8);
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

    final shield = Path()
      ..moveTo(c.dx - 32 * pulse, c.dy - 30)
      ..lineTo(c.dx + 32 * pulse, c.dy - 30)
      ..lineTo(c.dx + 24, c.dy + 30)
      ..quadraticBezierTo(c.dx, c.dy + 46, c.dx - 24, c.dy + 30)
      ..close();
    canvas.drawPath(shield, Paint()..color = const Color(0xFF8A4FFF));
    canvas.drawPath(
      shield,
      Paint()
        ..color = const Color(0xFFFFD700)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '$level',
        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, shadows: [const Shadow(color: Colors.black, blurRadius: 6, offset: Offset(0, 1))]),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SvipBadgePainter old) => old.t != t || old.level != level;
}
