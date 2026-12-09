import 'package:flutter/material.dart';

class RoomScreen extends StatefulWidget {
  final String roomId;
  final String roomName;
  final bool isHost;

  const RoomScreen({Key? key, required this.roomId, required this.roomName, required this.isHost}) : super(key: key);

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  // ইউজার মাইকে বসেছে কিনা তা ট্র্যাক করার ভেরিয়েবল
  bool _isOnMic = false; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ১. ব্যাকগ্রাউন্ড ইমেজ
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/login_bg.png'), 
                fit: BoxFit.cover,
              ),
            ),
          ),
          // কালো ওভারলে
          Container(color: Colors.black.withOpacity(0.6)),

          // ২. মূল কন্টেন্ট
          SafeArea(
            child: Column(
              children: [
                // === টপ বার ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundImage: AssetImage('assets/icon_fruity.png'),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('~ZODIAC~', style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('ID: ${widget.roomName}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.people, color: Colors.greenAccent, size: 20),
                          const SizedBox(width: 5),
                          const Text('241', style: TextStyle(color: Colors.black87, fontSize: 16)),
                          const SizedBox(width: 15),
                          CircleAvatar(
                            backgroundColor: Colors.white12,
                            radius: 18,
                            child: IconButton(
                              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black87, size: 20),
                              onPressed: () {},
                              padding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(width: 10),
                          CircleAvatar(
                            backgroundColor: Colors.white12,
                            radius: 18,
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Colors.black87, size: 20),
                              onPressed: () => Navigator.pop(context),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // === মাইক সিট এরিয়া ===
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSeat('assets/icon_animals.png', 'Seat 1', isHost: true),
                    // "You" সিটটি ক্লিকেবল, ক্লিক করলে মাইকে বসবে/উঠবে
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isOnMic = !_isOnMic; // টগল করা হচ্ছে
                        });
                      },
                      child: _buildSeat(
                        _isOnMic ? 'assets/icon_fruity.png' : null, // মাইকে বসলে ছবি আসবে
                        'You', 
                        isActive: _isOnMic, // মাইকে থাকলে পার্পল বর্ডার হবে
                      ),
                    ),
                    _buildSeat('assets/icon_candy.png', 'Seat 3'),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSeat('assets/icon_diamond.png', 'Seat 4'),
                    _buildSeat('assets/icon_fruity.png', 'Seat 5'),
                  ],
                ),

                const Spacer(),

                // === চ্যাট এরিয়া ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: const [
                      Text('All', style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(width: 20),
                      Text('Chat', style: TextStyle(color: Colors.grey, fontSize: 18)),
                      Spacer(),
                    ],
                  ),
                ),
                Container(
                  height: 100,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: Text(
                      'Welcome to Orki. Please respect each other and chat in a decent manner.',
                      style: TextStyle(color: Colors.black54, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // === নিচের অ্যাকশন বার ===
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildActionIcon('assets/room_bottom_grid.png', 40),
                      _buildActionIcon('assets/room_bottom_volume.png', 40),
                      _buildActionIcon('assets/room_bottom_wand.png', 40),
                      _buildActionIcon('assets/room_bottom_chat.png', 40),
                      
                      // শুধুমাত্র মাইকে বসলে ইমোজি বাটনটি দেখাবে
                      if (_isOnMic) 
                        _buildActionIcon('assets/room_bottom_emoji.png', 40),
                        
                      _buildActionIcon('assets/room_bottom_game.png', 40),
                      _buildActionIcon('assets/room_bottom_gift.png', 60), // গিফট বাটন বড়
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // সিট তৈরির হেল্পার উইজেট
  Widget _buildSeat(String? imagePath, String label, {bool isHost = false, bool isActive = false}) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? Colors.purpleAccent : Colors.amber, 
                  width: 3
                ),
                boxShadow: [
                  BoxShadow(
                    color: isActive ? Colors.purpleAccent.withOpacity(0.5) : Colors.amber.withOpacity(0.3), 
                    blurRadius: 10, 
                    spreadRadius: 2
                  )
                ],
              ),
            ),
            CircleAvatar(
              radius: 35,
              backgroundColor: isActive ? Colors.purpleAccent : Colors.black12,
              backgroundImage: imagePath != null ? AssetImage(imagePath) : null,
              child: imagePath == null 
                  ? const Icon(Icons.mic_off, color: Colors.black87, size: 30) 
                  : null,
            ),
            if (isHost)
              const Positioned(
                top: -10,
                child: Icon(Icons.military_tech, color: Colors.amber, size: 30),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.purpleAccent : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // নিচের বাটন তৈরির হেল্পার উইজেট
  Widget _buildActionIcon(String imagePath, double size) {
    return GestureDetector(
      onTap: () {},
      child: Image.asset(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(Icons.image_not_supported, color: Colors.grey, size: size);
        },
      ),
    );
  }
}
