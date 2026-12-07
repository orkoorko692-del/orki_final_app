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
          Positioned.fill(child: Image.asset('assets/bg.jpg', fit: BoxFit.cover)),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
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
                  _buildLoginButton(context, Icons.g_mobiledata, 'Sign in with Google', Colors.white, Colors.black87),
                  const SizedBox(height: 15),
                  _buildLoginButton(context, Icons.phone_android, 'Sign in with Phone', const Color(0xFF6A0DAD), Colors.white),
                  const SizedBox(height: 15),
                  _buildLoginButton(context, Icons.facebook, 'Sign in with Facebook', const Color(0xFF0078FF), Colors.white),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context, IconData icon, String text, Color color, Color textColor) {
    return GestureDetector(
      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const MainScreen())),
      child: Container(
        width: double.infinity, height: 55,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              Icon(icon, color: textColor, size: 30),
              Expanded(child: Center(child: Text(text, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w500)))),
              Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.7), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- 2. MAIN SCREEN (BOTTOM NAV) ----------------
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  
  String userName = "Orki User";
  String userId = "71523407";
  String userAge = "25";
  String userLocation = "Dhaka, BD";

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      const HomeTab(),
      const GameTab(), // Game UI Added
      const MessageTab(), // Message UI Added
      MeTab( // Profile UI Added
        name: userName, id: userId, age: userAge, location: userLocation,
        onUpdateProfile: (newName, newAge, newLocation) {
          setState(() { userName = newName; userAge = newAge; userLocation = newLocation; });
        },
      ),
    ];

    return Scaffold(
      body: tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF1E1B4B),
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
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

// ---------------- 3. HOME TAB (Room Cards UI) ----------------
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // Dummy Data to show how rooms will look
  List<Map<String, String>> dummyRooms = [
    {'name': 'Chai Time Adda', 'id': '102', 'flag': '🇧🇩', 'users': '12'},
    {'name': 'Gaming Zone', 'id': '205', 'flag': '🇵🇰', 'users': '8'},
  ];
  
  List<Map<String, String>> myRooms = [];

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
            decoration: const InputDecoration(hintText: 'Enter Room Name', hintStyle: TextStyle(color: Colors.grey)),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              onPressed: () {
                if (roomNameController.text.isNotEmpty) {
                  setState(() {
                    myRooms.add({
                      'name': roomNameController.text,
                      'id': DateTime.now().millisecondsSinceEpoch.toString().substring(7),
                      'flag': '🇧🇩', 'users': '1'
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
    List<Map<String, String>> allRooms = [...myRooms, ...dummyRooms];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F091A),
        title: const Text('Orki Party', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.add_circle, color: Colors.purpleAccent, size: 30), onPressed: _showCreateRoomDialog)],
      ),
      body: allRooms.isEmpty
          ? const Center(child: Text('No rooms available', style: TextStyle(color: Colors.grey)))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 0.8
              ),
              itemCount: allRooms.length,
              itemBuilder: (context, index) {
                final room = allRooms[index];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => VoiceRoomScreen(roomName: room['name']!, roomId: room['id']!))),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: const DecorationImage(image: AssetImage('assets/bg.jpg'), fit: BoxFit.cover),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.black.withOpacity(0.4),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(10)),
                                child: Text('ID: ${room['id']}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                              ),
                              Row(
                                children: [
                                  const Icon(Icons.mic, color: Colors.green, size: 14),
                                  const SizedBox(width: 4),
                                  Text(room['users']!, style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${room['flag']} ${room['name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          )
                        ],
                      ),
                    ),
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
      appBar: AppBar(backgroundColor: const Color(0xFF0F091A), title: const Text('Games', style: TextStyle(color: Colors.amber))),
      body: GridView.count(
        crossAxisCount: 2, padding: const EdgeInsets.all(16), crossAxisSpacing: 15, mainAxisSpacing: 15,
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
      decoration: BoxDecoration(color: const Color(0xFF1E1B4B), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withOpacity(0.5), width: 2)),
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
      appBar: AppBar(backgroundColor: const Color(0xFF0F091A), title: const Text('Messages', style: TextStyle(color: Colors.amber))),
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
      leading: CircleAvatar(backgroundColor: iconColor.withOpacity(0.2), child: Icon(icon, color: iconColor)),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
      trailing: const Text('Just now', style: TextStyle(color: Colors.grey, fontSize: 12)),
    );
  }
}

// ---------------- 6. ME TAB & EDIT PROFILE ----------------
class MeTab extends StatelessWidget {
  final String name, id, age, location;
  final Function(String, String, String) onUpdateProfile;

