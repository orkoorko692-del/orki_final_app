import 'chat_system.dart';
import 'voice_call_service.dart';
import 'music_player_widget.dart';
import 'music_player_page.dart';
import 'my_music_page.dart';
import 'youtube_player_widget.dart';
import 'floating_music_list.dart';
import 'dart:ui';
import 'broadcast_widget.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'room_info_screen.dart';
import 'settings_screen.dart';
import 'room_details_popup.dart';
import 'floating_room_bubble.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lottie/lottie.dart';
import 'fruit_game.dart';
import 'seafood_wheel_game.dart';
import 'royal_food_wheel_game.dart';
import 'web_game_screen.dart';
import 'lucky77_game.dart';
import 'package:flutter/material.dart';



class RoomMessage {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String text;
  final DateTime createdAt;

  RoomMessage({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.text,
    required this.createdAt,
  });
}

class RoomScreen extends StatefulWidget {
  final String roomId;
  final String roomName;
  final bool isHost;

  const RoomScreen({Key? key, required this.roomId, required this.roomName, required this.isHost}) : super(key: key);

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  List<RoomMessage> _roomMessages = [];
  bool _chatExpanded = false;
  // রোল সিস্টেম: owner / manager / admin / member
  String _currentUserRole = 'owner';
  String _roomName = '';
  String _roomCoverImage = '';
  String _roomNumber = '';
  String _announcement = '';
  String _roomCountry = '';
  String _roomTheme = '';
  final DateTime _roomEntryTime = DateTime.now();
  bool _showMusicPlayer = false;
  List<SongModel> _mySongs = [];
  bool _isMusicMinimized = false;
  bool _isMusicPlaying = false;
  bool _showFloatingMusicList = false;
  bool _showYoutubePlayer = false;

  bool _canCleanMessages() {
    return _currentUserRole == 'owner' || _currentUserRole == 'manager';
  }

