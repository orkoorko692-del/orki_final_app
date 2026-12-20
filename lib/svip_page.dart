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
    SvipLevel(level: 1, unlockPoints: 360000, unlockUsd: 12, rechargeBonus: 0, unlockedCount: 6, badgeAsset: 'assets/svip/badge1.png'),
    SvipLevel(level: 2, unlockPoints: 3300000, unlockUsd: 110, rechargeBonus: 0, unlockedCount: 8, badgeAsset: 'assets/svip/badge2.png'),
    SvipLevel(level: 3, unlockPoints: 18000000, unlockUsd: 600, rechargeBonus: 6, dailyGiftM: 100, mondayTreasure: '50.0M', unlockedCount: 14, badgeAsset: 'assets/svip/badge3.png'),
    SvipLevel(level: 4, unlockPoints: 75000000, unlockUsd: 2500, rechargeBonus: 12, dailyGiftM: 150, mondayTreasure: '80.0M', unlockedCount: 17, badgeAsset: 'assets/svip/badge4.png'),
    SvipLevel(level: 5, unlockPoints: 180000000, unlockUsd: 6000, rechargeBonus: 18, dailyGiftM: 200, mondayTreasure: '100.0M', unlockedCount: 21, badgeAsset: 'assets/svip/badge5.png'),
    SvipLevel(level: 6, unlockPoints: 420000000, unlockUsd: 14000, rechargeBonus: 24, dailyGiftM: 250, mondayTreasure: '200.0M', unlockedCount: 23, badgeAsset: 'assets/svip/badge6.png'),
    SvipLevel(level: 7, unlockPoints: 840000000, unlockUsd: 28000, rechargeBonus: 30, dailyGiftM: 300, mondayTreasure: '300.0M', unlockedCount: 27, badgeAsset: 'assets/svip/badge7.png'),
    SvipLevel(level: 8, unlockPoints: 1800000000, unlockUsd: 60000, rechargeBonus: 40, dailyGiftM: 350, mondayTreasure: '500.0M', unlockedCount: 30, badgeAsset: 'assets/svip/badge8.png'),
    SvipLevel(level: 9, unlockPoints: 3000000000, unlockUsd: 100000, rechargeBonus: 50, dailyGiftM: 400, mondayTreasure: '800.0M', unlockedCount: 31, badgeAsset: 'assets/svip/badge9.png'),
    SvipLevel(level: 10, unlockPoints: 4500000000, unlockUsd: 150000, rechargeBonus: 60, dailyGiftM: 450, mondayTreasure: '1.0B', unlockedCount: 31, badgeAsset: 'assets/svip/badge10.png'),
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
          image: DecorationImage(
            image: AssetImage('assets/svip_bg_lower.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/svip_bg_new2.png'),
                    fit: BoxFit.cover,
                    alignment: Alignment(0.8, -1.0),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.35),
                      ),
                      child: Column(
                        children: [
                          _buildTabs(),
                        ],
                      ),
                    ),
                    _buildHero(lvl),
                  ],
                ),
              ),
              SizedBox(
                height: 2,
                child: AnimatedBuilder(
                  animation: _shine,
                  builder: (context, _) {
                    final pos = 1.0 - (_shine.value * 2.0);
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(pos, 0),
                          end: Alignment(pos - 0.35, 0),
                          colors: const [
                            Colors.transparent,
                            Color(0xFFFFD700),
                            Color(0xFFFFF8DC),
                            Color(0xFFFFD700),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withOpacity(0.7),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              _buildExclusivePrivileges(lvl),
              _buildGifts(lvl),
              _buildPrivilegesGrid(lvl),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('More SVIP privileges will be available in the future',
                    style: TextStyle(color: Colors.white38, fontSize: 11, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
              ),
            ],
          ),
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
                child: const Text('SVIP',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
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
      height: 35,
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
                        fontSize: 15,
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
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
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
                  decoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                      ).createShader(bounds),
                      child: Text('SVIP${lvl.level}',
                          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
                    ),
                    const SizedBox(height: 6),
                    Text('${lvl.unlockPoints} points(\$${lvl.unlockUsd}) to unlock SVIP${lvl.level + 1}',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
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
                    const Text('Settlement Date: 2027/01/27 01:00', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
                    const SizedBox(height: 4),
                    const Text('360,000 points(\$12) to keep level', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
                  ],
                ),
                ),
              ),
              // ---------- ব্যাজের জায়গা (asset পরে বসবে) ----------
              _FloatingBadgeWithCircle(
                asset: lvl.badgeAsset,
                level: lvl.level,
                size: 165,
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
              _ShimmerText('Exclusive Privileges'),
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
        color: Colors.transparent,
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
                color: Colors.transparent,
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
    return _BrightImage(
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
            child: Text('${lvl.level}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
          ),
        );
      },
    );
  }

  Widget _buildNameplate(SvipLevel lvl) {
    return _BrightImage(
      'assets/new_nameplate${lvl.level}.png',
      fit: BoxFit.contain,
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
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4A017).withOpacity(0.5), width: 1.2),
        boxShadow: [BoxShadow(color: const Color(0xFFD4A017).withOpacity(0.12), blurRadius: 8)],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: Image.asset(imageAsset, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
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
            _ShimmerText('SVIP Privileges'),
          ],
        ),
        const SizedBox(height: 6),
        Text('(${lvl.unlockedCount}/${_privileges.length})',
            style: const TextStyle(color: Colors.white54, fontSize: 10, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))])),
        const SizedBox(height: 10),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: 0.78,
          ),
          itemCount: _privileges.length,
          itemBuilder: (context, i) {
            final unlocked = i < lvl.unlockedCount;
            final p = _privileges[i];
            return AnimatedBuilder(
              animation: _shine,
              builder: (context, _) {
                final glow = unlocked ? (0.4 + 0.6 * _shine.value) : 0.0;
                final asset = 'assets/svip_priv/priv_${i + 1}.png';
                Widget img = ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(asset, fit: BoxFit.contain),
                );
                if (!unlocked) {
                  img = Opacity(
                    opacity: 0.45,
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.matrix(<double>[
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0.2126, 0.7152, 0.0722, 0, 0,
                        0, 0, 0, 1, 0,
                      ]),
                      child: img,
                    ),
                  );
                }
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: unlocked
                        ? [BoxShadow(color: const Color(0xFFD4A017).withOpacity(0.25 * glow), blurRadius: 8, spreadRadius: 1)]
                        : null,
                  ),
                  child: unlocked
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            img,
                            IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.black.withOpacity(0.28),
                                ),
                              ),
                            ),
                          ],
                        )
                      : img,
                );
              },
            );
          },
        ),
      ],
    );
  }
}




