import 'package:flutter/material.dart';
import 'settings_screen.dart';

class RoomInfoScreen extends StatefulWidget {
  final String? roomId;
  final String? roomName;
  final String? coverImage;
  final String? announcement;
  final String? country;
  const RoomInfoScreen({Key? key, this.roomId, this.roomName, this.coverImage, this.announcement, this.country}) : super(key: key);

  @override
  State<RoomInfoScreen> createState() => _RoomInfoScreenState();
}

class _RoomInfoScreenState extends State<RoomInfoScreen> {
  int _tab = 0;

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          roomId: widget.roomId,
          initialRoomName: widget.roomName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: const Color(0xFF2A2438),
                              image: (widget.coverImage != null && widget.coverImage!.startsWith('http'))
                                  ? DecorationImage(image: NetworkImage(widget.coverImage!), fit: BoxFit.cover)
                                  : null,
                            ),
                            child: !(widget.coverImage != null && widget.coverImage!.startsWith('http'))
                                ? const Icon(Icons.image, color: Colors.white24, size: 24)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.roomName ?? '—',
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                const Row(
                                  children: [
                                    Text('Member: —', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                    SizedBox(width: 8),
                                    Text('|', style: TextStyle(color: Colors.white24, fontSize: 12)),
                                    SizedBox(width: 8),
                                    Text('Follower: —', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.refresh, color: Colors.white54, size: 20),
                        ],
                      ),
                    ),

                    // Tabs
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        children: [
                          _tabItem('Profile', 0),
                          const SizedBox(width: 22),
                          _tabItem('Member', 1),
                          const SizedBox(width: 22),
                          _tabItem('Activity', 2),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Announcement
                    _sectionHeader('Announcement'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(27, 4, 16, 0),
                      child: Text(
                        (widget.announcement != null && widget.announcement!.isNotEmpty) ? widget.announcement! : '—',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Country
                    _sectionHeader('Country'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(27, 4, 16, 0),
                      child: Text(
                        (widget.country != null && widget.country!.isNotEmpty) ? widget.country! : '—',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Level
                    _sectionHeader('Level'),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Row(
                        children: [
                          Text('LV —', style: TextStyle(color: Color(0xFFE040FB), fontSize: 17, fontWeight: FontWeight.bold)),
                          Spacer(),
                          Text('Rules >', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Stack(
                          children: [
                            Container(height: 6, color: Colors.white.withOpacity(0.08)),
                            FractionallySizedBox(
                              widthFactor: 0.0,
                              child: Container(height: 6, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]))),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Text('To upgrade : — / —', style: TextStyle(color: Colors.white38, fontSize: 11)),
                    ),
                    const SizedBox(height: 16),

                    // 5 option lines
                    _option('Room Rewards', '0'),
                    _option('Room Support', ''),
                    _option('Room Certification', ''),
                    _option('Room Activity', ''),
                    _option('Apply for Banner', ''),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.rocket_launch, color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text('Top', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _openSettings,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: const Color(0xFF4A148C),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.settings, color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text('Setting', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem(String title, int idx) {
    final selected = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Text(title, style: TextStyle(color: selected ? Colors.white : Colors.white38, fontSize: 15, fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          Container(width: 3, height: 14, color: const Color(0xFFE040FB)),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _option(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14))),
          if (value.isNotEmpty) Text(value, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
        ],
      ),
    );
  }
}