  Future<void> _openMusicPlayer(BuildContext context) async {
    Navigator.pop(context);
    if (_currentUserRole == "owner" || _currentUserRole == "manager" || _currentUserRole == "admin") {
      final result = await Navigator.push<List<SongModel>>(
        context,
        MaterialPageRoute(builder: (_) => MyMusicPage(initialSongs: _mySongs)),
      );
      if (result != null && result.isNotEmpty && mounted) {
        setState(() {
          _mySongs = result;
          _showMusicPlayer = true;
          _isMusicMinimized = false;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Only Owner, Manager, and Admin can play music"), backgroundColor: Colors.redAccent));
    }
  }

void _cleanRoomMessages(BuildContext context) {
    if (_canCleanMessages()) {
      setState(() {
        _roomMessages.clear();
      });
      Navigator.pop(context);
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only Owner and Manager can clean messages'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }
  @override
  void initState() {
    super.initState();
    _fetchMicCount();
    _saveToHistory();
    _joinRoomAsMember();
    _fetchRoomVisitorsAndMembers();
    _setupVisitorRealtime();
    _loadCurrentUserRole();
    _fetchRoomData();
// _loadMessages();
    _setupMessageRealtime();
  }

  @override
  void dispose() {
    _visitorChannel?.unsubscribe();
    _messageChannel?.unsubscribe();
    _voiceService.disconnect();
    super.dispose();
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

  Future<void> _saveToHistory() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      final existing = await Supabase.instance.client
          .from('room_history')
          .select('id')
          .eq('user_id', userId)
          .eq('room_id', widget.roomId)
        .gte('created_at', _roomEntryTime.toIso8601String())
          .maybeSingle();

      if (existing != null) {
        await Supabase.instance.client
            .from('room_history')
            .update({'visited_at': DateTime.now().toIso8601String()})
            .eq('id', existing['id']);
      } else {
        await Supabase.instance.client.from('room_history').insert({
          'user_id': userId,
          'room_id': widget.roomId,
          'visited_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      print('History save error: $e');
    }
  }


  int? _mySeatNumber;
  Map<int, Map<String, dynamic>> _seatMembers = {};
  final VoiceCallService _voiceService = VoiceCallService();
  bool _isVoiceConnected = false;   // কোন মাইকে বসেছে (1-20 বা null)
  String _myName = 'YOU';
  String _myAvatarUrl = '';
  int _micCount = 5;
  bool _isRoomMuted = false;
  bool _micMuted = false;
  bool _noiseReduction = true;
  bool _mountEffect = true;
  bool _giftEffect = true;
  bool _rocketEffect = true;
  bool _textOn = true;
  String _giftTarget = 'All guest on seat';
  int _giftCount = 1;
  String _giftTab = 'Gift';
  int _selectedGiftIndex = 0;
  int _giftCoinsBalance = 0;

  // === Role লোড করা ===
  Future<void> _loadCurrentUserRole() async {
    try {
      if (widget.isHost) {
        if (mounted) setState(() => _currentUserRole = 'owner');
        return;
      }
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final response = await Supabase.instance.client
          .from('room_members')
          .select('role')
          .eq('user_id', userId)
          .eq('room_id', widget.roomId)
          .maybeSingle();
      if (response != null && response['role'] != null) {
        if (mounted) setState(() => _currentUserRole = response['role']);
      } else {
        if (mounted) setState(() => _currentUserRole = 'member');
      }
    } catch (e) {
      print('Role load error: $e');
      if (mounted) setState(() => _currentUserRole = 'member');
    }
  }


  ImageProvider? _roomThemeBackground() {
    if (_roomTheme.trim().isEmpty) return null;
    final t = _roomTheme.trim();
    if (t.startsWith('http')) return NetworkImage(t);
    if (t.startsWith('assets/')) return AssetImage(t);
    if (t.startsWith('them')) return AssetImage('assets/room_themes/$t.jpg');
    return AssetImage('assets/room_themes/$t.jpg');
  }

  DecorationImage? _roomBackgroundDecoration() {
    final themeBg = _roomThemeBackground();
    if (themeBg != null) {
      return DecorationImage(
        image: themeBg,
        fit: BoxFit.cover,
        colorFilter: const ColorFilter.mode(Colors.black26, BlendMode.darken),
      );
    }
    if (_roomCoverImage.startsWith('http')) {
      return DecorationImage(
        image: NetworkImage(_roomCoverImage),
        fit: BoxFit.cover,
        colorFilter: const ColorFilter.mode(Colors.black26, BlendMode.darken),
      );
    }
    return null;
  }

  Future<void> _fetchRoomData() async {
    try {
      final data = await Supabase.instance.client
          .from('rooms')
          .select('name, cover_image, room_number, mic_count, description, country, theme')
          .eq('id', widget.roomId)
          .maybeSingle();
      if (data != null && mounted) {
        setState(() {
          _roomName = (data['name'] ?? widget.roomName).toString();
          _roomCoverImage = (data['cover_image'] ?? '').toString();
          _roomNumber = (data['room_number'] ?? '').toString();
          _announcement = (data['description'] ?? '').toString();
          _roomCountry = (data['country'] ?? '').toString();
      _roomTheme = (data['theme'] ?? '').toString();
          final mc = data['mic_count'];
          if (mc is int) _micCount = mc;
          else if (mc != null) _micCount = int.tryParse(mc.toString()) ?? 5;
        });
      }
    } catch (e) {
      print('Room data error: $e');
    }
  }

  Future<void> _fetchRoomMembers() async {
    try {
      final members = await Supabase.instance.client
          .from('room_members')
          .select('user_id, seat_number, users(name, avatar_url)')
          .eq('room_id', widget.roomId)
          .not('seat_number', 'is', null);
      if (members is List && mounted) {
        final map = <int, Map<String, dynamic>>{};
        for (final m in members) {
          final seat = m['seat_number'];
          if (seat is int) map[seat] = Map<String, dynamic>.from(m);
        }
        setState(() => _seatMembers = map);
      }
    } catch (e) {
      print('Fetch room members error: $e');
    }
  }

  RealtimeChannel? _messageChannel;

  Future<void> _sendMessage(String text) async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await Supabase.instance.client.from('room_messages').insert({
        'room_id': widget.roomId,
        'user_id': userId,
        'message': text,
      });
    } catch (e) {
      print('Send message error: $e');
    }
  }

  Future<void> _loadMessages() async {
    try {
      final data = await Supabase.instance.client
          .from('room_messages')
          .select('id, user_id, message, created_at, users(name, avatar_url)')
          .eq('room_id', widget.roomId)
          .order('created_at', ascending: false)
          .limit(100);
      if (mounted) {
        setState(() {
          _roomMessages = (data as List).map((m) => RoomMessage(
            id: m['id'].toString(),
            userId: m['user_id'].toString(),
            userName: (m['users']?['name'] ?? 'User').toString(),
            userAvatar: (m['users']?['avatar_url'] ?? '').toString(),
            text: m['message'].toString(),
            createdAt: DateTime.parse(m['created_at'].toString()),
          )).toList();
        });
      }
    } catch (e) {
      print('Load messages error: $e');
    }
  }

  void _setupMessageRealtime() {
    _messageChannel = Supabase.instance.client
        .channel('room_messages_${widget.roomId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'room_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_id',
            value: widget.roomId,
          ),
          callback: (payload) async {
                final m = payload.newRecord;
                if (m != null) {
                  final uid = (m["user_id"] ?? "").toString();
                  final txt = (m["message"] ?? "").toString();
                  final mid = (m["id"] ?? "").toString();
                  final cAt = DateTime.tryParse((m["created_at"] ?? "").toString()) ?? DateTime.now();
                  String uname = "User";
                  String uavatar = "";
                  if (uid.isNotEmpty) {
                    try {
                      final u = await Supabase.instance.client
                          .from("users")
                          .select("name, avatar_url")
                          .eq("id", uid)
                          .maybeSingle();
                      if (u != null) {
                        uname = (u["name"] ?? "User").toString();
                        uavatar = (u["avatar_url"] ?? "").toString();
                      }
                    } catch (_) {}
                  }
                  final newMsg = RoomMessage(
                    id: mid,
                    userId: uid,
                    userName: uname,
                    userAvatar: uavatar,
                    text: txt,
                    createdAt: cAt,
                  );
                  if (mounted) {
                    setState(() {
                      _roomMessages.add(newMsg);
                    });
                  }
                }
          },
        )
        .subscribe();
  }

  // === মাইক সিটে ট্যাপ করলে ===
  Future<void> _onSeatTap(int seatNumber, bool isSeatEmpty) async {
    if (!isSeatEmpty) return;

    // যদি এই seat এ নিজে بالفই বসে থাকি → নামব
    if (_mySeatNumber == seatNumber) {
      setState(() => _mySeatNumber = null);
      try {
        final uid = Supabase.instance.client.auth.currentUser?.id;
        if (uid != null) {
          await Supabase.instance.client.from('room_members')
            .update({'seat_number': null})
            .eq('user_id', uid)
            .eq('room_id', widget.roomId);
          await _fetchRoomMembers();
        }
      } catch (e) {
        print('Seat clear error: $e');
      }
      return;
    }

    // Owner / Admin / Manager হলে popup মেনু
    if (_currentUserRole == 'owner' ||
        _currentUserRole == 'admin' ||
        _currentUserRole == 'manager') {
      _showSeatOptionsMenu(seatNumber);
    } else {
      // Member / নতুন ইউজার → সরাসরি মাইকে বসবে
      _takeSeat(seatNumber);
    }
  }

  // === মাইকে বসা (আসল প্রোফাইল + নাম লোড) ===
  Future<void> _takeSeat(int seatNumber) async {
    setState(() => _mySeatNumber = seatNumber);

    // নিজের নাম + avatar লোড
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final user = await Supabase.instance.client
          .from('users')
          .select('name, avatar_url')
          .eq('id', userId)
          .maybeSingle();
      if (user != null && mounted) {
        setState(() {
          _myName = user['name'] ?? 'YOU';
          _myAvatarUrl = user['avatar_url'] ?? '';
        });
      }
    } catch (e) {
      print('Load my profile error: $e');
    }
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid != null) {
        final joined = await _voiceService.connect(
          roomName: widget.roomId,
          userId: uid.toString(),
          userName: _myName,
        );
        if (mounted) {
          setState(() => _isVoiceConnected = joined);
          if (!joined) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Voice failed: ${VoiceCallService.lastError}'),
                duration: const Duration(seconds: 6),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Voice join error: $e');
    }
    // Update seat_number in Supabase
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid != null) {
        await Supabase.instance.client.from('room_members')
          .update({'seat_number': seatNumber})
          .eq('user_id', uid)
          .eq('room_id', widget.roomId);
        await _fetchRoomMembers();
      }
    } catch (e) {
      print('Seat update error: $e');
    }
  }

  // === Popup Menu (আপনার ছবির মতো ৫টা অপশন) ===
  void _showSeatOptionsMenu(int seatNumber) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _seatOption('Take the mic', () {
              Navigator.pop(context);
              _takeSeat(seatNumber);
            }),
            _seatOption('Lock the mic', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Mic locked')),
              );
            }),
            _seatOption('Close the mic of seat', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Seat closed')),
              );
            }),
            _seatOption('Invite to the mic', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Invite feature coming soon')),
              );
            }),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  alignment: Alignment.center,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ).then((_) { if (mounted) _fetchMicCount(); });
  }

  Widget _seatOption(String label, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  // === Visitor & Active Member state ===
  int _visitorCount = 0;
  List<Map<String, dynamic>> _visitorUsers = [];
  List<Map<String, dynamic>> _activeMembers = [];
  RealtimeChannel? _visitorChannel;

  // রুমে ঢুকলে member হিসেবে join করা (ইতিমধ্যে থাকলে ignore)
  Future<void> _joinRoomAsMember() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      final existing = await Supabase.instance.client
          .from('room_members')
          .select('id')
          .eq('user_id', userId)
          .eq('room_id', widget.roomId)
          .maybeSingle();
      if (existing == null) {
        await Supabase.instance.client.from('room_members').insert({
          'user_id': userId,
          'room_id': widget.roomId,
          'role': widget.isHost ? 'owner' : 'member',
          'joined_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      print('Join room error: $e');
    }
  }

  // Visitor count (room_history) + Active members এর avatar (room_members) একসাথে আনা
  Future<void> _fetchRoomVisitorsAndMembers() async {
    try {
      // ১. মোট ভিজিটর (room_history থেকে unique user_id)
      final history = await Supabase.instance.client
          .from('room_history')
          .select('user_id, visited_at')
          .eq('room_id', widget.roomId)
          .order('visited_at', ascending: false);

      final visitorIds = (history as List)
          .map((h) => h['user_id'])
          .whereType<String>()
          .toSet()
          .toList();

      List<Map<String, dynamic>> visitorUsers = [];
      if (visitorIds.isNotEmpty) {
        final users = await Supabase.instance.client
            .from('users')
            .select('id, name, avatar_url, user_id_number')
            .inFilter('id', visitorIds);
        visitorUsers = List<Map<String, dynamic>>.from(users);
      }

      // ২. একটিভ মেম্বার (room_members থেকে)
      final members = await Supabase.instance.client
          .from('room_members')
          .select('user_id')
          .eq('room_id', widget.roomId);

      final memberIds = (members as List)
          .map((m) => m['user_id'])
          .whereType<String>()
          .toSet()
          .toList();

      List<Map<String, dynamic>> activeUsers = [];
      if (memberIds.isNotEmpty) {
        final users = await Supabase.instance.client
            .from('users')
            .select('id, name, avatar_url, user_id_number')
            .inFilter('id', memberIds);
        activeUsers = List<Map<String, dynamic>>.from(users);
      }

      if (mounted) {
        setState(() {
          _visitorCount = visitorIds.length;
          _visitorUsers = visitorUsers;
          _activeMembers = activeUsers;
        });
      }
    } catch (e) {
      print('Error fetching visitors/members: $e');
    }
  }

  // রিয়েল-টাইম আপডেট (room_history ও room_members এ পরিবর্তন এলে)
  void _setupVisitorRealtime() {
    try {
      _visitorChannel = Supabase.instance.client
          .channel('room_visitors_${widget.roomId}')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'room_history',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'room_id',
              value: widget.roomId,
            ),
            callback: (payload) {
              _fetchRoomVisitorsAndMembers();
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'room_members',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'room_id',
              value: widget.roomId,
            ),
            callback: (payload) {
              _fetchRoomVisitorsAndMembers();
              _fetchRoomMembers();
            },
          )
          .subscribe();

    Supabase.instance.client
        .channel('rooms_${widget.roomId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'rooms',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: widget.roomId,
          ),
          callback: (payload) {
            final newRow = payload.newRecord;
              final themeVal = newRow['theme'];
              if (themeVal != null && mounted) {
                setState(() => _roomTheme = themeVal.toString());
              }
            final mc = newRow['mic_count'];
            if (mc != null && mounted) {
              final newCount = mc is int ? mc : int.tryParse(mc.toString()) ?? _micCount;
              if (newCount != _micCount) {
                setState(() => _micCount = newCount);
              }
            }
          },
        )
        .subscribe();

    } catch (e) {
      print('Realtime setup error: $e');
    }
  }

  // Visitor count এ ট্যাপ করলে সব ভিজিটরের লিস্ট দেখাবে
  void _showVisitorsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        height: 420,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people, color: Colors.greenAccent),
                const SizedBox(width: 8),
                Text(
                  'Room Visitors ($_visitorCount)',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _visitorUsers.isEmpty
                  ? const Center(
                      child: Text('No visitors yet',
                          style: TextStyle(color: Colors.grey)),
                    )
                  : ListView.builder(
                      itemCount: _visitorUsers.length,
                      itemBuilder: (_, i) {
                        final v = _visitorUsers[i];
                        final hasAvatar =
                            (v['avatar_url'] ?? '').toString().startsWith('http');
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.white.withOpacity(0.2),
                            backgroundImage:
                                hasAvatar ? NetworkImage(v['avatar_url']) : null,
                            child: hasAvatar
                                ? null
                                : const Icon(Icons.person, color: Colors.white),
                          ),
                          title: Text(v['name'] ?? 'User',
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Text('ID: ${v['user_id_number'] ?? v['id']}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ).then((_) { if (mounted) _fetchMicCount(); });
  }

  void _showEmojiMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return DefaultTabController(
          length: 2,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.30,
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
                            child: Lottie.asset('assets/emoji${index + 1}.json', errorBuilder: (c,e,s)=>const Icon(Icons.emoji_emotions, color: Colors.white)),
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
                            child: Lottie.asset('assets/premium${index + 1}.json', errorBuilder: (c,e,s)=>const Icon(Icons.star, color: Colors.amber)),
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
    ).then((_) { if (mounted) _fetchMicCount(); });
  }


  void _showSoundEffectSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sound & Effect',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _soundIconToggle(
                    icon: _micMuted ? Icons.mic_off : Icons.mic,
                    label: 'Mic',
                    active: !_micMuted,
                    onTap: () {
                      setState(() => _micMuted = !_micMuted);
                      setSheetState(() {});
                    },
                  ),
                  const SizedBox(width: 24),
                  _soundIconToggle(
                    icon: _noiseReduction ? Icons.graphic_eq : Icons.volume_off,
                    label: 'Noise Reduction',
                    active: _noiseReduction,
                    onTap: () {
                      setState(() => _noiseReduction = !_noiseReduction);
                      setSheetState(() {});
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 6),
              _soundToggle('Mount Effect', _mountEffect, (v) {
                setState(() => _mountEffect = v);
                setSheetState(() {});
              }),
              _soundToggle('Gift Effect', _giftEffect, (v) {
                setState(() => _giftEffect = v);
                setSheetState(() {});
              }),
              _soundToggle('Rocket effect', _rocketEffect, (v) {
                setState(() => _rocketEffect = v);
                setSheetState(() {});
              }),
              _soundToggle('Text on', _textOn, (v) {
                setState(() => _textOn = v);
                setSheetState(() {});
              }, subtitle: 'Allow users to send messages.'),
            ],
          ),
        ),
      ),
    ).then((_) { if (mounted) _fetchMicCount(); });
  }

  Widget _soundIconToggle({required IconData icon, required String label, required bool active, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? Colors.white.withOpacity(0.08) : Colors.transparent,
            ),
            child: Icon(icon, color: active ? Colors.white : const Color(0xFFE040FB), size: 26),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _soundToggle(String title, bool value, ValueChanged<bool> onChanged, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 12)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 10)),
                ],
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFFE040FB),
              activeTrackColor: const Color(0xFF7B1FA2),
            ),
          ),
        ],
      ),
    );
  }


  static const List<String> _giftTabs = ['Gift', 'Activity', 'Couple', 'Rebate', 'Honor', 'SVIP', 'Country', 'Celebrity'];
  static const List<Map<String, dynamic>> _demoGifts = [
    {'name': 'Enigma Ring', 'price': 666666, 'tag': '3D'},
    {'name': 'Peacock', 'price': 20000, 'tag': ''},
    {'name': 'Star', 'price': 400, 'tag': ''},
    {'name': 'Dollar Rain', 'price': 9999, 'tag': '3D'},
    {'name': 'Happy clown', 'price': 200000, 'tag': '3D'},
    {'name': 'Eid Lamp', 'price': 1000, 'tag': ''},
    {'name': 'airplane', 'price': 10000, 'tag': ''},
    {'name': 'Bouquet', 'price': 600, 'tag': ''},
  ];
  static const List<int> _giftCounts = [1, 7, 17, 77, 111, 555, 777, 999, 7777];

  Future<void> _loadGiftBalance() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final data = await Supabase.instance.client
          .from('users')
          .select('coins')
          .eq('id', userId)
          .maybeSingle();
      if (data != null && mounted) {
        final c = data['coins'];
        setState(() => _giftCoinsBalance = c is int ? c : int.tryParse((c ?? '0').toString()) ?? 0);
      }
    } catch (e) {
      print('Gift balance load error: $e');
    }
  }

  Future<void> _sendGift() async {
    final g = _demoGifts[_selectedGiftIndex];
    final price = g['price'] as int;
    final total = price * _giftCount;
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    if (_giftCoinsBalance < total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient coins'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    try {
      // 1. Deduct coins from sender
      final newSenderCoins = _giftCoinsBalance - total;
      await Supabase.instance.client
          .from('users')
          .update({'coins': newSenderCoins})
          .eq('id', userId);

      // 2. Find recipients
      List<String> recipientIds = [];
      if (_giftTarget == 'All guest on seat') {
        // Get room members (they're on seat members) — or use current room members
        final members = await Supabase.instance.client
            .from('room_members')
            .select('user_id')
            .eq('room_id', widget.roomId);
        if (members is List) {
          recipientIds = members
              .map((m) => m['user_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty && id != userId)
              .toList();
        }
      } else {
        // All guest online — use room_members as well (all users in room)
        final members = await Supabase.instance.client
            .from('room_members')
            .select('user_id')
            .eq('room_id', widget.roomId);
        if (members is List) {
          recipientIds = members
              .map((m) => m['user_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty && id != userId)
              .toList();
        }
      }

      // 3. Add 50% diamonds to each recipient
      final halfDiamonds = (total ~/ 2);
      for (final rid in recipientIds) {
        try {
          final r = await Supabase.instance.client
              .from('users')
              .select('diamonds')
              .eq('id', rid)
              .maybeSingle();
          if (r != null) {
            final cur = r['diamonds'] is int
                ? r['diamonds'] as int
                : int.tryParse((r['diamonds'] ?? '0').toString()) ?? 0;
            await Supabase.instance.client
                .from('users')
                .update({'diamonds': cur + halfDiamonds})
                .eq('id', rid);
          }
        } catch (e) {
          print('Recipient update error ($rid): $e');
        }
      }

      if (mounted) {
        setState(() => _giftCoinsBalance = newSenderCoins);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sent $_giftCount x ${g['name']} — coins deducted')),
        );
      }
    } catch (e) {
      print('Gift send error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  void _showGiftSheet(BuildContext context) {
    _loadGiftBalance();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            height: MediaQuery.of(ctx).size.height * 0.50,
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.monetization_on, color: Color(0xFFD4AF37), size: 20),
                      const SizedBox(width: 6),
                      Text('$_giftCoinsBalance', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () {},
                        child: const Text('Recharge>', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _giftTabs.length,
                    itemBuilder: (_, i) {
                      final t = _giftTabs[i];
                      final sel = _giftTab == t;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _giftTab = t);
                          setSheetState(() {});
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(t, style: TextStyle(color: sel ? Colors.white : Colors.white38, fontSize: 14, fontWeight: sel ? FontWeight.bold : FontWeight.w500)),
                              const SizedBox(height: 4),
                              Container(width: sel ? 24 : 0, height: 2, color: const Color(0xFFE040FB)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4, mainAxisSpacing: 12, crossAxisSpacing: 10, childAspectRatio: 0.78,
                    ),
                    itemCount: _demoGifts.length,
                    itemBuilder: (_, i) {
                      final g = _demoGifts[i];
                      final sel = _selectedGiftIndex == i;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedGiftIndex = i);
                          setSheetState(() {});
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white.withOpacity(0.04),
                            border: Border.all(color: sel ? const Color(0xFFD4AF37) : Colors.transparent, width: 1.5),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Center(
                                  child: Container(
                                    width: 50, height: 50,
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF4A148C).withOpacity(0.5)),
                                    child: const Icon(Icons.card_giftcard, color: Color(0xFFD4AF37), size: 26),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(g['name'], style: const TextStyle(color: Colors.white, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.monetization_on, color: Color(0xFFD4AF37), size: 10),
                                  const SizedBox(width: 2),
                                  Text('${g['price']}', style: const TextStyle(color: Colors.white54, fontSize: 10)),
                                ],
                              ),
                              const SizedBox(height: 4),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: const BorderRadius.vertical(top: Radius.circular(14))),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: GestureDetector(
                          onTap: () async {
                            final sel = await showModalBottomSheet<String>(
                              context: ctx,
                              backgroundColor: const Color(0xFF2A2438),
                              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(14))),
                              builder: (c) => Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(Icons.person, color: Color(0xFFE040FB)),
                                    title: const Text('All guest on seat', style: TextStyle(color: Colors.white)),
                                    onTap: () => Navigator.pop(c, 'All guest on seat'),
                                  ),
                                  ListTile(
                                    leading: const Icon(Icons.home, color: Color(0xFFE040FB)),
                                    title: const Text('All guest online', style: TextStyle(color: Colors.white)),
                                    onTap: () => Navigator.pop(c, 'All guest online'),
                                  ),
                                ],
                              ),
                            );
                            if (sel != null) {
                              setState(() => _giftTarget = sel);
                              setSheetState(() {});
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24)),
                            child: Row(
                              children: [
                                const Text('To ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                Expanded(child: Text(_giftTarget, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                                const Icon(Icons.keyboard_arrow_up, color: Colors.white54, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          final RenderBox? box = ctx.findRenderObject() as RenderBox?;
final Offset pos = box != null ? box.localToGlobal(Offset.zero) : Offset.zero;
final Size sz = box?.size ?? Size.zero;
final sel = await showMenu<int>(
  context: ctx,
  color: const Color(0xFF1E1E1E),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
    side: const BorderSide(color: Colors.white24, width: 0.8),
  ),
  position: RelativeRect.fromLTRB(
    pos.dx + sz.width / 2 - 35,
    pos.dy - 230,
    pos.dx + sz.width / 2 + 35,
    pos.dy,
  ),
  items: _giftCounts.map((c) => PopupMenuItem<int>(
    value: c,
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Center(
      child: Text(
        '$c',
        style: TextStyle(
          color: _giftCount == c ? const Color(0xFFD4AF37) : Colors.white70,
          fontSize: 12,
          fontWeight: _giftCount == c ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    ),
  )).toList(),
);
if (sel != null) {
                            setState(() => _giftCount = sel);
                            setSheetState(() {});
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white24)),
                          child: Row(
                            children: [
                              Text('$_giftCount', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_up, color: Colors.white54, size: 16),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () async {
                          await _sendGift();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)])),
                          child: const Text('Send', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).then((_) { if (mounted) _fetchMicCount(); });
  }

  void _showGamesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black.withOpacity(0.6),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final List<Map<String, dynamic>> games = [
          {'name': 'Royal Food Wheel', 'icon': 'assets/game_royal_food_wheel.png'},
          {'name': 'SeaFood', 'icon': 'assets/game_seafood.png'},
          {'name': 'Fruit Game', 'icon': 'assets/game_fruit.png'},
          {'name': 'Carrom', 'icon': 'assets/game_carrom.png'},
          {'name': 'Snakes & Ladders', 'icon': 'assets/game_snakes_ladders.png'},
          {'name': 'Ludo', 'icon': 'assets/game_ludo.png'},
          {'name': 'Chess', 'icon': 'assets/game_chess.png'},
          {'name': 'Lucky 77', 'icon': 'assets/game_lucky77.png'},
        ];
        return Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Games', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: games.length,
                itemBuilder: (context, index) {
                  final g = games[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      if (index == 7) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const Lucky77Game()));
                      } else if (index >= 3) {
                        final names = ['Carrom', 'Snakes & Ladders', 'Ludo', 'Chess'];
                        final htmls = ['assets/games/carrom_game.html', 'assets/games/snakes_ladders.html', 'assets/games/ludo_game.html', 'assets/games/chess_game.html'];
                        Navigator.push(context, MaterialPageRoute(builder: (_) => WebGameScreen(title: names[index - 3], htmlPath: htmls[index - 3])));
                      } else if (index == 1) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const SeafoodWheelGame()));
                      } else if (index == 2) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const FruitGame()));
                      } else {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const RoyalFoodWheelGame()));
                      }
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(),
                          child: Image.asset(g['icon'] as String, width: 56, height: 56),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          g['name'] as String,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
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
          {'name': 'Broadcast', 'icon': 'assets/icons/new_broadcast.png', 'isAsset': true, 'color': Colors.blueAccent},
          {'name': 'Gathering', 'icon': 'assets/icons/new_gathering.png', 'isAsset': true, 'color': Colors.green},
          {'name': 'Wheel', 'icon': 'assets/icons/new_wheel.png', 'isAsset': true, 'color': Colors.purpleAccent},
          {'name': 'Mora', 'icon': 'assets/icons/new_mora.png', 'isAsset': true, 'color': Colors.orange},
          {'name': 'Treasure', 'icon': 'assets/icons/new_treasure.png', 'isAsset': true, 'color': Colors.pinkAccent},
          {'name': 'Music', 'icon': 'assets/icons/new_music.png', 'isAsset': true, 'color': Colors.amber},
          {'name': 'Room PK', 'icon': 'assets/icons/new_room_pk.png', 'isAsset': true, 'color': Colors.redAccent},
          {'name': 'PK', 'icon': 'assets/icons/new_pk.png', 'isAsset': true, 'color': Colors.blue},
          {'name': 'Calculator', 'icon': 'assets/icons/new_calculator.png', 'isAsset': true, 'color': Colors.amberAccent},
          {'name': 'Video', 'icon': 'assets/icons/new_video.png', 'isAsset': true, 'color': Colors.lightBlue},
          {'name': 'Clean', 'icon': 'assets/icons/new_clean.png', 'isAsset': true, 'color': Colors.orangeAccent},
        ];

        return Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Party Tools', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 15, childAspectRatio: 0.9,
                ),
                itemCount: tools.length,
                itemBuilder: (context, index) {
                  var tool = tools[index];
              return GestureDetector(onTap: () { if (tool["name"] == "Broadcast") { showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => const BroadcastSheet()); } else if (tool["name"] == "Clean") { _cleanRoomMessages(context); } else if (tool["name"] == "Music") { _openMusicPlayer(context); } else if (tool["name"] == "Video") { if (_currentUserRole == "owner" || _currentUserRole == "manager" || _currentUserRole == "admin") { Navigator.pop(context);
        setState(() {
          _showYoutubePlayer = true;
        }); } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Only Owner, Manager, and Admin can play video"), backgroundColor: Colors.redAccent)); } } else if (tool["name"] == "Wheel") { if (_currentUserRole == "owner" || _currentUserRole == "manager" || _currentUserRole == "admin") { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Wheel game coming soon"))); } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Only Owner, Manager, and Admin can do this"), backgroundColor: Colors.redAccent)); } } else { if (_currentUserRole == "owner" || _currentUserRole == "manager" || _currentUserRole == "admin") { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${tool["name"]} coming soon"))); } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Only Owner, Manager, and Admin can do this"), backgroundColor: Colors.redAccent)); } } }, child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(),
                        child: tool['isAsset'] == true
                            ? Image.asset(tool['icon'], width: 56, height: 56)
                            : Icon(tool['icon'], color: tool['color'], size: 56),
                      ),
                      const SizedBox(height: 2),
                      Text(tool['name'], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                ),
              );
                },
              ),
            ],
          ),
        );
      },
    ).then((_) { if (mounted) _fetchMicCount(); });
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
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
                child: Container(color: const Color(0xFF2A1454).withOpacity(0.85)),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB39DDB).withOpacity(0.9),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)]
                            ),
                            child: const Icon(Icons.call_received, color: Colors.white, size: 50),
                          ),
                          const SizedBox(height: 10),
                          const Text('Keep', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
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
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)]
                            ),
                            child: const Icon(Icons.power_settings_new, color: Colors.white, size: 50),
                          ),
                          const SizedBox(height: 10),
                          const Text('Exit', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) _minimizeRoom(context);
      },
      child: Scaffold(
      body: Stack(
      children: [
            if (_showFloatingMusicList) Positioned(left: 30, right: 30, top: 220, child: Center(child: FloatingMusicList(onClose: () { setState(() { _showFloatingMusicList = false; }); }, onOpenPlayer: () { setState(() { _showFloatingMusicList = false; _isMusicMinimized = false; }); }))),
        // === চ্যাট সিস্টেম (Stack-এর ভেতরে Positioned) ===
        Positioned(
          bottom: 60, // নিচের বাটনগুলোর ঠিক উপরে
          left: 0,
          right: 0,
                            child: ChatSystem(autoFocus: false, onSendMessage: (msg) { _sendMessage(msg); }),
        ),
        // === চ্যাট সিস্টেম শেষ ===
          Container(
            decoration: BoxDecoration(
              image: _roomBackgroundDecoration() ??
                  const DecorationImage(
                    image: AssetImage('assets/room_default_bg.png'),
                    fit: BoxFit.cover,
                  ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.6)),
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RoomInfoScreen(roomId: widget.roomId, roomName: _roomName, coverImage: _roomCoverImage, announcement: _announcement, country: _roomCountry)),
                      ).then((_) { _fetchRoomData(); _fetchMicCount(); });
                            },
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.grey[700],
                          backgroundImage: _roomCoverImage.startsWith('http')
                              ? NetworkImage(_roomCoverImage) as ImageProvider
                              : null,
                          child: !_roomCoverImage.startsWith('http')
                              ? const Icon(Icons.person, color: Colors.white, size: 22)
                              : null,
                        ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_roomName.isEmpty ? '~ZODIAC~' : _roomName, style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
                              Text('ID: ${_roomNumber.isEmpty ? widget.roomId : _roomNumber}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              radius: 14,
                              child: IconButton(
                                icon: const Icon(Icons.keyboard_arrow_up,
                                    color: Colors.white, size: 15),
                                onPressed: () => _showRoomMenu(context),
                                padding: EdgeInsets.zero,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_activeMembers.isNotEmpty)
                                  Container(
                                    height: 32,
                                    constraints: const BoxConstraints(maxWidth: 260),
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: _activeMembers.length,
                                      itemBuilder: (context, i) {
                                        final m = _activeMembers[i];
                                        final hasAvatar = (m['avatar_url'] ?? '')
                                            .toString()
                                            .startsWith('http');
                                        return Padding(
                                          padding: const EdgeInsets.only(right: 4),
                                          child: CircleAvatar(
                                            radius: 14,
                                            backgroundColor:
                                                Colors.white.withOpacity(0.2),
                                            backgroundImage: hasAvatar
                                                ? NetworkImage(m['avatar_url'])
                                                : null,
                                            child: hasAvatar
                                                ? null
                                                : const Icon(Icons.person,
                                                    size: 14, color: Colors.white),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () => _showVisitorsSheet(context),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.graphic_eq,
                                            color: Colors.greenAccent, size: 13),
                                        const SizedBox(width: 4),
                                        Text(
                                          '$_visitorCount',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                    ],
                  ),
                ),

                // === মাইক সিট ও চ্যাট এরিয়া (স্ক্রলেবল) ===
                Expanded(
                  child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 30), // মাইকগুলোকে একটু নিচে নামানোর জন্য
                        // === ডাইনামিক মাইক সিট লেআউট (রেফারেন্স প্যাটার্ন) ===
ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: _micCount <= 5 ? 140 : (_micCount <= 10 ? 240 : 340),
          ),
          child: Column(children: _buildMicLayout()),
        ),

                        // ভবিষ্যতে এখানে আরও Row যোগ করলে মাইক বাড়বে এবং চ্যাট নিচে নামবে

                        // মাইক এবং চ্যাটের মাঝে সুন্দর দূরত্ব 
                        const SizedBox(height: 8),

                        // === চ্যাট এরিয়া ===
                        const SizedBox(height: 6), // লেখাটা নিচে নামানোর জন্য বড় ফাঁকা জায়গা
                  // === চ্যাট সিস্টেম (All/Chat হেডার সহ) ===
                                          const SizedBox(height: 10),

                  // === মেসেজ লিস্ট (রুমের স্ক্রিনে) ===
                Padding(
                  padding: const EdgeInsets.only(left: 20, bottom: 4),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: const Text(
                          "All",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () {},
                        child: const Text(
                          "Chat",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              // === চ্যাট মেসেজ লিস্ট ===
              if (_roomMessages.isNotEmpty)
                StatefulBuilder(
                  builder: (context, setChatState) {
                    double chatH = _chatExpanded
                        ? MediaQuery.of(context).size.height * 0.60
                        : 320;
                    return Align(alignment: Alignment.topCenter, child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setChatState(() {
                              _chatExpanded = !_chatExpanded;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Icon(
                              _chatExpanded
                                  ? Icons.keyboard_arrow_down
                                  : Icons.keyboard_arrow_up,
                              color: Colors.white70,
                              size: 24,
                            ),
                          ),
                        ),
                        Container(
                          height: chatH,
                          margin: const EdgeInsets.only(bottom: 80),
                          padding: const EdgeInsets.only(left: 20, right: 100),
                          child: ListView.builder(
                            reverse: true,
                            itemCount: _roomMessages.length,
                            itemBuilder: (context, index) {
                              return _buildPremiumMessage(index);
                            },
                          ),
                        ),
                      ],
                    ));
                  },
                ),

                      ],
                    ),
                  ),
                ),

                // === নিচের অ্যাকশন বার (সবসময় নিচে ফিক্সড) ===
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
                      _buildGlassIcon('assets/icons/new_grid.png', 24, onTap: () => _showPartyTools(context)),
                      GestureDetector(
                        onTap: () => setState(() => _isRoomMuted = !_isRoomMuted),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Opacity(
                              opacity: _isRoomMuted ? 0.45 : 1.0,
                              child: _buildGlassIcon('assets/icons/new_volume.png', 24),
                            ),
                            if (_isRoomMuted)
                              const Positioned(
                                right: 2,
                                child: Icon(Icons.close, color: Colors.white, size: 14),
                              ),
                          ],
                        ),
                      ),
                      _buildGlassIcon('assets/icons/new_wand.png', 24, onTap: () => _showSoundEffectSheet(context)),
                      _buildGlassIcon('assets/icons/new_chat.png', 24, onTap: () { showDialog(context: context, builder: (context) => ChatSystem(autoFocus: true, onSendMessage: (msg) { _sendMessage(msg); })); }),
                      if (_mySeatNumber != null)
                        _buildGlassIcon('assets/icons/new_emoji.png', 20, onTap: () => _showEmojiMenu(context)),
                      _buildGlassIcon('assets/icons/new_game.png', 28, onTap: () => _showGamesSheet(context)),
                      _buildGlassIcon('assets/icons/new_gift.png', 30, onTap: () => _showGiftSheet(context)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          if (_showMusicPlayer)
            Positioned(
              left: 10,
              bottom: 200,
              child: Offstage(
                offstage: _isMusicMinimized,
                child: MusicPlayerWidget(
                  songs: _mySongs,
                  onPlayingChanged: (playing) {
                    setState(() {
                      _isMusicPlaying = playing;
                    });
                  },
                  onMinimize: () {
                    setState(() {
                      _isMusicMinimized = true;
                    });
                  },
                  onClose: () {
                    setState(() {
                      _showMusicPlayer = false;
                      _isMusicMinimized = false;
                    });
                  },
                ),
              ),
            ),
          if (_showMusicPlayer && _isMusicMinimized)
            Positioned(
              left: 10,
              bottom: 200,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    _isMusicMinimized = false;
                  });
                },
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2C),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.purpleAccent, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 8,
                      )
                    ],
                  ),
                  child: _isMusicPlaying
                    ? const _EqualizerBars()
                    : const Icon(
                        Icons.music_note,
                        color: Colors.purpleAccent,
                        size: 26,
                      ),
                ),
              ),
            ),
            if (_showYoutubePlayer) Positioned(top: 0, left: 0, right: 0, height: 300, child: YoutubePlayerWidget(embedded: true, onClose: () { setState(() { _showYoutubePlayer = false; }); })),
          const BroadcastBanner(),
        ],
      ),
    ),
    );
  }

  
  void _minimizeRoom(BuildContext context) {
    FloatingRoomBubble.show(
      context: context,
      roomId: widget.roomId,
      roomName: widget.roomName,
      isHost: widget.isHost,
      avatarUrl: _roomCoverImage,
    );
    Navigator.of(context).pop();
  }

