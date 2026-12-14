import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_edit_screen.dart';
import 'local_service.dart';

class MeScreen extends StatefulWidget {
  const MeScreen({Key? key}) : super(key: key);

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final userId = await LocalService.getData('user_id');
    if (userId != null) {
      final data = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (mounted) {
        setState(() {
          userData = data;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = userData?['name'] ?? 'Loading...';
    final id = userData?['id']?.toString() ?? '...';
    final shortId = id.length >= 6 ? id.substring(0, 6) : id;
    final coins = userData?['coins'] ?? 0;
    final avatarUrl = userData?['avatar_url'];

    return Scaffold(
      backgroundColor: const Color(0xFFEAF7F7),
      body: SafeArea(
        child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
          child: Column(
            children: [
              // Top Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.orange,
                      backgroundImage: avatarUrl != null
                          ? NetworkImage(avatarUrl)
                          : null,
                      child: avatarUrl == null
                          ? const Icon(Icons.person, size: 32, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'ID: $shortId',
                                style: const TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.copy, size: 14, color: Colors.grey),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, color: Colors.black54, size: 18),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ProfileEditScreen()),
                        );
                        if (result == true) {
                          _fetchUserData();
                        }
                      },
                    ),
                  ],
                ),
              ),

              // Following / Fans / Visitors card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    _StatItem(count: '0', label: 'Following'),
                    _StatItem(count: '0', label: 'Fans'),
                    _StatItem(count: '0', label: 'Visitors'),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Menu list card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    _buildMenuItem(Icons.account_balance_wallet_outlined, 'Wallet', onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.bookmark_border, 'Level', trailing: _buildLevelBadge(), onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.diamond_outlined, 'SVIP', onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.favorite_border, 'CP', onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.open_in_new, 'Invite Friends', trailing: _buildEarnCoins(), onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.military_tech_outlined, 'Medal', onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.shopping_bag_outlined, 'Backpack', onTap: () {}),
                    _buildDivider(),
                    _buildMenuItem(Icons.settings_outlined, 'Settings', onTap: () {}),
                  ],
                ),
              ),

              const SizedBox(height: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE));
  }

  Widget _buildMenuItem(IconData icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: Colors.black87, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            if (trailing != null) trailing,
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF3D4A7A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Lv.1',
        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEarnCoins() {
    return const Row(
      children: [
        Icon(Icons.monetization_on, color: Colors.amber, size: 18),
        SizedBox(width: 4),
        Text('Earn Coins', style: TextStyle(color: Colors.black54, fontSize: 13)),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String count;
  final String label;
  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count, style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
