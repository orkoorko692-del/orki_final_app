import 'package:flutter/material.dart';

void main() {
  runApp(const OrkiApp());
}

class OrkiApp extends StatelessWidget {
  const OrkiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Orki Voice Party',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F091A),
        primaryColor: const Color(0xFF6A0DAD),
      ),
      home: const LoginScreen(),
    );
  }
}

// ---------------- 1. LOGIN SCREEN ----------------
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/bg.jpg', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.6), Colors.black.withOpacity(0.95)],
                  stops: const [0.5, 0.7, 1.0],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildLoginButton(
                    context: context,
                    icon: Icons.g_mobiledata,
                    text: 'Sign in with Google',
                    color: Colors.white,
                    textColor: Colors.black87,
                  ),
                  const SizedBox(height: 15),
                  _buildLoginButton(
                    context: context,
                    icon: Icons.phone_android,
                    text: 'Sign in with Phone',
                    color: const Color(0xFF6A0DAD),
                    textColor: Colors.white,
                  ),
                  const SizedBox(height: 15),
                  _buildLoginButton(
                    context: context,
                    icon: Icons.facebook,
                    text: 'Sign in with Facebook',
                    color: const Color(0xFF0078FF),
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton({required BuildContext context, required IconData icon, required String text, required Color color, required Color textColor}) {
    return GestureDetector(
      onTap: () {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainScreen()));
      },
      child: Container(
        width: double.infinity,
        height: 55,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Icon(icon, color: textColor, size: 30),
              Expanded(
                child: Center(
                  child: Text(text, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w500)),
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.7), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- 2. MAIN SCREEN WITH BOTTOM NAVIGATION ----------------
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const HomeTab(),
    const GameTab(),
    const MessageTab(),
    const MeTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1E1B4B),
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.gamepad), label: 'Game'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Message'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
      ),
    );
  }
}

// ---------------- 3. HOME TAB (No dummy rooms) ----------------
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  List<Map<String, String>> createdRooms = [];

  void _showCreateRoomDialog() {
    TextEditingController roomNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1B4B),
          title: const Text('Create New Room', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: roomNameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Enter Room Name',
              hintStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.purpleAccent)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (roomNameController.text.isNotEmpty) {
                  setState(() {
                    createdRooms.add({
                      'name': roomNameController.text,
                      'id': DateTime.now().millisecondsSinceEpoch.toString().substring(7),
                    });
                  });
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F091A),
        title: const Text('Orki Party', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.purpleAccent, size: 30),
            onPressed: _showCreateRoomDialog,
          ),
        ],
      ),
      body: createdRooms.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chair_alt, size: 100, color: Colors.purpleAccent.withOpacity(0.5)),
                  const SizedBox(height: 20),
                  const Text('No rooms available', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Text('Click the + icon to create one!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: createdRooms.length,
              itemBuilder: (context, index) {
                final room = createdRooms[index];
                return Card(
                  color: const Color(0xFF1E1B4B),
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(15),
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        image: const DecorationImage(image: AssetImage('assets/bg.jpg'), fit: BoxFit.cover),
                      ),
                    ),
                    title: Text(room['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('Room ID: ${room['id']}\n0 Users', style: const TextStyle(color: Colors.grey)),
                    trailing: const Icon(Icons.mic, color: Colors.purpleAccent),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => VoiceRoomScreen(roomName: room['name']!, roomId: room['id']!)),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

// ---------------- 4. GAME TAB ----------------
class GameTab extends StatelessWidget {
  const GameTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F091A),
        title: const Text('Games', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        children: [
          _buildGameCard('Ludo', Icons.casino, Colors.green),
          _buildGameCard('Uno', Icons.style, Colors.red),
          _buildGameCard('Dart', Icons.gps_fixed, Colors.blue),
          _buildGameCard('Billiard', Icons.sports_bar, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildGameCard(String title, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: color),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ---------------- 5. MESSAGE TAB ----------------
class MessageTab extends StatelessWidget {
  const MessageTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F091A),
        title: const Text('Messages', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        children: [
          _buildMessageTile(Icons.notifications, 'System Notifications', 'Welcome to Orki!', Colors.purpleAccent),
          _buildMessageTile(Icons.message, 'Interactive Messages', 'No notification yet', Colors.pink),
          _buildMessageTile(Icons.star, 'Activity Notifications', 'No notification yet', Colors.amber),
        ],
      ),
    );
  }

  Widget _buildMessageTile(IconData icon, String title, String subtitle, Color iconColor) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withOpacity(0.2),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
      trailing: const Text('Just now', style: TextStyle(color: Colors.grey, fontSize: 12)),
    );
  }
}

// ---------------- 6. ME TAB (Profile) ----------------
class MeTab extends StatelessWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F091A),
        title: const Text('Me', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0xFF1E1B4B),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.purpleAccent,
                    child: Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Orki User', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text('ID: 71523407', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
                    ],
                  )
                ],
              ),
            ),
            
            // Stats Row
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1B4B),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStat('0', 'Following'),
                  _buildStat('0', 'Fans'),
                  _buildStat('0', 'Visitors'),
                ],
              ),
            ),

            // Menu List
            _buildMenuTile(Icons.account_balance_wallet, 'Wallet'),
            _buildMenuTile(Icons.diamond, 'SVIP'),
            _buildMenuTile(Icons.favorite, 'CP (Couple)'),
            _buildMenuTile(Icons.card_giftcard, 'Invite Friends', trailingText: 'Earn Coins'),
            _buildMenuTile(Icons.settings, 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildMenuTile(IconData icon, String title, {String? trailingText}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.purpleAccent),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailingText != null) Text(trailingText, style: const TextStyle(color: Colors.amber, fontSize: 12)),
            const SizedBox(width: 5),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
        onTap: () {},
      ),
    );
  }
}

// ---------------- 7. VOICE ROOM SCREEN ----------------
class VoiceRoomScreen extends StatefulWidget {
  final String roomName;
  final String roomId;

  const VoiceRoomScreen({super.key, required this.roomName, required this.roomId});

  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  bool isMicOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F091A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1B4B),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.roomName, style: const TextStyle(color: Colors.white, fontSize: 16)),
            Text('ID: ${widget.roomId}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.exit_to_app, color: Colors.redAccent), onPressed: () => Navigator.pop(context)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, crossAxisSpacing: 15, mainAxisSpacing: 20, childAspectRatio: 0.7,
              ),
              itemCount: 8,
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    Container(
                      width: 60, height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle, color: const Color(0xFF2A1352),
                        border: Border.all(color: Colors.purpleAccent, width: 2),
                      ),
                      child: const Center(child: Icon(Icons.person, color: Colors.grey, size: 30)),
                    ),
                    const SizedBox(height: 8),
                    Text('Seat ${index + 1}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1B4B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const CircleAvatar(backgroundColor: Color(0xFF2A1352), child: Icon(Icons.chat, color: Colors.white)),
                GestureDetector(
                  onTap: () => setState(() => isMicOn = !isMicOn),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: isMicOn ? Colors.green : Colors.redAccent,
                    child: Icon(isMicOn ? Icons.mic : Icons.mic_off, color: Colors.white, size: 30),
                  ),
                ),
                const CircleAvatar(backgroundColor: Color(0xFF2A1352), child: Icon(Icons.card_giftcard, color: Colors.amber)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
