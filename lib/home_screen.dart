import 'popular_screen.dart';
import 'package:flutter/material.dart';
import 'orki_sm_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';
import 'local_service.dart';
import 'room_screen.dart'; // রুমের ভেতরের পেজ (পরের ধাপে বানাবো)

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  final _supabase = Supabase.instance.client;
  bool _isCreating = false;

  // নতুন রুম তৈরি করার ফাংশন
  Future<void> _createNewRoom() async {
    if (_isCreating) return;
    setState(() => _isCreating = true);

    try {
      final userId = await LocalService.getData('user_id');
      if (userId == null) throw Exception("User not logged in");

      // ৮ ডিজিটের ইউনিক রুম আইডি (নাম) জেনারেট করা
      int roomNumber = Random().nextInt(90000000) + 10000000;
      String roomName = roomNumber.toString();

      // সার্ভারে রুম তৈরি করা
      final response = await _supabase.from('rooms').insert({
        'name': roomName,
        'host_id': userId,
        'description': 'Welcome to join my party!',
        'is_active': true,
      }).select().single();

      // রুম তৈরি হয়ে গেলে সরাসরি রুমের ভেতরে ঢুকে যাবে
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoomScreen(
              roomId: response['id'],
              roomName: response['name'],
              isHost: true,
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('রুম তৈরি করতে সমস্যা: $e')));
    } finally {
      setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Row(
            children: [
              Text('Mine', style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(width: 15),
                InkWell(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PopularScreen()),
    );
  },
  child: Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
),
                SizedBox(width: 15),
                Text('Activity', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(width: 15),
                InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const OrkiSmPage()),
                          );
                        },
                        child: Text('Orki S/M', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
            ],
          ),
          actions: [
            IconButton(icon: const Icon(Icons.search, color: Colors.black87), onPressed: () {}),
            
          ],
        ),
        body: Column(
          children: [
            // Create New Room Button
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: GestureDetector(
                onTap: _createNewRoom,
                child: Container(
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF8A2BE2), Color(0xFF4A148C)]),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.4), blurRadius: 10, spreadRadius: 1)],
                  ),
                  child: Center(
                    child: _isCreating
                        ? const CircularProgressIndicator(color: Colors.black87)
                        : const Text(
                            '+ Create New Room',
                            style: TextStyle(color: Colors.black87, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
            ),

            // Tabs
            TabBar(onTap: (index) { setState(() { _selectedTab = index; }); },
              indicator: const BoxDecoration(color: Colors.transparent), indicatorWeight: 0,
              labelColor: Colors.purpleAccent,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(child: _shineText('Recently', isSelected: _selectedTab == 0)),
                Tab(child: _shineText('Follow', isSelected: _selectedTab == 1)),
                Tab(child: _shineText('Joined', isSelected: _selectedTab == 2)),
              ],
            ),

            // Tab Views (Lists)
            Expanded(
              child: TabBarView(
                children: [
                  _buildRoomList('recently'),
                  _buildRoomList('follow'),
                  _buildRoomList('joined'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // রুমের লিস্ট তৈরি করার ফাংশন
  Widget _buildRoomList(String type) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchRooms(type),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.amber));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No rooms found', style: TextStyle(color: Colors.grey)));
        }

        final rooms = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: rooms.length,
          itemBuilder: (context, index) {
            var room = rooms[index];
            return _buildRoomCard(room);
          },
        );
      },
    );
  }

  // সার্ভার থেকে ডেটা আনার ফাংশন (আপাতত ডেমো ডেটা, পরে সার্ভার থেকে আসবে)
  Future<List<Map<String, dynamic>>> _fetchRooms(String type) async {
    // আপাতত কিছু ডামি ডেটা দেখাচ্ছি, যাতে ডিজাইনটা বুঝতে পারো
    await Future.delayed(const Duration(seconds: 1)); // লোডিং এফেক্ট
    return [
      {
        'id': '1',
        'name': 'Chai Time Adda',
        'image': 'assets/icon_fruity.png', // ডেমো ছবি
        'description': 'Welcome to join my party!',
        'listeners': 1918,
        'is_locked': false,
      },
      {
        'id': '2',
        'name': 'Gaming Zone',
        'image': 'assets/icon_animals.png',
        'description': "Let's play games together",
        'listeners': 736,
        'is_locked': true,
      },
    ];
  }

  // রুমের কার্ড ডিজাইন (আপনার দেওয়া স্ক্রিনশটের মতো)
  Widget _buildRoomCard(Map<String, dynamic> room) {
    return GestureDetector(
      onTap: () {
        // রুমে ক্লিক করলে ভেতরে ঢুকবে
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoomScreen(
              roomId: room['id'],
              roomName: room['name'],
              isHost: false,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            // রুমের প্রোফাইল ছবি
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    room['image'],
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      width: 70, height: 70, color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.black87),
                    ),
                  ),
                ),
                if (room['is_locked'])
                  const Positioned(
                    bottom: 0,
                    right: 0,
                    child: Icon(Icons.lock, color: Colors.amber, size: 20),
                  )
              ],
            ),
            const SizedBox(width: 15),
            
            // রুমের তথ্য
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room['name'],
                    style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Text('🇧🇩 ', style: TextStyle(fontSize: 14)), // ডেমো ফ্ল্যাগ
                      const Icon(Icons.military_tech, color: Colors.amber, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          room['description'],
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // কতজন শুনছে
            Column(
              children: [
                const Icon(Icons.graphic_eq, color: Colors.greenAccent, size: 20),
                const SizedBox(height: 5),
                Text(
                  '${room['listeners']}',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(width: 10),
            const Icon(Icons.close, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _shineText(String text, {bool isSelected = false}) {
    if (!isSelected) {
      return Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey));
    }
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) {
        return const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF7B1FA2), Color(0xFFE040FB), Color(0xFF7B1FA2)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(bounds);
      },
      child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

}
// test
