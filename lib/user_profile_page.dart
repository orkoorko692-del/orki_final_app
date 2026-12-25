import 'package:flutter/material.dart';
import 'local_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfilePage extends StatefulWidget {
  final String? userId;
  const UserProfilePage({super.key, this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _resolveUserId();
  }


  Future<void> _resolveUserId() async {
    if (widget.userId != null && widget.userId!.isNotEmpty) {
      _effectiveUserId = widget.userId;
    } else {
      try {
        _effectiveUserId = await LocalService.getData('user_id');
      } catch (_) {}
    }
    if (_effectiveUserId != null && _effectiveUserId!.isNotEmpty) {
      _loadUserData();
    }
  }

  Future<void> _loadUserData() async {
    if (_effectiveUserId == null || _effectiveUserId!.isEmpty) return;
    try {
      final data = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', _effectiveUserId!)
          .maybeSingle();
      if (data != null && mounted) {
        setState(() {
          _loadedUserName = (data['name'] ?? '').toString();
          _loadedAvatarUrl = (data['avatar_url'] ?? '').toString();
          _loadedCountry = (data['country'] ?? '').toString();
          _loadedUserIdNumber = (data['user_id_number'] ?? '').toString();
          _loadedSvip = (data['svip_level'] ?? '').toString();
        });
      }
    } catch (e) {
      debugPrint('load user error: $e');
    }
  }

  String _loadedUserName = '';
  String _loadedAvatarUrl = '';
  String _loadedCountry = '';
  String _loadedUserIdNumber = '';
  String _loadedSvip = '';
  int _loadedJoinDays = -1;
  String? _effectiveUserId;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover + profile pic + badge + stats
              Stack(
                children: [
                  Container(
                    height: 220,
                    decoration: const BoxDecoration(
                      color: Colors.black12,
                      image: DecorationImage(
                        image: AssetImage('assets/me_icons/me_cover_up.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    bottom: 24,
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.orange,
                      backgroundImage: _loadedAvatarUrl.isNotEmpty && _loadedAvatarUrl.startsWith('http')
                        ? NetworkImage(_loadedAvatarUrl) as ImageProvider
                        : const AssetImage('assets/orki_login.png'),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      color: Colors.black26,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: const [
                          _StatItem(label: 'Fans'),
                          _StatItem(label: 'Follow'),
                          _StatItem(label: 'Visitors'),
                          _StatItem(label: 'Room'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Profile / Props / Plaza tabs
              Container(
                color: Colors.white,
                child: Row(
                  children: [
                    _buildTab('Profile', 0),
                    _buildTab('Props', 1),
                    _buildTab('Plaza', 2),
                  ],
                ),
              ),

              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                _loadedUserName.isEmpty ? 'User' : _loadedUserName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
                    const SizedBox(height: 6),
                    Text(
                'Join days: ${_loadedJoinDays >= 0 ? _loadedJoinDays : '—'}',
                style: const TextStyle(color: Colors.black54),
              ),
                    const SizedBox(height: 4),
                    Text(
                'ID: ${_loadedUserIdNumber.isEmpty ? '—' : _loadedUserIdNumber}',
                style: const TextStyle(color: Colors.black54),
              ),
                    const SizedBox(height: 16),

                    _sectionTitle('Nameplate', trailing: null),
                    const SizedBox(height: 8),
                    Container(
                      height: 44,
                      width: 180,
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text('—', style: TextStyle(color: Colors.black54)),
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Family', trailing: 'More'),
                    const SizedBox(height: 8),
                    Container(
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text('—', style: TextStyle(color: Colors.black54)),
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Game Level', trailing: 'More'),
                    const SizedBox(height: 8),
                    Container(
                      height: 70,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text('—', style: TextStyle(color: Colors.black54)),
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Relationship', trailing: null),
                    const SizedBox(height: 8),
                    Container(
                      height: 110,
                      decoration: BoxDecoration(
                        color: Colors.pink.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text('—', style: TextStyle(color: Colors.black54)),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(child: _closeFriendCard('Close Friend', filled: false)),
                        const SizedBox(width: 8),
                        Expanded(child: _closeFriendCard('Close Friend', filled: false)),
                        const SizedBox(width: 8),
                        Expanded(child: _closeFriendCard('Close Friend', filled: false)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Supporter', trailing: 'Ranking'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _supporterCard('TOP1', Colors.red)),
                        const SizedBox(width: 8),
                        Expanded(child: _supporterCard('TOP2', Colors.blue)),
                        const SizedBox(width: 8),
                        Expanded(child: _supporterCard('TOP3', Colors.orange)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _sectionTitle('Medal', trailing: 'Manage'),
                    const SizedBox(height: 8),
                    GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      children: List.generate(16, (_) => Container(
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.emoji_events_outlined, color: Colors.amber),
                      )),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final selected = _tabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? Colors.green : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.black87 : Colors.black45,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, {String? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        if (trailing != null)
          Text(trailing, style: const TextStyle(color: Colors.black45, fontSize: 13)),
      ],
    );
  }

  Widget _closeFriendCard(String title, {required bool filled}) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: Colors.lightBlue.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Close Friend', style: TextStyle(color: Colors.white, fontSize: 12)),
          const SizedBox(height: 10),
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white24,
            child: Icon(filled ? Icons.person : Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _supporterCard(String label, Color color) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: color.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(radius: 24, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  const _StatItem({required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('—', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
