import 'package:flutter/material.dart';

class PopularScreen extends StatelessWidget {
  const PopularScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1, // Popular is index 1
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Image.asset('assets/nav_home.png', width: 30, height: 30), label: 'Home'),
          BottomNavigationBarItem(icon: Image.asset('assets/nav_game.png', width: 30, height: 30), label: 'Popular'),
          BottomNavigationBarItem(icon: Image.asset('assets/nav_game.png', width: 30, height: 30), label: 'Game'),
          BottomNavigationBarItem(icon: Image.asset('assets/nav_message.png', width: 30, height: 30), label: 'Message'),
          BottomNavigationBarItem(icon: Image.asset('assets/nav_me.png', width: 30, height: 30), label: 'Me'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context); // Go back to main screen
          }
        },
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Popular',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Country Section
            Container(
              margin: const EdgeInsets.all(10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6A0DAD), Color(0xFF8A2BE2)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(Icons.public, color: Colors.white, size: 30),
                  const SizedBox(width: 15),
                  const Text('Country', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const Text('More', style: TextStyle(color: Colors.white, fontSize: 16)),
                  const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
                ],
              ),
            ),

            // Country Flags
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildCountryChip('Turkey', '🇹🇷'),
                  _buildCountryChip('Azerbaijan', '🇦🇿'),
                  _buildCountryChip('KSA', '🇸🇦'),
                  _buildCountryChip('India', '🇮🇳'),
                  _buildCountryChip('Pakistan', '🇵🇰'),
                  _buildCountryChip('Bangladesh', '🇧🇩'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Room List (Dummy Data)
            _buildRoomItem('ZERO WORLD', '🇧🇩', '10526', 'ছোট লোক থেকে সাবধান 😂'),
            _buildRoomItem('উপসংহার COINS AGENCY 🪄', '🇧🇩', '7477', 'অনুমতি ছাড়া প্রবেশ নিষেধ 👮‍♂️...'),
            _buildRoomItem('Golden Heart', '🇧🇩', '6286', 'Never Complain Never Explain Stay Silent'),
            _buildRoomItem('freak house 👦', '🇧🇩', '3551', 'welcome to the freak house 🥺 be savage be a f...'),
            _buildRoomItem('Anonddo Dhara', '🇧🇩', '5135', 'যে পথ ভুলে গেছে ভুলি সে পথ আমি কেন মন হারালা...'),
          ],
        ),
      ),
    );
  }

  Widget _buildCountryChip(String name, String flag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(flag, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Text(name, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildRoomItem(String title, String flag, String count, String subtitle) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber, width: 2),
            ),
            child: const Center(child: Text('ZERO', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(flag, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 5),
                    const Icon(Icons.military_tech, color: Colors.amber, size: 16),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                      child: const Text('VIP', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.graphic_eq, color: Colors.green, size: 16),
                  const SizedBox(width: 4),
                  Text(count, style: const TextStyle(color: Colors.green, fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
