import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// তিনটা লেভেলের ধরন
enum LevelType { wealth, charm, active }

class LevelManager {
  // ---------------- পয়েন্ট যোগ (অটো লেভেল আপ) ----------------
  static Future<int> addPoints(LevelType type, int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'level_points_${type.name}';
    final current = prefs.getInt(key) ?? 0;
    final updated = current + amount;
    await prefs.setInt(key, updated);
    return updated;
  }

  /// মোট পয়েন্ট থেকে লেভেল বের করা (অটো)
  static int levelFromPoints(int points) {
    // প্রতিটা লেভেলে যত পয়েন্ট লাগে: 1000 * level^2 (ক্রমবর্ধমান)
    // Lv.1 → 0, Lv.2 → 1000, Lv.3 → 4000 ... (সহজ সূত্র)
    int level = 1;
    int required = 0;
    while (true) {
      final nextReq = required + 1000 * level * level;
      if (points >= nextReq) {
        level++;
        required = nextReq;
      } else {
        break;
      }
    }
    return level;
  }

  /// বর্তমান লেভেলের মোট প্রয়োজনীয় পয়েন্ট
  static int requiredForLevel(int level) {
    int total = 0;
    for (int i = 1; i < level; i++) {
      total += 1000 * i * i;
    }
    return total;
  }

  /// পরবর্তী লেভেলের জন্য মোট প্রয়োজনীয় পয়েন্ট
  static int requiredForNextLevel(int level) => requiredForLevel(level + 1);

  static Future<int> getPoints(LevelType type) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('level_points_${type.name}') ?? 0;
  }
}

class LevelPage extends StatefulWidget {
  const LevelPage({super.key});
  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage> with SingleTickerProviderStateMixin {
  late AnimationController _shine;
  LevelType _tab = LevelType.wealth;
  int _points = 0;

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _load();
  }

  Future<void> _load() async {
    final p = await LevelManager.getPoints(_tab);
    if (mounted) setState(() => _points = p);
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  void _switchTab(LevelType t) {
    setState(() => _tab = t);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final level = LevelManager.levelFromPoints(_points);
    final currentReq = LevelManager.requiredForLevel(level);
    final nextReq = LevelManager.requiredForNextLevel(level);
    final progress = nextReq == 0 ? 0.0 : (_points - currentReq) / (nextReq - currentReq);

    return Scaffold(
      backgroundColor: const Color(0xFF2A0B3E),
      body: SafeArea(
        child: Column(
          children: [
            // ---------- উপরে ৩ ট্যাব ----------
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _tabItem('Wealth', LevelType.wealth),
                        _tabItem('Charm', LevelType.charm),
                        _tabItem('Active', LevelType.active),
                      ],
                    ),
                  ),
                  const Icon(Icons.help_outline, color: Colors.white, size: 22),
                  const SizedBox(width: 6),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHero(level, currentReq, nextReq, progress),
                    _buildPrivileges(level),
                    _buildHowToUpdate(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem(String label, LevelType type) {
    final selected = _tab == type;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _switchTab(type),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: selected ? Colors.white : Colors.white60,
                  fontSize: 16,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
          const SizedBox(height: 4),
          Container(
            width: 30,
            height: 3,
            decoration: BoxDecoration(
              color: selected ? Colors.amber : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(int level, int currentReq, int nextReq, double progress) {
    final Color badgeColor = _tab == LevelType.wealth
        ? Colors.amber
        : _tab == LevelType.charm
            ? Colors.pinkAccent
            : Colors.cyanAccent;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _tab == LevelType.wealth
                ? const Color(0xFF5D4037).withOpacity(0.6)
                : _tab == LevelType.charm
                    ? const Color(0xFF7B1FA2).withOpacity(0.6)
                    : const Color(0xFF1A237E).withOpacity(0.6),
            const Color(0xFF2A0B3E),
          ],
        ),
      ),
      child: Column(
        children: [
          // অ্যাভাটার + LV ব্যাজ
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Colors.black26,
                child: Icon(Icons.person, color: Colors.white70, size: 48),
              ),
              Positioned(
                bottom: -12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.amber, badgeColor]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('LV.$level',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          // ছোট ব্যাজ (👑 / 💗 / ⭐ + সংখ্যা)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: badgeColor.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _tab == LevelType.wealth
                      ? Icons.emoji_events
                      : _tab == LevelType.charm
                          ? Icons.favorite
                          : Icons.star,
                  color: badgeColor,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Text('$level', style: TextStyle(color: badgeColor, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // প্রোগ্রেস
          Row(
            children: [
              Text('Lv.$level', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('Lv.${level + 1}', style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
            ),
          ),
          const SizedBox(height: 6),
          Text('To upgrade : $_points/$nextReq',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildPrivileges(int level) {
    final items = _tab == LevelType.wealth
        ? [
            _Priv('Level icon', Icons.verified, 0),
            _Priv('World treasure', Icons.inventory, 5),
            _Priv('Party game', Icons.sports_esports, 5),
            _Priv('Send picture', Icons.image, 7),
            _Priv('Broadcast', Icons.campaign, 10),
          ]
        : _tab == LevelType.charm
            ? [
                _Priv('Level icon', Icons.verified, 0),
                _Priv('Send picture', Icons.image, 7),
                _Priv('Broadcast', Icons.campaign, 10),
              ]
            : [
                _Priv('Invite friends', Icons.group_add, 5),
                _Priv('Send picture', Icons.image, 7),
                _Priv('Broadcast', Icons.campaign, 10),
              ];

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          padding: const EdgeInsets.symmetric(vertical: 12),
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF1E0B2B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: const Center(
            child: Text('Level privilege',
                style: TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xFF3A1F52),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.85,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              final unlocked = level >= item.lv;
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF4A2B66),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: unlocked ? Colors.amber.withOpacity(0.3) : Colors.white12,
                      ),
                      child: Icon(item.icon, color: unlocked ? Colors.amber : Colors.white38, size: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(item.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: unlocked ? Colors.white : Colors.white54, fontSize: 10)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(unlocked ? 0.3 : 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('LV ${item.lv}',
                          style: TextStyle(
                              color: unlocked ? Colors.amber : Colors.white38,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHowToUpdate() {
    final lines = _tab == LevelType.wealth
        ? ['Send 1 gold gift = 1 Points']
        : _tab == LevelType.charm
            ? ['Receive 1 gold gift = 1 Points']
            : [
                '1 minute in room = 1 Points',
                '1 minute on mic = 1 Points',
                'Sign in = 5 Points',
                'Up to 500 Points per day',
              ];
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.symmetric(vertical: 12),
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF1E0B2B),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: const Center(
            child: Text('How to update',
                style: TextStyle(color: Colors.amber, fontSize: 15, fontWeight: FontWeight.bold)),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: const BoxDecoration(
            color: Color(0xFF3A1F52),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
          ),
          child: Column(
            children: lines
                .map((l) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(l, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _Priv {
  final String name;
  final IconData icon;
  final int lv;
  _Priv(this.name, this.icon, this.lv);
}
