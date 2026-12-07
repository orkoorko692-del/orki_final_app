import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const OrkiApp());
}

class OrkiApp extends StatefulWidget {
  const OrkiApp({super.key});
  static _OrkiAppState of(BuildContext context) => context.findAncestorStateOfType<_OrkiAppState>()!;
  @override
  State<OrkiApp> createState() => _OrkiAppState();
}

class _OrkiAppState extends State<OrkiApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void changeTheme(ThemeMode mode) {
    setState(() { _themeMode = mode; });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Orki Voice Party',
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        primaryColor: const Color(0xFF6A0DAD),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(backgroundColor: Colors.white, selectedItemColor: Colors.purple, unselectedItemColor: Colors.grey),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F091A),
        primaryColor: const Color(0xFF6A0DAD),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0F091A), foregroundColor: Colors.white),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(backgroundColor: Color(0xFF1E1B4B), selectedItemColor: Colors.amber, unselectedItemColor: Colors.grey),
      ),
      home: const LoginScreen(),
    );
  }
}

// ---------------- LOGIN SCREEN ----------------
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/bg.jpg', fit: BoxFit.cover)),
          Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.8), Colors.black])))),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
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
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20.0), child: Row(children: [
          Icon(icon, color: textColor, size: 30),
          Expanded(child: Center(child: Text(text, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w600)))),
          Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.7), size: 16),
        ])),
      ),
    );
  }
}

