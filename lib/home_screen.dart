import 'popular_screen.dart';
import 'purple_loader.dart';
import 'package:flutter/material.dart';
import 'orki_sm_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_service.dart';
import 'room_screen.dart';
import 'search_screen.dart';
import 'create_room_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  final _supabase = Supabase.instance.client;
  bool _isCreating = false;
  Map<String, dynamic>? _myRoom;
  bool _loadingMyRoom = true;

  @override
  void initState() {
    super.initState();
    _fetchMyRoom();
  }

  Future<bool> _checkRoomPassword(Map<String, dynamic> room) async {
    try {
      final roomPassword = (room['password'] ?? '').toString();
      if (roomPassword.isEmpty) return true;
      final controller = TextEditingController();
      final entered = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Room Password Required', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            obscureText: true,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Enter password',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, ''),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Enter', style: TextStyle(color: Colors.greenAccent)),
            ),
          ],
        ),
      );
      if (entered == null || entered.isEmpty) return false;
      if (entered == roomPassword) return true;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wrong password'), backgroundColor: Colors.redAccent),
        );
      }
      return false;
    } catch (e) {
      print('Password check error: $e');
      return true;
    }
  }


  Future<bool> _checkMembershipFee(Map<String, dynamic> room) async {
    try {
      final fee = (room['membership_fee'] is int)
          ? room['membership_fee'] as int
          : int.tryParse((room['membership_fee'] ?? '0').toString()) ?? 0;
      if (fee <= 0) return true;
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return true;
      final roomId = room['id'].toString();
      // Already a member/admin/manager/owner? -> no fee needed
      final existing = await Supabase.instance.client
          .from('room_members')
          .select('role')
          .eq('user_id', userId)
          .eq('room_id', roomId)
          .maybeSingle();
      if (existing != null) return true;
      // Not a member -> show fee dialog
      if (!mounted) return false;
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Membership Fee Required', style: TextStyle(color: Colors.white)),
          content: Text(
            'You need $fee coins to join this room. The room owner will receive 50% of the golds.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('OK', style: TextStyle(color: Colors.greenAccent)),
            ),
          ],
        ),
      );
      return ok == true;
    } catch (e) {
      print('Membership fee check error: $e');
      return true;
    }
  }

  Future<void> _fetchMyRoom() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      if (mounted) setState(() => _loadingMyRoom = false);
      return;
    }
    try {
      final data = await Supabase.instance.client
          .from('rooms')
          .select()
          .eq('host_id', userId)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      if (data != null) {
        try {
          final hostCountry = (data['country'] ?? '').toString();
          if (hostCountry.trim().isEmpty) {
            final hostUser = await Supabase.instance.client
                .from('users')
                .select('country')
                .eq('id', data['host_id'])
                .maybeSingle();
            if (hostUser != null && hostUser['country'] != null) {
              data['country'] = hostUser['country'];
            }
          }
        } catch (_) {}
      }
      if (mounted) {
        setState(() {
          _myRoom = data;
          _loadingMyRoom = false;
        });
      }
    } catch (e) {
      print('Error fetching my room: $e');
      if (mounted) setState(() => _loadingMyRoom = false);
    }
  }

  Future<void> _createNewRoom() async {
    if (_isCreating) return;
    setState(() => _isCreating = true);
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please login first')),
          );
        }
        return;
      }
      // Fetch user info (name, country, 9-digit id number)
      final userData = await Supabase.instance.client
          .from('users')
          .select('name, country, user_id_number')
          .eq('id', userId)
          .maybeSingle();
      final userName = (userData?['name'] ?? 'My Room').toString();
      final userCountry = (userData?['country'] ?? '').toString();
      final roomNumber = (userData?['user_id_number'] ?? '').toString();

      final inserted = await Supabase.instance.client.from('rooms').insert({
        'name': userName,
        'host_id': userId,
        'description': '',
        'cover_image': '',
        'mic_count': 5,
        'listeners_count': 0,
        'is_active': true,
        'is_locked': false,
        'room_number': roomNumber,
        'country': userCountry,
      }).select().single();

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomScreen(
            roomId: inserted['id'].toString(),
            roomName: inserted['name'].toString(),
            isHost: true,
          ),
        ),
      );
      await _fetchMyRoom();
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create room: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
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
            IconButton(
                  icon: const Icon(Icons.search, color: Colors.black87),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                  },
                ),
          ],
        ),
        body: Column(
          children: [
            // === MY ROOM SECTION ===
            if (_myRoom != null)
              // Own room card (always visible)
              Padding(
                padding: const EdgeInsets.all(15),
                child: _buildMyRoomCard(_myRoom!),
              )
            else
              // Create Room button (only if no own room)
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

            // === Tabs ===
            TabBar(
              onTap: (index) { setState(() { _selectedTab = index; }); },
              indicator: const BoxDecoration(color: Colors.transparent),
              indicatorWeight: 0,
              labelColor: Colors.purpleAccent,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(child: _shineText('Recently', isSelected: _selectedTab == 0)),
                Tab(child: _shineText('Follow', isSelected: _selectedTab == 1)),
                Tab(child: _shineText('Joined', isSelected: _selectedTab == 2)),
              ],
            ),

            // === Tab Views ===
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

  // Own room card (host view)
  Widget _buildMyRoomCard(Map<String, dynamic> room) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoomScreen(
              roomId: room['id'],
              roomName: room['name'],
              isHost: true,
            ),
          ),
        );
        await _fetchMyRoom();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.purpleAccent.withOpacity(0.3), width: 1),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: (room['cover_image'] ?? '').toString().startsWith('http')
                      ? Image.network(
                          room['cover_image'],
                          width: 70, height: 70, fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(
                            width: 70, height: 70, color: Colors.grey[300],
                            child: const Icon(Icons.image, color: Colors.black87),
                          ),
                        )
                      : Container(
                          width: 70, height: 70, color: Colors.grey[300],
                          child: const Icon(Icons.image, color: Colors.black87),
                        ),
                ),
                if (room['is_locked'] == true)
                  const Positioned(
                    bottom: 0, right: 0,
                    child: Icon(Icons.lock, color: Colors.amber, size: 20),
                  ),
              ],
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room['name'] ?? '',
                          style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),

                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(_countryToFlag(room['country']), style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          room['description'] ?? '',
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
            const SizedBox(width: 10),
            Column(
              children: [
                const Icon(Icons.graphic_eq, color: Colors.greenAccent, size: 20),
                const SizedBox(height: 5),
                Text(
                  '${room['listeners_count'] ?? 0}',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Room list based on tab
  Widget _buildRoomList(String type) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _fetchRooms(type),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: PurpleLoader(size: 44));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No rooms found', style: TextStyle(color: Colors.grey)));
        }

        final rooms = snapshot.data!;
        return RefreshIndicator(
          onRefresh: () async {
            await _fetchMyRoom();
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              return _buildRoomCard(room);
            },
          ),
        );
      },
    );
  }

  // Fetch rooms based on tab type
  Future<List<Map<String, dynamic>>> _fetchRooms(String type) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      if (type == 'recently') {
        // Recently: room_history from user
        final history = await Supabase.instance.client
            .from('room_history')
            .select('room_id, visited_at')
            .eq('user_id', userId)
            .order('visited_at', ascending: false)
            .limit(20);

        final roomIds = (history as List).map((h) => h['room_id']).whereType<String>().toSet().toList();
        if (roomIds.isEmpty) return [];

        final rooms = await Supabase.instance.client
            .from('rooms')
            .select()
            .inFilter('id', roomIds)
            .eq('is_active', true);
        // Filter out own rooms (host_id == userId)
        final filtered = List<Map<String, dynamic>>.from(rooms)
            .where((r) => r['host_id'] != userId)
            .toList();
        return filtered;
      } else if (type == 'follow') {
        // Follow: followed_rooms from user
        final follows = await Supabase.instance.client
            .from('followed_rooms')
            .select('room_id')
            .eq('user_id', userId);

        final roomIds = (follows as List).map((f) => f['room_id']).whereType<String>().toSet().toList();
        if (roomIds.isEmpty) return [];

        final rooms = await Supabase.instance.client
            .from('rooms')
            .select()
            .inFilter('id', roomIds)
            .eq('is_active', true);
          return await _attachCountry(List<Map<String, dynamic>>.from(rooms));
      } else if (type == 'joined') {
        // Joined: room_members from user (member/admin/manager)
        final members = await Supabase.instance.client
            .from('room_members')
            .select('room_id')
            .eq('user_id', userId);

        final roomIds = (members as List).map((m) => m['room_id']).whereType<String>().toSet().toList();
        if (roomIds.isEmpty) return [];

        final rooms = await Supabase.instance.client
            .from('rooms')
            .select()
            .inFilter('id', roomIds)
            .eq('is_active', true);
        return await _attachCountry(List<Map<String, dynamic>>.from(rooms));
      }
      return [];
    } catch (e) {
      print('Error fetching $type rooms: $e');
      return [];
    }
  }

  // Room card for other users' rooms
  Widget _buildRoomCard(Map<String, dynamic> room) {
    return GestureDetector(
      onTap: () async {
        final canEnter = await _checkRoomPassword(room);
            if (canEnter) {
              final feeOk = await _checkMembershipFee(room);
              if (!feeOk) return;
            }
        if (!canEnter) return;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RoomScreen(
              roomId: room['id'],
              roomName: room['name'],
              isHost: false,
            ),
          ),
        );
        await _fetchMyRoom();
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
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: (room['cover_image'] ?? '').toString().startsWith('http')
                      ? Image.network(
                          room['cover_image'],
                          width: 70, height: 70, fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(
                            width: 70, height: 70, color: Colors.grey[300],
                            child: const Icon(Icons.image, color: Colors.black87),
                          ),
                        )
                      : Container(
                          width: 70, height: 70, color: Colors.grey[300],
                          child: const Icon(Icons.image, color: Colors.black87),
                        ),
                ),
                if (room['is_locked'] == true)
                  const Positioned(
                    bottom: 0, right: 0,
                    child: Icon(Icons.lock, color: Colors.amber, size: 20),
                  ),
              ],
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room['name'] ?? '',
                    style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(_countryToFlag(room['country']), style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          room['description'] ?? '',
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
            const SizedBox(width: 10),
            Column(
              children: [
                const Icon(Icons.graphic_eq, color: Colors.greenAccent, size: 20),
                const SizedBox(height: 5),
                Text(
                  '${room['listeners_count'] ?? 0}',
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
    return Text(
      text,
      style: TextStyle(
        color: isSelected ? Colors.purpleAccent : Colors.grey,
        fontSize: 16,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  // দেশের নাম → পতাকা emoji
  String _countryToFlag(String? country) {
    if (country == null || country.trim().isEmpty) return '🏳️';
    final c = country.trim().toLowerCase();
    const map = {
      'bangladesh': 'BD', 'india': 'IN', 'pakistan': 'PK', 'nepal': 'NP', 'sri lanka': 'LK',
      'philippines': 'PH', 'afghanistan': 'AF', 'albania': 'AL', 'algeria': 'DZ', 'andorra': 'AD',
      'angola': 'AO', 'argentina': 'AR', 'armenia': 'AM', 'australia': 'AU', 'austria': 'AT',
      'azerbaijan': 'AZ', 'bahamas': 'BS', 'bahrain': 'BH', 'barbados': 'BB', 'belarus': 'BY',
      'belgium': 'BE', 'belize': 'BZ', 'benin': 'BJ', 'bhutan': 'BT', 'bolivia': 'BO', 'bosnia': 'BA',
      'botswana': 'BW', 'brazil': 'BR', 'brunei': 'BN', 'bulgaria': 'BG', 'burkina faso': 'BF',
      'burundi': 'BI', 'cambodia': 'KH', 'cameroon': 'CM', 'canada': 'CA', 'cape verde': 'CV',
      'central african republic': 'CF', 'chad': 'TD', 'chile': 'CL', 'china': 'CN', 'colombia': 'CO',
      'comoros': 'KM', 'congo': 'CG', 'costa rica': 'CR', 'croatia': 'HR', 'cuba': 'CU', 'cyprus': 'CY',
      'czech republic': 'CZ', 'denmark': 'DK', 'djibouti': 'DJ', 'dominica': 'DM', 'dominican republic': 'DO',
      'ecuador': 'EC', 'egypt': 'EG', 'el salvador': 'SV', 'equatorial guinea': 'GQ', 'eritrea': 'ER',
      'estonia': 'EE', 'eswatini': 'SZ', 'ethiopia': 'ET', 'fiji': 'FJ', 'finland': 'FI', 'france': 'FR',
      'gabon': 'GA', 'gambia': 'GM', 'georgia': 'GE', 'germany': 'DE', 'ghana': 'GH', 'greece': 'GR',
      'grenada': 'GD', 'guatemala': 'GT', 'guinea': 'GN', 'guinea-bissau': 'GW', 'guyana': 'GY', 'haiti': 'HT',
      'honduras': 'HN', 'hong kong': 'HK', 'hungary': 'HU', 'iceland': 'IS', 'indonesia': 'ID', 'iran': 'IR',
      'iraq': 'IQ', 'ireland': 'IE', 'israel': 'IL', 'italy': 'IT', 'ivory coast': 'CI', 'jamaica': 'JM',
      'japan': 'JP', 'jordan': 'JO', 'kazakhstan': 'KZ', 'kenya': 'KE', 'kiribati': 'KI', 'korea': 'KR',
      'kuwait': 'KW', 'kyrgyzstan': 'KG', 'laos': 'LA', 'latvia': 'LV', 'lebanon': 'LB', 'lesotho': 'LS',
      'liberia': 'LR', 'libya': 'LY', 'liechtenstein': 'LI', 'lithuania': 'LT', 'luxembourg': 'LU',
      'macau': 'MO', 'madagascar': 'MG', 'malawi': 'MW', 'malaysia': 'MY', 'maldives': 'MV', 'mali': 'ML',
      'malta': 'MT', 'marshall islands': 'MH', 'mauritania': 'MR', 'mauritius': 'MU', 'mexico': 'MX',
      'micronesia': 'FM', 'moldova': 'MD', 'monaco': 'MC', 'mongolia': 'MN', 'montenegro': 'ME',
      'morocco': 'MA', 'mozambique': 'MZ', 'myanmar': 'MM', 'namibia': 'NA', 'nauru': 'NR',
      'netherlands': 'NL', 'new zealand': 'NZ', 'nicaragua': 'NI', 'niger': 'NE', 'nigeria': 'NG',
      'north macedonia': 'MK', 'norway': 'NO', 'oman': 'OM', 'palau': 'PW', 'palestine': 'PS',
      'panama': 'PA', 'papua new guinea': 'PG', 'paraguay': 'PY', 'peru': 'PE', 'poland': 'PL',
      'portugal': 'PT', 'qatar': 'QA', 'romania': 'RO', 'russia': 'RU', 'rwanda': 'RW',
      'saint kitts and nevis': 'KN', 'saint lucia': 'LC', 'saint vincent': 'VC', 'samoa': 'WS',
      'san marino': 'SM', 'sao tome': 'ST', 'saudi arabia': 'SA', 'senegal': 'SN', 'serbia': 'RS',
      'seychelles': 'SC', 'sierra leone': 'SL', 'singapore': 'SG', 'slovakia': 'SK', 'slovenia': 'SI',
      'solomon islands': 'SB', 'somalia': 'SO', 'south africa': 'ZA', 'south korea': 'KR', 'south sudan': 'SS',
      'spain': 'ES', 'sudan': 'SD', 'suriname': 'SR', 'sweden': 'SE', 'switzerland': 'CH', 'syria': 'SY',
      'taiwan': 'TW', 'tajikistan': 'TJ', 'tanzania': 'TZ', 'thailand': 'TH', 'timor-leste': 'TL', 'togo': 'TG',
      'tonga': 'TO', 'trinidad and tobago': 'TT', 'tunisia': 'TN', 'turkey': 'TR', 'turkmenistan': 'TM',
      'tuvalu': 'TV', 'uganda': 'UG', 'ukraine': 'UA', 'united arab emirates': 'AE', 'united kingdom': 'GB',
      'united states': 'US', 'uruguay': 'UY', 'uzbekistan': 'UZ', 'vanuatu': 'VU', 'vatican': 'VA',
      'venezuela': 'VE', 'vietnam': 'VN', 'yemen': 'YE', 'zambia': 'ZM', 'zimbabwe': 'ZW',
    };
    final code = map[c] ?? (c.length == 2 ? c.toUpperCase() : '');
    if (code == null || code.length != 2) return '🏳️';
    return String.fromCharCodes(code.codeUnits.map((u) => u + 127397));
  }

  // রুমের host_id থেকে users.country এনে রুমে যোগ
  Future<List<Map<String, dynamic>>> _attachCountry(List<Map<String, dynamic>> rooms) async {
    try {
      final hostIds = rooms.map((r) => r['host_id']).whereType<String>().toSet().toList();
      if (hostIds.isEmpty) return rooms;
      final users = await Supabase.instance.client
          .from('users')
          .select('id, country')
          .inFilter('id', hostIds);
      final countryMap = {for (var u in users) u['id']: u['country']};
      for (var r in rooms) {
        r['country'] = countryMap[r['host_id']];
      }
    } catch (e) {
      debugPrint('_attachCountry error: $e');
    }
    return rooms;
  }

}