Widget _buildGlassIcon(String imagePath, double size, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.10),
          border: Border.all(color: Colors.white.withOpacity(0.28), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.55),
              blurRadius: 6,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
        ),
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


  List<Widget> _buildMicLayout() {
    final int count = _micCount;
    final List<Widget> rows = [];

  Widget seat(int seatNum) {
    final isMe = _mySeatNumber == seatNum;
    final member = _seatMembers[seatNum];
    String? avatarUrl;
    String name;
    bool active;
    if (isMe) {
      avatarUrl = _myAvatarUrl;
      name = _myName;
      active = true;
    } else if (member != null) {
      final userData = member['users'];
      avatarUrl = userData != null ? userData['avatar_url'] as String? : null;
      name = userData != null ? (userData['name'] ?? '$seatNum') : '$seatNum';
      active = true;
    } else {
      avatarUrl = null;
      name = '$seatNum';
      active = false;
    }
    return GestureDetector(
      onTap: () => _onSeatTap(seatNum, true),
      child: _buildSeat(avatarUrl, name, isActive: active),
    );
  }

    // Row with evenly spaced seats + horizontal padding so gaps look like reference
    Widget spacedRow(List<int> nums) {
      return Row(
        children: nums.map((n) => Expanded(child: Center(child: seat(n)))).toList(),
      );
    }

    if (count == 1) {
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(1)]));
    } else if (count == 2) {
      rows.add(spacedRow([1, 2]));
    } else if (count == 3) {
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(1)]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([2, 3]));
    } else if (count == 4) {
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(1)]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([2, 3]));
      rows.add(const SizedBox(height: 16));
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(4)]));
    } else if (count == 5) {
      rows.add(spacedRow([1, 2, 3]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([4, 5]));
    } else if (count == 6) {
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(1)]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([2, 3, 4, 5, 6]));
    } else if (count == 7) {
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(1)]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([2, 3, 4, 5]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([6, 7]));
    } else if (count == 8) {
      rows.add(spacedRow([1, 2, 3, 4]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([5, 6, 7, 8]));
    } else if (count == 9) {
      rows.add(spacedRow([1, 2, 3, 4]));
      rows.add(const SizedBox(height: 16));
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.center, children: [seat(5)]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([6, 7, 8, 9]));
    } else if (count == 10) {
      rows.add(spacedRow([1, 2, 3, 4, 5]));
      rows.add(const SizedBox(height: 16));
      rows.add(spacedRow([6, 7, 8, 9, 10]));
    } else {
      int topCount = count % 5;
      if (topCount == 0) topCount = 5;
      int fullRows = (count - topCount) ~/ 5;
      int seatNum = 1;
      List<int> topNums = [];
      for (int i = 0; i < topCount; i++) topNums.add(seatNum++);
      rows.add(spacedRow(topNums));
      for (int r = 0; r < fullRows; r++) {
        rows.add(const SizedBox(height: 16));
        List<int> rowNums = [];
        for (int i = 0; i < 5; i++) rowNums.add(seatNum++);
        rows.add(spacedRow(rowNums));
      }
    }
    return rows;
  }

  Widget _buildSeat(String? imagePath, String label, {bool isHost = false, bool isActive = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? Colors.purpleAccent
                    : Colors.white.withOpacity(0.10),
                image: (imagePath != null && imagePath.isNotEmpty)
                    ? DecorationImage(
                        image: imagePath.startsWith('http')
                            ? NetworkImage(imagePath) as ImageProvider
                            : AssetImage(imagePath) as ImageProvider,
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: imagePath == null
                  ? const Icon(Icons.mic_none, color: Colors.white38, size: 24)
                  : null,
            ),
            if (isHost)
              const Positioned(
                top: -8,
                child: Icon(Icons.military_tech, color: Colors.amber, size: 20),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.purpleAccent : Colors.white38,
            fontWeight: FontWeight.w300,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  void _showChatBox(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.30, // চ্যাট বক্সের উচ্চতা
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E2C), // ডার্ক থিম
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // টাইটেল
                const Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Text(
                    'Room Chat',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(color: Colors.grey, height: 1),
                // মেসেজ লিস্ট (স্ক্রলযোগ্য খালি অবস্থা)
                const Expanded(
                  child: Center(
                    child: Text(
                      'No messages yet. Start chatting!',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
                // ইনপুট বক্স
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.white, fontSize: 13), // ছোট ফন্ট
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: Colors.purpleAccent,
                        radius: 20,
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 18),
                          onPressed: () {
                            // মেসেজ পাঠানোর লজিক পরে ডাটাবেসের সাথে যোগ হবে
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).then((_) { if (mounted) _fetchMicCount(); });
  }

  Widget _buildPremiumMessage(int index) {
    final RoomMessage message = _roomMessages[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.grey[700],
                        backgroundImage: message.userAvatar.startsWith('http')
                            ? NetworkImage(message.userAvatar) as ImageProvider
                            : null,
                        child: !message.userAvatar.startsWith('http')
                            ? const Icon(Icons.person, color: Colors.white, size: 20)
                            : null,
                      ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                            message.userName.isEmpty ? 'User' : message.userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'ZODIA..',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'SVIP1',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '70',
                        style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '72',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message.text,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}


class _EqualizerBars extends StatefulWidget {
  const _EqualizerBars();
  @override
  State<_EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<_EqualizerBars>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        double bar(double phase) {
          final v = (t + phase) % 1.0;
          return 8 + 14 * (0.5 + 0.5 * (1 - (2 * v - 1).abs()));
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(width: 3, height: bar(0.0), decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 2),
            Container(width: 3, height: bar(0.33), decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 2),
            Container(width: 3, height: bar(0.66), decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(2))),
          ],
        );
      },
    );
  }
}