// ---------------- MAIN SCREEN (BOTTOM NAV) ----------------
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  List<String> roomHistory = ["Chai Time Adda", "Gaming Zone"];

  void addHistory(String roomName) {
    setState(() { if (!roomHistory.contains(roomName)) roomHistory.insert(0, roomName); });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeTab(onRoomEnter: addHistory, history: roomHistory),
      const Center(child: Text('Games Tab Coming Soon')),
      const MessageTab(),
      const MeTab(),
    ];

    return Scaffold(
      body: tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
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

// ---------------- HOME TAB ----------------
class HomeTab extends StatefulWidget {
  final Function(String) onRoomEnter;
  final List<String> history;
  const HomeTab({super.key, required this.onRoomEnter, required this.history});
  @override
  State<HomeTab> createState() => _HomeTabState();
}
class _HomeTabState extends State<HomeTab> {
  bool isMineTab = false; 
  bool isPopularTab = true;
  final PageController _pageController = PageController(initialPage: 0);
  int _currentBannerPage = 0;
  Timer? _timer;

  final List<String> events = ["Welcome to Orki Community!", "Big Win Weekend is Live!", "New Year Special Gifts!"];
  final List<Map<String, dynamic>> rooms = [
    {'name': 'new user room', 'id': '6', 'users': '3', 'flag': '🇧🇩'},
    {'name': 'Explain 🥂', 'id': '1', 'users': '3', 'flag': '🇧🇩'},
    {'name': 'KVT', 'id': '5', 'users': '3', 'flag': '🇧🇩'},
    {'name': 'রিচার্জ পয়েন্ট', 'id': '13', 'users': '4', 'flag': '🇧🇩', 'tag': 'Merchant'},
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_currentBannerPage < events.length - 1) { _currentBannerPage++; } else { _currentBannerPage = 0; }
      if (_pageController.hasClients) _pageController.animateToPage(_currentBannerPage, duration: const Duration(milliseconds: 350), curve: Curves.easeIn);
    });
  }

  @override
  void dispose() { _timer?.cancel(); _pageController.dispose(); super.dispose(); }

  void _showSearchDialog() {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text('Search User by ID'),
      content: const TextField(decoration: InputDecoration(hintText: 'Enter User ID')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Search'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              child: Row(
                children: [
                  GestureDetector(onTap: () => setState(() => isMineTab = true), child: Text('Mine', style: TextStyle(color: isMineTab ? (isDark ? Colors.white : Colors.black) : Colors.grey, fontSize: 22, fontWeight: FontWeight.w500))),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => setState(() => isMineTab = false),
                    child: Column(children: [
                      Text('Hot', style: TextStyle(color: !isMineTab ? (isDark ? Colors.white : Colors.black) : Colors.grey, fontSize: 24, fontWeight: FontWeight.bold)),
                      if (!isMineTab) Container(height: 3, width: 30, decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(10))),
                    ]),
                  ),
                  const Spacer(),
                  IconButton(icon: Icon(Icons.search, color: isDark ? Colors.white : Colors.black, size: 28), onPressed: _showSearchDialog),
                  Icon(Icons.menu, color: isDark ? Colors.white : Colors.black, size: 28),
                ],
              ),
            ),
            Expanded(child: isMineTab ? _buildMineView(isDark) : _buildHotView(isDark)),
          ],
        ),
      ),
    );
  }

  Widget _buildHotView(bool isDark) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), height: 120,
            child: PageView.builder(
              controller: _pageController, itemCount: events.length, onPageChanged: (index) => setState(() => _currentBannerPage = index),
              itemBuilder: (context, index) => Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF00BCD4), Color(0xFF3F51B5)]), boxShadow: [BoxShadow(color: const Color(0xFF00BCD4).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]),
                child: Center(child: Text(events[index], style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSpecialCard('CONTRIBUTION', const [Color(0xFFFFD700), Color(0xFFFFA500)], isDark),
                _buildSpecialCard('CP', const [Color(0xFFFF69B4), Color(0xFFDA70D6)], isDark),
                _buildSpecialCard('ROOM', const [Color(0xFF00BFFF), Color(0xFF1E90FF)], isDark),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Row(
              children: [
                GestureDetector(onTap: () => setState(() => isPopularTab = true), child: Text('Popular', style: TextStyle(color: isPopularTab ? (isDark ? Colors.white : Colors.black) : Colors.grey, fontSize: 20, fontWeight: FontWeight.bold))),
                const SizedBox(width: 20),
                GestureDetector(onTap: () => setState(() => isPopularTab = false), child: Text('Pick Me', style: TextStyle(color: !isPopularTab ? (isDark ? Colors.white : Colors.black) : Colors.grey, fontSize: 18))),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 0.85),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                return GestureDetector(
                  onTap: () { widget.onRoomEnter(room['name']); Navigator.push(context, MaterialPageRoute(builder: (context) => const VoiceRoomScreen())); },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.asset('assets/bg.jpg', fit: BoxFit.cover))),
                            Positioned.fill(child: ClipRRect(borderRadius: BorderRadius.circular(15), child: Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.7)]))))),
                            Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.amber, width: 1.5)), child: Text(room['id'], style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)))),
                            Positioned(top: 8, right: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(15)), child: Row(children: [const Icon(Icons.mic, color: Colors.green, size: 14), const SizedBox(width: 4), Text(room['users'], style: const TextStyle(color: Colors.white, fontSize: 12))]))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(children: [Text(room['flag'], style: const TextStyle(fontSize: 14)), const SizedBox(width: 5), Expanded(child: Text(room['name'], style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 14, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis))])
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMineView(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _showCreateRoomDialog(),
            child: Container(
              width: double.infinity, height: 60,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF6A0DAD), Color(0xFF9B30FF)]), borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: const Color(0xFF6A0DAD).withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 5))]),
              child: const Center(child: Text('+ Create New Room', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
            ),
          ),
          const SizedBox(height: 30),
          const Text('Recently Visited Rooms', style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          widget.history.isEmpty 
            ? const Center(child: Text('No history yet. Join a room!'))
            : ListView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: widget.history.length,
                itemBuilder: (context, index) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(leading: const Icon(Icons.history, color: Colors.purpleAccent), title: Text(widget.history[index]), trailing: const Icon(Icons.arrow_forward_ios, size: 14)),
                ),
              )
        ],
      ),
    );
  }

  void _showCreateRoomDialog() {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text('Create New Room'),
      content: const TextField(decoration: InputDecoration(hintText: 'Enter Room Name')),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Create'))],
    ));
  }

  Widget _buildSpecialCard(String title, List<Color> colors, bool isDark) {
    return Container(
      width: 105, height: 75,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), gradient: LinearGradient(colors: colors), boxShadow: [BoxShadow(color: colors.first.withOpacity(0.4), blurRadius: 10)]),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _buildAvatar('assets/bg.jpg'), Transform.translate(offset: const Offset(-10, 0), child: _buildAvatar('assets/bg.jpg')), Transform.translate(offset: const Offset(-20, 0), child: _buildAvatar('assets/bg.jpg'))
        ])
      ]),
    );
  }
  Widget _buildAvatar(String image) => Container(width: 25, height: 25, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5), image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover)));
}

