import 'package:flutter/material.dart';

class RoomInfoScreen extends StatelessWidget {
  final String? roomName;
  final String? coverImage;
  final String? announcement;
  final String? country;
  const RoomInfoScreen({Key? key, this.roomName, this.coverImage, this.announcement, this.country}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0033),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A0033), Color(0xFF2A0845), Color(0xFF1A0033)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // === AppBar ===
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                    ),
                    const Spacer(),
                    const Text('Room Info',
                        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const SizedBox(width: 20),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // === Profile Header Card ===
                      _glassCard(
                        child: Row(
                          children: [
                            Container(
                              width: 70, height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE040FB), width: 2),
                                boxShadow: [
                                  BoxShadow(color: const Color(0xFFE040FB).withOpacity(0.4), blurRadius: 12, spreadRadius: 1),
                                ],
                                image: const DecorationImage(
                                  image: AssetImage('assets/room_icon.png'),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Room Owner',
                                      style: TextStyle(color: Color(0xFFE040FB), fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      _statChip('Member', '—'),
                                      const SizedBox(width: 8),
                                      _statChip('Follower', '—'),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const Text('ID: —',
                                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                                ],
                              ),
                            ),
                            const Icon(Icons.refresh, color: Colors.white38, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // === Announcement Card ===
                      _sectionCard(
                        icon: Icons.campaign,
                        title: 'Announcement',
                        child: const Text('—',
                            style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ),
                      const SizedBox(height: 14),

                      // === Country Card ===
                      _sectionCard(
                        icon: Icons.location_on,
                        title: 'Country',
                        child: const Text('—',
                            style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ),
                      const SizedBox(height: 14),

                      // === Level Card ===
                      _glassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 3, height: 16,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE040FB),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('Level',
                                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                                const Spacer(),
                                const Text('Rules >',
                                    style: TextStyle(color: Colors.white38, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Text('LV —',
                                style: TextStyle(color: Color(0xFFE040FB), fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Stack(
                                children: [
                                  Container(
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: 0.0,
                                    child: Container(
                                      height: 6,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('To upgrade : — / —',
                                style: TextStyle(color: Colors.white38, fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // === Room Medal Card ===
                      _glassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 3, height: 16,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE040FB),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('Room Medal',
                                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Empty state — medals earned through events will appear here
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    width: 70, height: 70,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.05),
                                      border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.3), width: 1.5),
                                    ),
                                    child: const Icon(Icons.emoji_events, color: Colors.white24, size: 34),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text('No medals yet',
                                      style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  const Text('Win medals by joining events',
                                      style: TextStyle(color: Colors.white38, fontSize: 12)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // === Bottom Buttons ===
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFFE040FB).withOpacity(0.35), blurRadius: 12, spreadRadius: 1),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.rocket_launch, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Top', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white.withOpacity(0.08),
                      border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.5), width: 1.2),
                    ),
                    alignment: Alignment.center,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.settings, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionCard({required IconData icon, required String title, required Widget child}) {
    return _glassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFFE040FB), size: 16),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _statChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF4A148C).withOpacity(0.4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.3), width: 0.8),
      ),
      child: Text('$label: $value',
          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
