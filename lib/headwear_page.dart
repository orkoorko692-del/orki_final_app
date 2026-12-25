import 'package:flutter/material.dart';
import 'role_frame_widget.dart';

class HeadwearPage extends StatefulWidget {
  const HeadwearPage({super.key});
  @override
  State<HeadwearPage> createState() => _HeadwearPageState();
}

class _HeadwearPageState extends State<HeadwearPage> {
  int _selectedTab = 0;
  String? _selectedRoleKey;

  // রেফারেন্সের মতো দাম (আপনার অ্যাপের কয়েন সিস্টেম অনুযায়ী)
  static const Map<String, int> _prices = {
    'admin': 288888,
    'super_admin': 288888,
    'super_admin_red': 199999,
    'official': 111111,
    'agency': 255555,
    'bd_admin': 199999,
    'manager': 222222,
    'host': 111111,
    'seller': 38888,
    'cs': 55555,
  };

  static const Color _green = Color(0xFF3DDC84);
  static const Color _gold = Color(0xFFD4AF37);

  @override
  Widget build(BuildContext context) {
    final roles = kRoleFrameStyles.keys.toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Column(
          children: [
            // === উপরের গ্রেডিয়েন্ট হেডার + ট্যাব ===
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2ECC71), Color(0xFFA8E063), Color(0xFFE6C86E)],
                ),
              ),
              child: Column(
                children: [
                  // টপ বার: Back + Tab নামগুলো
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _tabItem('Headwear', 0),
                                _tabItem('Mounts', 1),
                                _tabItem('Bubbles', 2),
                                _tabItem('Floating', 3),
                              ],
                            ),
                          ),
                        ),
                        const Icon(Icons.help_outline, color: Colors.white, size: 22),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                  // প্রোফাইল প্রিভিউ (My ব্যাজসহ)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: Colors.brown.shade300,
                          child: const Icon(Icons.person, color: Colors.white, size: 42),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(
                            color: _green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, color: Colors.white, size: 12),
                              SizedBox(width: 3),
                              Text('My', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // === কার্ড গ্রিড ===
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: roles.length,
                itemBuilder: (_, i) {
                  final roleKey = roles[i];
                  final price = _prices[roleKey] ?? 111111;
                  final selected = _selectedRoleKey == roleKey;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedRoleKey = roleKey);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${kRoleFrameStyles[roleKey]!.label} selected (demo)'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? _gold : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // উপরে বামে প্লে আইকন
                          Padding(
                            padding: const EdgeInsets.all(6),
                            child: Row(
                              children: [
                                Container(
                                  width: 24, height: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD9D9D9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 14),
                                ),
                              ],
                            ),
                          ),
                          // মাঝে অ্যানিমেটেড ফ্রেম
                          Expanded(
                            child: Center(
                              child: RoleFrameAvatar(
                                roleKey: roleKey,
                                size: 82,
                                showLabel: false,
                              ),
                            ),
                          ),
                          // নিচে কয়েন + দাম
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 16, height: 16,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF5C542),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.monetization_on, color: Colors.orange, size: 14),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$price',
                                  style: const TextStyle(
                                    color: Color(0xFFD4AF37),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
          ],
        ),
      ),
    );
  }

  Widget _tabItem(String label, int idx) {
    final sel = _selectedTab == idx;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = idx),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          label,
          style: TextStyle(
            color: sel ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: sel ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