// ---------------- MESSAGE TAB ----------------
class MessageTab extends StatelessWidget {
  const MessageTab({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('Friend Requests', style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold))),
          _buildMessageTile(Icons.person_add, 'New Friend Request', 'User #5566 wants to be your friend', Colors.greenAccent),
          const Padding(padding: EdgeInsets.all(16), child: Text('System & Admin', style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold))),
          _buildMessageTile(Icons.admin_panel_settings, 'Orki App Authority', 'Welcome to Orki! Update to v1.0.1', Colors.redAccent),
          _buildMessageTile(Icons.campaign, 'Admin Broadcast', 'Room rules updated.', Colors.orangeAccent),
        ],
      ),
    );
  }
  Widget _buildMessageTile(IconData icon, String title, String subtitle, Color iconColor) {
    return ListTile(leading: CircleAvatar(backgroundColor: iconColor.withOpacity(0.2), child: Icon(icon, color: iconColor)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: const Text('Just now', style: TextStyle(fontSize: 12)));
  }
}

// ---------------- ME TAB ----------------
class MeTab extends StatelessWidget {
  const MeTab({super.key});
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Me', style: TextStyle(color: Colors.amber))),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20), color: isDark ? const Color(0xFF1E1B4B) : Colors.white,
            child: Row(
              children: [
                const CircleAvatar(radius: 35, backgroundColor: Colors.purpleAccent, child: Icon(Icons.person, size: 40, color: Colors.white)),
                const SizedBox(width: 15),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Orki Owner", style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                  const Text('ID: 256711', style: TextStyle(color: Colors.grey, fontSize: 14)),
                ])),
                const Icon(Icons.edit, color: Colors.amber),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.purpleAccent),
            title: Text('Settings', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showUserSettings(context, isDark),
          ),
        ],
      ),
    );
  }

  void _showUserSettings(BuildContext context, bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('User Settings', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SwitchListTile(
              title: Text('Dark Mode', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              value: isDark,
              activeColor: Colors.purpleAccent,
              onChanged: (val) {
                OrkiApp.of(context).changeTheme(val ? ThemeMode.dark : ThemeMode.light);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      );
    });
  }
}

// ---------------- VOICE ROOM ----------------
class VoiceRoomScreen extends StatefulWidget {
  const VoiceRoomScreen({super.key});
  @override
  State<VoiceRoomScreen> createState() => _VoiceRoomScreenState();
}

