import 'package:flutter/material.dart';

class RoomInfoScreen extends StatelessWidget {
  const RoomInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Header: Avatar, Stats, Refresh
            Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: const DecorationImage(
                      image: AssetImage('assets/room_icon.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.person, color: Colors.grey, size: 30),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text('Member: 89', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                          const SizedBox(width: 10),
                          Text('|', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                          const SizedBox(width: 10),
                          Text('Follower: 40', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.refresh, color: Colors.white, size: 24),
              ],
            ),
            const SizedBox(height: 20),

            // Tabs (Profile, Member, Activity)
            Row(
              children: [
                const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(width: 20),
                Text('Member', style: TextStyle(color: Colors.grey[500], fontSize: 18)),
                const SizedBox(width: 20),
                Text('Activity', style: TextStyle(color: Colors.grey[500], fontSize: 18)),
              ],
            ),
            const Divider(color: Colors.grey, height: 20, thickness: 1),

            // Announcement
            _buildSectionHeader('Announcement'),
            const Text('Welcome to join my party!', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 20),

            // Country
            _buildSectionHeader('Country'),
            const Text('Bangladesh', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 20),

            // Level
            _buildSectionHeader('Level'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('LV 21', style: TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    const Text('Rules', style: TextStyle(color: Colors.white70, fontSize: 14)),
                    Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 12),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 5),
            LinearProgressIndicator(value: 0.8, backgroundColor: Colors.grey[800], valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent)),
            const SizedBox(height: 5),
            Text('To upgrade : 18773554/20000000', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
            const SizedBox(height: 20),

            // Room Activity & Support
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Room Activity', style: TextStyle(color: Colors.white, fontSize: 16)),
                Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Room Support', style: TextStyle(color: Colors.white, fontSize: 16)),
                Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
              ],
            ),
            const SizedBox(height: 20),

            // Room Medal
            _buildSectionHeader('Room Medal'),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 8,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Image.asset('assets/room_bottom_gift.png', width: 40, height: 40), // Placeholder
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Bottom Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () {},
                    icon: const Icon(Icons.rocket_launch, color: Colors.white),
                    label: const Text('Top', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlue, padding: const EdgeInsets.symmetric(vertical: 12)),
                    onPressed: () {},
                    icon: const Icon(Icons.settings, color: Colors.white),
                    label: const Text('Setting', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(width: 4, height: 16, color: Colors.greenAccent),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