  const MeTab({super.key, required this.name, required this.id, required this.age, required this.location, required this.onUpdateProfile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0F091A), title: const Text('Me', style: TextStyle(color: Colors.amber))),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0xFF1E1B4B),
              child: Row(
                children: [
                  const CircleAvatar(radius: 40, backgroundColor: Colors.purpleAccent, child: Icon(Icons.person, size: 45, color: Colors.white)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        Text('ID: $id', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                        Text('$age yrs • $location', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.amber),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(currentName: name, currentAge: age, currentLocation: location, onSave: onUpdateProfile))),
                  )
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.all(16), padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(color: const Color(0xFF1E1B4B), borderRadius: BorderRadius.circular(15)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStat('0', 'Following'), _buildStat('0', 'Fans'), _buildStat('0', 'Visitors'),
                ],
              ),
            ),
            _buildMenuTile(Icons.account_balance_wallet, 'Wallet'),
            _buildMenuTile(Icons.diamond, 'SVIP'),
            _buildMenuTile(Icons.favorite, 'CP (Couple)'),
            _buildMenuTile(Icons.card_giftcard, 'Invite Friends'),
            _buildMenuTile(Icons.emoji_events, 'Medal'),
            _buildMenuTile(Icons.shopping_bag, 'Backpack'),
            _buildMenuTile(Icons.settings, 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String count, String label) {
    return Column(children: [Text(count, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))]);
  }

  Widget _buildMenuTile(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(color: const Color(0xFF1E1B4B), borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: Colors.purpleAccent),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: () {},
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final String currentName, currentAge, currentLocation;
  final Function(String, String, String) onSave;
  const EditProfileScreen({super.key, required this.currentName, required this.currentAge, required this.currentLocation, required this.onSave});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _name, _age, _location;
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.currentName);
    _age = TextEditingController(text: widget.currentAge);
    _location = TextEditingController(text: widget.currentLocation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF1E1B4B), title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(radius: 50, backgroundColor: Colors.purpleAccent, child: Icon(Icons.person, size: 60, color: Colors.white)),
            const SizedBox(height: 30),
            TextField(controller: _name, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: Colors.grey))),
            TextField(controller: _age, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Age', labelStyle: TextStyle(color: Colors.grey))),
            TextField(controller: _location, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Location', labelStyle: TextStyle(color: Colors.grey))),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent, minimumSize: const Size(double.infinity, 50)),
              onPressed: () { widget.onSave(_name.text, _age.text, _location.text); Navigator.pop(context); },
              child: const Text('Save Changes'),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------- 7. VOICE ROOM (With Functions) ----------------
class VoiceRoomScreen extends StatefulWidget {
  final String roomName, roomId;
  const VoiceRoomScreen({super.key, required this.roomName, required this.roomId});

  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  bool isMicOn = false;
  int mySeat = -1; 
  bool showChat = false;

  void _showGiftPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1B4B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          height: 300, padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Send Gift', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(color: const Color(0xFF2A1352), borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.card_giftcard, color: Colors.amber, size: 40),
                          const SizedBox(height: 5),
                          Text('${(index + 1) * 100} Coins', style: const TextStyle(color: Colors.white, fontSize: 10)),
                        ],
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        );
      }
    );
  }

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
        actions: [IconButton(icon: const Icon(Icons.exit_to_app, color: Colors.redAccent), onPressed: () => Navigator.pop(context))],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 15, mainAxisSpacing: 20, childAspectRatio: 0.7),
              itemCount: 8,
              itemBuilder: (context, index) {
                bool isMe = mySeat == index;
                return GestureDetector(
                  onTap: () => setState(() { mySeat = (mySeat == index) ? -1 : index; }),
                  child: Column(
                    children: [
                      Container(
                        width: 65, height: 65,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isMe ? const Color(0xFF6A0DAD) : const Color(0xFF2A1352),
                          border: Border.all(color: isMe ? Colors.amber : Colors.purpleAccent, width: 2),
                          boxShadow: isMe ? [const BoxShadow(color: Colors.amber, blurRadius: 10)] : [],
                        ),
                        child: Center(child: isMe ? Icon(isMicOn ? Icons.mic : Icons.mic_off, color: Colors.white, size: 30) : const Icon(Icons.person, color: Colors.grey, size: 30)),
                      ),
                      const SizedBox(height: 8),
                      Text(isMe ? 'You' : 'Seat ${index + 1}', style: TextStyle(color: isMe ? Colors.amber : Colors.white70, fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
          if (showChat)
            Container(
              height: 150, color: const Color(0xFF1E1B4B).withOpacity(0.8), padding: const EdgeInsets.all(10),
              child: const Center(child: Text('Chat messages will appear here...', style: TextStyle(color: Colors.grey))),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            decoration: const BoxDecoration(color: Color(0xFF1E1B4B)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(icon: Icon(showChat ? Icons.chat : Icons.chat_outlined, color: Colors.white), onPressed: () => setState(() => showChat = !showChat)),
                GestureDetector(
                  onTap: () {
                    if (mySeat != -1) { setState(() => isMicOn = !isMicOn); } 
                    else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Take a seat first!'))); }
                  },
                  child: CircleAvatar(
                    radius: 30, backgroundColor: isMicOn ? Colors.green : Colors.redAccent,
                    child: Icon(isMicOn ? Icons.mic : Icons.mic_off, color: Colors.white, size: 30),
                  ),
                ),
                IconButton(icon: const Icon(Icons.card_giftcard, color: Colors.amber, size: 30), onPressed: _showGiftPanel),
              ],
            ),
          )
        ],
      ),
    );
  }
}