class _FloatingBadgeWithCircle extends StatefulWidget {
  final String asset;
  final int level;
  final double size;
  final double topPadding;
  const _FloatingBadgeWithCircle({required this.asset, required this.level, this.size = 170, this.topPadding = 75, super.key});

  @override
  State<_FloatingBadgeWithCircle> createState() => _FloatingBadgeWithCircleState();
}

class _FloatingBadgeWithCircleState extends State<_FloatingBadgeWithCircle> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liftHeight = widget.size * 0.40;
    return Padding(
      padding: EdgeInsets.only(top: widget.topPadding),
      child: SizedBox(
        width: widget.size + 60,
        height: widget.size + liftHeight + 10,
        child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          // 0→0.5: নিচ থেকে উপরে, 0.5→1: উপরে থেকে নিচে
          final double moveProgress;
          if (t < 0.65) {
            moveProgress = Curves.easeInOut.transform(t / 0.65);
          } else {
            moveProgress = 1.0 - Curves.easeInOut.transform((t - 0.65) / 0.35);
          }
          final dy = -liftHeight * moveProgress;

          final glow = (moveProgress < 0.15)
              ? (1.0 - moveProgress / 0.15)
              : 0.0;
          return Stack(
            alignment: Alignment.center,
            children: [
              // ব্যঞ্জ (উপরে-নিচে ওঠানামা, ডানে সরানো)
              Transform.translate(
                offset: Offset(30, dy + 30),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (child != null) child,
                  ],
                ),
              ),
            ],
          );
        },
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, badgeChild) {
            final tt = _controller.value;
            final double mp = tt < 0.65
                ? Curves.easeInOut.transform(tt / 0.65)
                : 1.0 - Curves.easeInOut.transform((tt - 0.65) / 0.35);
            final g = (mp < 0.15) ? (1.0 - mp / 0.15) : 0.0;
            if (g <= 0.01) return badgeChild!;
            final pr = 1.0 - g;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment(0, 1.0 - pr * 1.6),
                  end: Alignment(0, 1.6 - pr * 1.6),
                  colors: [
                    Colors.transparent,
                    Colors.white.withOpacity(0.75 * g),
                    Colors.white.withOpacity(0.9 * g),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.4, 0.6, 1.0],
                ).createShader(bounds);
              },
              child: badgeChild,
            );
          },
          child: _BrightImage(
          widget.asset,
          width: widget.size,
          height: widget.size,
          errorBuilder: (context, error, stack) {
            return CustomPaint(
              painter: _SvipBadgePainter(level: widget.level, t: _controller.value),
              child: const SizedBox.expand(),
            );
          },
        ),
        ),
      ),
    ),
    );
  }
}

