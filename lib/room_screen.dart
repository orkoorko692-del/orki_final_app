import 'dart:ui';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lottie/lottie.dart';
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
  bool _isOnMic = false;

  
  void _showEmojiMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return DefaultTabController(
          length: 2,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.45,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.amber,
                  labelPadding: EdgeInsets.zero,
                  tabs: [
                    Tab(icon: Icon(Icons.emoji_emotions_outlined)),
                    Tab(icon: Icon(Icons.star_outline)),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Tab 1: Normal Emojis (1 to 27)
                      GridView.builder(
                        padding: const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 30),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 27,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              child: Lottie.asset(
                                'assets/emoji${index + 1}.json',
                                fit: BoxFit.contain,
                                // To make it static, we can use a static image or just the first frame
                                // But Lottie.asset doesn't have a pause feature easily without a controller.
                                // For now, let's just make it smaller.
                              ),
                            ),
                          );
                        },
                      ),
                      // Tab 2: Premium Emojis (premium1 to premium15)
                      GridView.builder(
                        padding: const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 30),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 15,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              child: Lottie.asset(
                                'assets/premium${index + 1}.json',
                                fit: BoxFit.contain,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

 

  // Party Tools এর মেনু ওপেন করার ফাংশন
  void _showPartyTools(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // ডার্ক থিম (ছবির মতো)
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: 
        // অপশন লিস্ট
        final List<Map<String, dynamic>> tools = [
          {'name': 'Broadcast', 'icon': Icons.campaign, 'color': Colors.blueAccent},
          {'name': 'Gathering', 'icon': Icons.flag, 'color': Colors.green},
          {'name': 'Wheel', 'icon': Icons.track_changes, 'color': Colors.purpleAccent},
          {'name': 'Mora', 'icon': Icons.back_hand, 'color': Colors.orange},
          {'name': 'Treasure', 'icon': Icons.card_giftcard, 'color': Colors.pinkAccent},
          {'name': 'Music', 'icon': Icons.music_note, 'color': Colors.amber},
          {'name': 'Room PK', 'icon': Icons.bolt, 'color': Colors.redAccent},
          {'name': 'PK', 'icon': Icons.flash_on, 'color': Colors.blue},
          {'name': 'Calculator', 'icon': Icons.calculate, 'color': Colors.amberAccent},
          {'name': 'Video', 'icon': Icons.play_circle_fill, 'color': Colors.lightBlue},
          {'name': 'Clean', 'icon': Icons.cleaning_services, 'color': Colors.orangeAccent},
        ];

        return Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Party Tools',
                style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.8,
                ),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  var tool = tools[index];
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 30),
                        decoration: BoxDecoration(
                          color: tool['color'].withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: tool['color'], width: 1.5),
                        ),
                        child: (tool['name'] == 'Broadcast') ? Image.asset('assets/broadcast.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Gathering') ? Image.asset('assets/gathering.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Wheel') ? Image.asset('assets/wheel.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Mora') ? Image.asset('assets/mora.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Treasure') ? Image.asset('assets/treasure.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Music') ? Image.asset('assets/music.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Room PK') ? Image.asset('assets/room_pk.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'PK') ? Image.asset('assets/pk.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Calculator') ? Image.asset('assets/calculator.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Video') ? Image.asset('assets/video.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Clean') ? Image.asset('assets/clean.png', width: 40, height: 40, fit: BoxFit.contain)
                : Icon(tool['icon'], color: tool['color'], size: 30),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        tool['name'],
                        style: const TextStyle(color: Colors.black, fontSize: 11),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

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
                          const Text('241', style: TextStyle(color: Colors.white, fontSize: 16)),
                          const SizedBox(width: 15),
                          CircleAvatar(
                            backgroundColor: Colors.black45,
                            radius: 18,
                            child: IconButton(
                              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
                              onPressed: () {},
                              padding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(width: 10),
                          CircleAvatar(
                            backgroundColor: Colors.black45,
                            radius: 18,
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Colors.white, size: 20),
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
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isOnMic = !_isOnMic; 
                        });
                      },
                      child: _buildSeat(
                        _isOnMic ? 'assets/icon_fruity.png' : null, 
                        'You', 
                        isActive: _isOnMic, 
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
                      Text('All', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(width: 20),
                      Text('Chat', style: TextStyle(color: Colors.grey, fontSize: 18)),
                      Spacer(),
                    ],
                  ),
                ),
                Container(
                  height: 100,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 30),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: Text(
                      'Welcome to Orki. Please respect each other and chat in a decent manner.',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // === নিচের অ্যাকশন বার ===
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5), 
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ১নং বাটন (Grid): এখানে ক্লিক করলে Party Tools ওপেন হবে
                      GestureDetector(
                        onTap: () => _showPartyTools(context),
                        child: Image.asset('assets/room_bottom_grid.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.grid_view, color: Colors.white, size: 40)),
                      ),
                      
                      // ২নং বাটন (Speaker)
                      Image.asset('assets/room_bottom_volume.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.volume_up, color: Colors.white, size: 40)),
                      
                      // ৩নং বাটন (Wand)
                      Image.asset('assets/room_bottom_wand.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.auto_fix_high, color: Colors.white, size: 40)),
                      
                      // ৪নং বাটন (Chat)
                      Image.asset('assets/room_bottom_chat.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.chat, color: Colors.white, size: 40)),
                      
                      // ৫নং বাটন (Emoji): মাইকে থাকলে দেখাবে
                      if (_isOnMic) 
                        GestureDetector(
                        onTap: () => _showEmojiMenu(context),
                        child: Image.asset('assets/room_bottom_emoji.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.emoji_emotions, color: Colors.white, size: 40)),
                      ),
                        
                      // ৬নং বাটন (Game)
                      Image.asset('assets/room_bottom_game.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.gamepad, color: Colors.white, size: 40)),
                      
                      // ৭নং বাটন (Gift): একটু বড়
                      Image.asset('assets/room_bottom_gift.png', width: 55, height: 55, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.card_giftcard, color: Colors.amber, size: 55)), 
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
              backgroundColor: isActive ? Colors.purpleAccent : Colors.black45,
              backgroundImage: imagePath != null ? AssetImage(imagePath) : null,
              child: imagePath == null 
                  ? const Icon(Icons.mic_off, color: Colors.white, size: 30) 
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
}
