import 'package:flutter/material.dart';
import 'headwear_page.dart';
import 'user_profile_page.dart';
import 'wallet_page.dart';
import 'level_page.dart';
import 'svip_page.dart';
import 'cp_page.dart';
import 'invite_friends_page.dart';
import 'medal_page.dart';
import 'backpack_page.dart';
import 'settings_page.dart';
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
    final idNumber = userData?['user_id_number']?.toString() ?? '...';
    final shortId = idNumber;
    final avatarUrl = userData?['avatar_url'];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: const DecorationImage(
            image: AssetImage('assets/me_icons/me_cover_up.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // Top spacer for header area
                        const SizedBox(height: 40),

                        // Profile Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                      builder: (_) => UserProfilePage(
                        userId: Supabase.instance.client.auth.currentUser?.id,
                      ),
                    ),
                                  );
                                },
                                child: CircleAvatar(
                                radius: 34,
                                backgroundColor: Colors.orange,
                                backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                                child: avatarUrl == null
                                    ? const Icon(Icons.person, size: 34, color: Colors.white)
                                    : null,
                              ),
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
                                          style: const TextStyle(color: Colors.black54, fontSize: 13),
                                        ),
                                        const SizedBox(width: 6),
                                        const Icon(Icons.copy, size: 14, color: Colors.black54),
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
                                  if (result == true) _fetchUserData();
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Following / Fans / Visitors
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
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

                        // Menu list
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _buildMenuItem(Image.asset('assets/me_icons/me_wallet.png'), 'Wallet', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_level.png'), 'Level', trailing: _buildLevelBadge(), onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const LevelPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_svip.png'), 'SVIP', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SvipPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_aristocracy.png'), 'Aristocracy', onTap: () {
                                // TODO: navigate to Aristocracy page
                              }),
                              _buildMenuItem(Image.asset('assets/me_icons/me_cp.png'), 'CP', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const CpPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_invite_friends.png'), 'Invite Friends', trailing: _buildEarnCoins(), onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const InviteFriendsPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_medal.png'), 'Medal', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MedalPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_backpack.png'), 'Backpack', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const HeadwearPage()));
            }),
                              _buildDivider(),
                              _buildMenuItem(Image.asset('assets/me_icons/me_settings.png'), 'Settings', onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));
            }),
                            ],
                          ),
                        ),

                        const SizedBox(height: 12),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFEEEEEE));
  }

  Widget _buildMenuItem(Widget icon, String title, {Widget? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            SizedBox(width: 30, height: 30, child: FittedBox(fit: BoxFit.contain, child: icon)),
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