class _BadgeCirclePainter extends CustomPainter {
  final double progress;
  _BadgeCirclePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // নিচের অংশ থেকে দুই পাশে উঠে উপরে মিলবে — মোট ~270° আর্ক
    // শুরু নিচ থেকে (90°), দুই পাশে (180° ও 0°) হয়ে উপরে (270°) মিলবে
    // progress 0→1: প্রথমে বাম পাশে উঠবে, তারপর ডান পাশে
    final totalAngle = 4.2; // ~240°
    final sweep = totalAngle * progress;

    // বাম পাশের আর্ক (নিচ থেকে উপরে বাম দিকে)
    final startAngle = 1.5 * 3.14159; // নিচ (90° → 270°)
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * 3.14159,
        colors: const [
          Color(0xFFFFF8DC),
          Color(0xFFFFD700),
          Color(0xFFFFF8DC),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    // দুই পাশে সমানভাবে আঁকা হবে
    final halfSweep = sweep / 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle - halfSweep,
      halfSweep,
      false,
      paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      halfSweep,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_BadgeCirclePainter oldDelegate) => oldDelegate.progress != progress;
}

class _BrightImage extends StatelessWidget {
  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ImageErrorWidgetBuilder? errorBuilder;
  const _BrightImage(this.asset, {this.width, this.height, this.fit = BoxFit.contain, this.errorBuilder, super.key});

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        1.25, 0, 0, 0, 20,
        0, 1.25, 0, 0, 20,
        0, 0, 1.25, 0, 20,
        0, 0, 0, 1, 0,
      ]),
      child: Image.asset(asset, width: width, height: height, fit: fit, errorBuilder: errorBuilder),
    );
  }
}

class _ShimmerText extends StatelessWidget {
  final String text;
  const _ShimmerText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final shine = context.findAncestorStateOfType<_SvipPageState>()?._shine;
    if (shine == null) {
      return Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold));
    }
    return AnimatedBuilder(
      animation: shine,
      builder: (context, child) {
        final t = shine.value;
        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(-1.5 + t * 3.0, 0),
            end: Alignment(-0.5 + t * 3.0, 0),
            colors: const [
              Color(0xFFFFD700),
              Color(0xFFFFF8DC),
              Color(0xFFFFF8DC),
              Color(0xFFFFD700),
            ],
            stops: const [0.0, 0.45, 0.55, 1.0],
          ).createShader(bounds),
          child: child,
        );
      },
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))],
        ),
      ),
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
        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, shadows: [const Shadow(color: Colors.black, blurRadius: 10, offset: Offset(0, 2))]),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _SvipBadgePainter old) => old.t != t || old.level != level;
}


class _WingShinePainter extends CustomPainter {
  final double sweep;
  _WingShinePainter({required this.sweep});

  @override
  void paint(Canvas canvas, Size size) {
    // Trigger point: bottom tip of shield/banner that touches the drum
    final hitPoint = Offset(size.width * 0.50, size.height * 0.93);

    // Wing-only bounds: exclude chest center and outside screen
    final leftWing = Rect.fromLTRB(
      size.width * 0.04,
      size.height * 0.16,
      size.width * 0.38,
      size.height * 0.58,
    );
    final rightWing = Rect.fromLTRB(
      size.width * 0.62,
      size.height * 0.16,
      size.width * 0.96,
      size.height * 0.58,
    );

    final gold = const Color(0xFFFFD700).withOpacity(0.9 * sweep);
    final bright = const Color(0xFFFFF8DC).withOpacity(0.95 * sweep);

    // Small golden flicker exactly at the drum-hit point
    final hitPaint = Paint()
      ..shader = RadialGradient(
        colors: [bright, gold, Colors.transparent],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: hitPoint, radius: size.width * 0.16));
    canvas.drawCircle(hitPoint, size.width * 0.16 * sweep, hitPaint);

    void drawWing(Rect wing, bool isLeft) {
      canvas.save();
      canvas.clipRect(wing);
      final progress = 1.0 - sweep;
      final from = Offset(isLeft ? wing.right : wing.left, wing.bottom);
      final to = Offset(isLeft ? wing.left : wing.right, wing.top);
      final current = Offset.lerp(from, to, progress.clamp(0.0, 1.0))!;

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomRight,
          end: Alignment.topLeft,
          colors: [bright, gold, Colors.transparent],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: current, radius: wing.longestSide * 0.6));

      canvas.drawCircle(current, wing.shortestSide * 0.35, paint);
      canvas.restore();
    }

    drawWing(leftWing, true);
    drawWing(rightWing, false);
  }

  @override
  bool shouldRepaint(covariant _WingShinePainter oldDelegate) =>
      oldDelegate.sweep != sweep;
}