class _VoiceRoomScreenState extends State<VoiceRoomScreen> {
  bool isMicOn = false;
  int mySeat = 1; 
  bool showChat = false;
  bool isRoomMuted = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F091A) : Colors.grey[200],
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/bg.jpg', fit: BoxFit.cover, opacity: const AlwaysStoppedAnimation(0.1))),
          
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(isDark),
                const SizedBox(height: 20),
                
                Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildSeat(0, isDark), _buildSeat(1, isDark), _buildSeat(2, isDark)]),
                    const SizedBox(height: 20),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildSeat(3, isDark), _buildSeat(4, isDark)]),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(children: [
                    Text('All', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 20),
                    const Text('Chat', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  ]),
                ),
                
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: isDark ? Colors.black54 : Colors.white70, borderRadius: BorderRadius.circular(10)),
                        child: Text('Welcome to Orki. Please respect each other and chat in a decent manner.', style: TextStyle(color: isDark ? Colors.grey : Colors.black87, fontSize: 12)),
                      ),
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                  decoration: BoxDecoration(color: isDark ? const Color(0xFF0F091A) : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)]),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _buildActionBtn(Icons.grid_view, () => _showPartyTools(isDark)),
                          const SizedBox(width: 10),
                          _buildActionBtn(isRoomMuted ? Icons.volume_off : Icons.volume_up, () => setState(() => isRoomMuted = !isRoomMuted), color: isRoomMuted ? Colors.red : null),
                          const SizedBox(width: 10),
                          _buildActionBtn(Icons.auto_fix_high, () => _showSoundEffects(isDark)),
                          const SizedBox(width: 10),
                          _buildActionBtn(Icons.chat_bubble, () => setState(() => showChat = !showChat)),
                        ],
                      ),
                      Row(
                        children: [
                          _buildActionBtn(Icons.emoji_emotions, () => _showEmojiPanel(isDark)),
                          const SizedBox(width: 10),
                          _buildActionBtn(Icons.card_giftcard, () => _showGiftPanel(isDark), iconColor: Colors.amber),
                          const SizedBox(width: 10),
                          _buildActionBtn(Icons.sports_esports, () => _showGames(isDark), iconColor: Colors.green),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(0.8), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: Row(
        children: [
          GestureDetector(onTap: () => _showRoomProfile(isDark), child: const CircleAvatar(radius: 20, backgroundImage: AssetImage('assets/bg.jpg'))),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('~ZODIAC~', style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
            const Text('ID: 256711', style: TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
          const Spacer(),
          GestureDetector(
            onTap: () => _showUserList(isDark),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(15)),
              child: const Row(children: [Icon(Icons.people, color: Colors.greenAccent, size: 14), SizedBox(width: 4), Text('241', style: TextStyle(color: Colors.white, fontSize: 12))]),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(onTap: () => _showRoomMenu(isDark), child: Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black45), child: const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 24))),
          const SizedBox(width: 10),
          GestureDetector(onTap: () => Navigator.pop(context), child: Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black45), child: const Icon(Icons.close, color: Colors.white, size: 20))),
        ],
      ),
    );
  }

  Widget _buildSeat(int index, bool isDark) {
    bool isMe = mySeat == index;
    return GestureDetector(
      onTap: () => isMe ? _showProfilePopup(isDark) : _showSeatMenu(index, isDark),
      child: Column(
        children: [
          Stack(alignment: Alignment.center, children: [
            Container(width: 65, height: 65, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.amber, width: 3), boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)])),
            Container(
              width: 55, height: 55,
              decoration: BoxDecoration(shape: BoxShape.circle, color: isMe ? Colors.purpleAccent : Colors.black, image: isMe ? null : const DecorationImage(image: AssetImage('assets/bg.jpg'), fit: BoxFit.cover)),
              child: isMe ? Icon(isMicOn ? Icons.mic : Icons.mic_off, color: Colors.white, size: 30) : null,
            ),
          ]),
          const SizedBox(height: 5),
          Text(isMe ? 'You' : 'Seat ${index + 1}', style: TextStyle(color: isMe ? Colors.amber : Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildActionBtn(IconData icon, VoidCallback onTap, {Color? color, Color? iconColor}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? const Color(0xFF2A1352)),
        child: Icon(icon, color: iconColor ?? Colors.white, size: 24),
      ),
    );
  }

  // --- MODALS ---
  
  void _showRoomMenu(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: Colors.black.withOpacity(0.9), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(spacing: 30, runSpacing: 30, alignment: WrapAlignment.center, children: [
          _menuBtn(Icons.color_lens, 'Theme'), _menuBtn(Icons.settings, 'Setting'), _menuBtn(Icons.share, 'Share'),
          _menuBtn(Icons.crop_square, 'Keep'), _menuBtn(Icons.power_settings_new, 'Exit', onTap: () => Navigator.pop(context)),
        ]),
      );
    });
  }

  Widget _menuBtn(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Column(children: [
        Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green), child: Icon(icon, color: Colors.white, size: 30)),
        const SizedBox(height: 8), Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ]),
    );
  }

  void _showSeatMenu(int index, bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: Text('Take the mic', style: TextStyle(color: isDark ? Colors.white : Colors.black)), onTap: () { setState(() { mySeat = index; }); Navigator.pop(context); }),
        ListTile(title: Text('Lock the mic', style: TextStyle(color: isDark ? Colors.white : Colors.black)), onTap: () => Navigator.pop(context)),
        ListTile(title: Text('Invite to the mic', style: TextStyle(color: isDark ? Colors.white : Colors.black)), onTap: () => Navigator.pop(context)),
      ]));
    });
  }

  void _showProfilePopup(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: Colors.black.withOpacity(0.85), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Container(
        padding: const EdgeInsets.all(20), height: 350,
        child: Column(children: [
          const CircleAvatar(radius: 40, backgroundImage: AssetImage('assets/bg.jpg')),
          const SizedBox(height: 10),
          const Text('ORKO', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('ID: 256711 | Bangladesh', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context), 
            icon: const Icon(Icons.card_giftcard, color: Colors.white), 
            label: const Text('Send Gifts', style: TextStyle(color: Colors.white)), 
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(200, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)))
          ),
          const Spacer(),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(icon: const Icon(Icons.mic_off, color: Colors.white, size: 30), onPressed: () => Navigator.pop(context)),
            IconButton(icon: const Icon(Icons.exit_to_app, color: Colors.redAccent, size: 30), onPressed: () { setState(() => mySeat = -1); Navigator.pop(context); }),
          ]),
        ]),
      );
    });
  }

  void _showPartyTools(bool isDark) {
    showModalBottomSheet(
      context: context, 
      backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, 
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), 
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 420, // Fixed height to prevent overflow
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Party Tools', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 4, 
                mainAxisSpacing: 15, 
                crossAxisSpacing: 15,
                childAspectRatio: 0.75, // Adjusted to fit text
                children: [
                  _toolIcon('📢', 'Broadcast', [Colors.blue, Colors.lightBlueAccent]),
                  _toolIcon('🚩', 'Gathering', [Colors.green, Colors.lightGreenAccent]),
                  _toolIcon('🎡', 'Wheel', [Colors.orange, Colors.amber]),
                  _toolIcon('✊', 'Mora', [Colors.redAccent, Colors.red]),
                  _toolIcon('🎁', 'Treasure', [Colors.pinkAccent, Colors.pink]),
                  _toolIcon('🎵', 'Music', [Colors.yellowAccent, Colors.amber]),
                  _toolIcon('PK', 'Room PK', [Colors.blue, Colors.redAccent]),
                  _toolIcon('VS', 'PK', [Colors.blue, Colors.redAccent]),
                  _toolIcon('💎', 'Calculator', [Colors.amber, Colors.orange]),
                  _toolIcon('📺', 'Video', [Colors.blue, Colors.purpleAccent]),
                  _toolIcon('🧹', 'Clean', [Colors.blue, Colors.lightBlue]),
                  _toolIcon('🎮', 'Games', [Colors.purple, Colors.deepPurpleAccent]),
                ],
              ),
            ),
          ]),
        );
      }
    );
  }

  Widget _toolIcon(String iconText, String label, List<Color> colors) {
    return Column(children: [
      Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: colors.first.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Center(child: Text(iconText, style: const TextStyle(fontSize: 24))),
      ),
      const SizedBox(height: 8), 
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, maxLines: 1)
    ]);
  }

  // --- UPDATED SOUND & EFFECT (StatefulBuilder for working toggles) ---
  void _showSoundEffects(bool isDark) {
    // Initial states
    bool isNoiseReductionOn = true;
    bool isMountEffectOn = true;
    bool isGiftEffectOn = true;
    bool isRocketEffectOn = true;
    bool isTextOn = true;

    showModalBottomSheet(
      context: context, 
      backgroundColor: Colors.transparent, // Transparent for glass effect
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder( // StatefulBuilder allows the toggles to update UI
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85), // Glassmorphism background
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, 
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                  const Text('Sound & Effect', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // Top Icons (Mic & Noise Reduction)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(Icons.mic, color: Colors.white, size: 30),
                          const SizedBox(height: 5),
                          Text('Mic', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                        ]
                      ),
                      Column(
                        children: [
                          Icon(Icons.hearing_disabled, color: isNoiseReductionOn ? Colors.green : Colors.grey, size: 30),
                          const SizedBox(height: 5),
                          Text('Noise Reduction', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                        ]
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 15),
                  const Divider(color: Colors.grey, height: 1),
                  const SizedBox(height: 10),

                  // Working Toggles
                  _buildEffectToggle('Mount Effect', isMountEffectOn, (val) {
                    setModalState(() => isMountEffectOn = val);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Mount Effect: ${val ? "ON" : "OFF"}'), duration: const Duration(seconds: 1)));
                  }),
                  _buildEffectToggle('Gift Effect', isGiftEffectOn, (val) {
                    setModalState(() => isGiftEffectOn = val);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gift Effect: ${val ? "ON" : "OFF"}'), duration: const Duration(seconds: 1)));
                  }),
                  _buildEffectToggle('Rocket effect', isRocketEffectOn, (val) {
                    setModalState(() => isRocketEffectOn = val);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rocket Effect: ${val ? "ON" : "OFF"}'), duration: const Duration(seconds: 1)));
                  }),
                  _buildEffectToggle('Text on', isTextOn, (val) {
                    setModalState(() => isTextOn = val);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Chat Text: ${val ? "ON" : "OFF"}'), duration: const Duration(seconds: 1)));
                  }, subtitle: 'Allow users to send messages.'),
                ],
              ),
            );
          },
        );
      }
    );
  }

  Widget _buildEffectToggle(String title, bool currentValue, Function(bool) onChanged, {String? subtitle}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)) : null,
      trailing: Switch(
        value: currentValue,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Colors.green,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: Colors.grey[700],
      ),
    );
  }

  void _showEmojiPanel(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Container(
        padding: const EdgeInsets.all(15), height: 250,
        child: GridView.count(crossAxisCount: 6, mainAxisSpacing: 10, crossAxisSpacing: 10, children: ['😂','😍','😘','😋','😎','🤩','🥳','😴','🤤','😇','🤔','😅'].map((e) => Center(child: Text(e, style: const TextStyle(fontSize: 30)))).toList()),
      );
    });
  }

  void _showGiftPanel(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Container(
        padding: const EdgeInsets.all(15), height: 300,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Send Gift', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Expanded(child: GridView.count(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10, children: List.generate(8, (index) => Container(
            decoration: BoxDecoration(color: isDark ? Colors.black26 : Colors.grey[200], borderRadius: BorderRadius.circular(10)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.card_giftcard, color: Colors.amber, size: 30),
              const SizedBox(height: 5), Text('${(index + 1) * 300000}', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 10)),
            ]),
          )))),
        ]),
      );
    });
  }

  void _showUserList(bool isDark) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: isDark ? const Color(0xFF0F091A) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.9, maxChildSize: 0.9, minChildSize: 0.5, expand: false,
        builder: (context, scrollController) => Column(children: [
          Padding(padding: const EdgeInsets.all(15), child: Row(children: [
            IconButton(icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black), onPressed: () => Navigator.pop(context)),
            Text('Users (1/241)', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          ])),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TextField(decoration: InputDecoration(hintText: 'Search user ID', prefixIcon: const Icon(Icons.search), filled: true, fillColor: isDark ? Colors.black26 : Colors.grey[200], border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none))),
          ),
          const SizedBox(height: 10),
          Expanded(child: ListView.builder(controller: scrollController, itemCount: 10, itemBuilder: (context, index) {
            return ListTile(
              leading: const CircleAvatar(backgroundImage: AssetImage('assets/bg.jpg')),
              title: Text('User ${index + 1}', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              subtitle: const Row(children: [Icon(Icons.monetization_on, color: Colors.amber, size: 14), Text(' 999  '), Icon(Icons.diamond, color: Colors.pink, size: 14), Text(' 99')]),
              trailing: Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle)),
            );
          })),
        ]),
      );
    });
  }

  void _showRoomProfile(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Room Profile', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text('Level 22', style: TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text('Medals:', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          Container(width: 50, height: 50, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.amber)),
          Container(width: 50, height: 50, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.amber)),
          Container(width: 50, height: 50, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.amber)),
        ]),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: () { Navigator.pop(context); _showRoomSettings(isDark); }, child: const Text('Open Settings'))
      ]));
    });
  }

  void _showRoomSettings(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Padding(padding: const EdgeInsets.all(20), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('Room Settings', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
        SwitchListTile(title: Text('Only members can enter', style: TextStyle(color: isDark ? Colors.white : Colors.black)), value: false, onChanged: (v) {}),
        SwitchListTile(title: Text('Permission for guest mic', style: TextStyle(color: isDark ? Colors.white : Colors.black)), value: true, onChanged: (v) {}),
        ListTile(title: Text('Password', style: TextStyle(color: isDark ? Colors.white : Colors.black)), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: () {}),
      ]));
    });
  }

  void _showGames(bool isDark) {
    showModalBottomSheet(context: context, backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (context) {
      return Container(
        padding: const EdgeInsets.all(15), height: 300,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Lucky Games', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Expanded(child: GridView.count(crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10, children: List.generate(8, (index) => Container(
            decoration: BoxDecoration(color: Colors.purpleAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text('Game ${index+1}', style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 10))),
          )))),
        ]),
      );
    });
  }
}
