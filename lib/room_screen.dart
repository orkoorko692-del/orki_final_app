import 'dart:ui';
import 'room_info_screen.dart';
import 'room_details_popup.dart';
import 'settings_screen.dart';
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
  @override
  void initState() {
    super.initState();
    _fetchMicCount();
  }

  Future<void> _fetchMicCount() async {
    try {
      final response = await Supabase.instance.client
          .from('rooms')
          .select('mic_count')
          .eq('id', widget.roomId)
          .single();
      if (response != null && response['mic_count'] != null) {
        setState(() {
          _micCount = response['mic_count'];
        });
      }
    } catch (e) {
      print('Error fetching mic count: $e');
    }
  }

  bool _isOnMic = false;
  int _micCount = 5; // Default to 5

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
                      GridView.builder(
                        padding: const EdgeInsets.all(15),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _micCount <= 5 ? 3 : (_micCount <= 8 ? 4 : 5),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 27,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Lottie.asset('assets/emoji${index + 1}.json'),
                          );
                        },
                      ),
                      GridView.builder(
                        padding: const EdgeInsets.all(15),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 15,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Lottie.asset('assets/premium${index + 1}.json'),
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

  void _showPartyTools(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black.withOpacity(0.6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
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
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.9,
                ),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  var tool = tools[index];
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(),
                        child: (tool['name'] == 'Broadcast') ? Image.asset('assets/broadcast.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Gathering') ? Image.asset('assets/gathering.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Wheel') ? Image.asset('assets/wheel.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Mora') ? Image.asset('assets/mora.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Treasure') ? Image.asset('assets/treasure.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Music') ? Image.asset('assets/music.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Room PK') ? Image.asset('assets/room_pk.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'PK') ? Image.asset('assets/pk.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Calculator') ? Image.asset('assets/calculator.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Video') ? Image.asset('assets/video.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : (tool['name'] == 'Clean') ? Image.asset('assets/clean.png', width: 50, height: 50, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(tool['icon'], color: tool['color'], size: 30))
                            : Icon(tool['icon'], color: tool['color'], size: 30),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tool['name'],
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, shadows: [Shadow(offset: Offset(1, 1), blurRadius: 3, color: Colors.black)]),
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

  void _showRoomMenu(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'RoomMenu',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Stack(
          children: [
            // ১. আয়নার মতো গ্লাস ইফেক্ট ও গাঢ় বেগুনি ব্যাকগ্রাউন্ড
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: Container(
                  color: const Color(0xFF2A1454).withOpacity(0.85), // গাঢ় বেগুনি
                ),
              ),
            ),
            
            // ২. বাটনগুলো একদম মাঝখানে এবং কাছাকাছি বসানো
            Material(
              color: Colors.transparent,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // বাটন দুটো কাছাকাছি রাখার জন্য
                  children: [
                    // Keep Button
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB39DDB).withOpacity(0.9), // হালকা বেগুনি গোল
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)
                              ]
                            ),
                            child: const Icon(Icons.call_received, color: Colors.white, size: 50),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Keep',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 50), // বাটন দুটোর মাঝের ফাঁকা জায়গা (কাছাকাছি)
                    
                    // Exit Button
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB39DDB).withOpacity(0.9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)
                              ]
                            ),
                            child: const Icon(Icons.power_settings_new, color: Colors.white, size: 50),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Exit',
                            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        );
      },
    );
  }

  Widget _buildMenuOption(IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        if (label == 'Setting') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Builder(
              builder: (context) {
                String imagePath = '';
                if (label == 'Theme') imagePath = 'assets/theme.png';
                else if (label == 'Decoration') imagePath = 'assets/decoration.png';
                else if (label == 'Setting') imagePath = 'assets/setting.png';
                else if (label == 'Share') imagePath = 'assets/share.png';
                else if (label == 'Keep') imagePath = 'assets/keep.png';
                else if (label == 'Exit') imagePath = 'assets/exit.png';

                if (imagePath.isNotEmpty) {
                  return Image.asset(imagePath, width: 60, height: 60, fit: BoxFit.contain, errorBuilder: (c,e,s)=>Icon(icon, color: Colors.white, size: 24));
                }
                return Icon(icon, color: Colors.white, size: 24);
              },
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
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
                          GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => const RoomDetailsPopup(),
                          );
                        },
                        child: const CircleAvatar(
                          radius: 22,
                          backgroundImage: AssetImage('assets/icon_fruity.png'),
                        ),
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
                              onPressed: () => _showRoomMenu(context),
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: Row(
                    children: const [
                      Text('All', style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold)),
                      SizedBox(width: 10),
                      Text('Chat', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      Spacer(),
                    ],
                  ),
                ),
                Container(
                  height: 180,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(15),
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

                // === নিচের অ্যাকশন বার (গ্লাস ইফেক্টসহ) ===
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ১নং বাটন (Grid)
                      _buildGlassIcon('assets/room_bottom_grid.png', 26, onTap: () => _showPartyTools(context)),

                      // ২নং বাটন (Speaker)
                      _buildGlassIcon('assets/room_bottom_volume.png', 26),

                      // ৩নং বাটন (Wand)
                      _buildGlassIcon('assets/room_bottom_wand.png', 26),

                      // ৪নং বাটন (Chat)
                      _buildGlassIcon('assets/room_bottom_chat.png', 26),

                      // ৫নং বাটন (Emoji): মাইকে থাকলে দেখাবে
                      if (_isOnMic)
                        _buildGlassIcon('assets/room_bottom_emoji.png', 26, onTap: () => _showEmojiMenu(context)),

                      // ৬নং বাটন (Game)
                      _buildGlassIcon('assets/room_bottom_game.png', 26),

                      // ৭নং বাটন (Gift): একটু বড়
                      _buildGlassIcon('assets/room_bottom_gift.png', 45),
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

  // গ্লাস ইফেক্টসহ আইকন তৈরির ফাংশন
  Widget _buildGlassIcon(String imagePath, double size, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size + 10,
        height: size + 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.15), // গ্লাসের মতো হালকা সাদা
          border: Border.all(
            color: Colors.white.withOpacity(0.3), // হালকা বর্ডার
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.all(5),
        child: Image.asset(
          imagePath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.image_not_supported, color: Colors.white, size: size);
          },
        ),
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
              width: 60, // সাইজ ছোট করা হলো (আগে ৮০ ছিল)
              height: 60, 
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? Colors.purpleAccent : Colors.amber,
                  width: 2 // বর্ডার পাতলা করা হলো
                ),
                boxShadow: [
                  BoxShadow(
                    color: isActive ? Colors.purpleAccent.withOpacity(0.5) : Colors.amber.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1
                  )
                ],
              ),
            ),
            CircleAvatar(
              radius: 26, // ভেতরের সাইজ ছোট করা হলো (আগে ৩৫ ছিল)
              backgroundColor: isActive ? Colors.purpleAccent : Colors.black45,
              backgroundImage: imagePath != null ? AssetImage(imagePath) : null,
              child: imagePath == null
                  ? const Icon(Icons.mic_none, color: Colors.white, size: 24) // সুন্দর আউটলাইন মাইক আইকন
                  : null,
            ),
            if (isHost)
              const Positioned(
                top: -8,
                child: Icon(Icons.military_tech, color: Colors.amber, size: 24),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.purpleAccent : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 11, // লেখার সাইজ ছোট করা হলো
          ),
        ),
      ],
    );
  }
}
