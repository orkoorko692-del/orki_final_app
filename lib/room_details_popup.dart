import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'settings_screen.dart';

class RoomDetailsPopup extends StatefulWidget {
  final String roomId;
  final bool isHost;

  const RoomDetailsPopup({
    Key? key,
    required this.roomId,
    this.isHost = false,
  }) : super(key: key);

  @override
  State<RoomDetailsPopup> createState() => _RoomDetailsPopupState();
}

class _RoomDetailsPopupState extends State<RoomDetailsPopup> {
  String _currentUserRole = 'member';
  bool _loading = true;
  String _roomName = '';
  String _roomCoverImage = '';
  String _roomNumber = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUserRole();
    _fetchRoomData();
  }

  Future<void> _fetchRoomData() async {
    try {
      final data = await Supabase.instance.client
          .from('rooms')
          .select('name, cover_image, room_number')
          .eq('id', widget.roomId)
          .maybeSingle();
      if (data != null && mounted) {
        setState(() {
          _roomName = (data['name'] ?? '').toString();
          _roomCoverImage = (data['cover_image'] ?? '').toString();
          _roomNumber = (data['room_number'] ?? '').toString();
        });
      }
    } catch (e) {
      print('Room data error: $e');
    }
  }

  Future<void> _loadCurrentUserRole() async {
    try {
      if (widget.isHost) {
        if (mounted) {
          setState(() {
            _currentUserRole = 'owner';
            _loading = false;
          });
        }
        return;
      }
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final response = await Supabase.instance.client
          .from('room_members')
          .select('role')
          .eq('user_id', userId)
          .eq('room_id', widget.roomId)
          .maybeSingle();
      if (mounted) {
        setState(() {
          _currentUserRole = (response != null && response['role'] != null)
              ? response['role']
              : 'member';
          _loading = false;
        });
      }
    } catch (e) {
      print('Role load error: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _quitMyRole() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A2A),
        title: const Text('Quit my role', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to quit this room?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quit', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await Supabase.instance.client
          .from('room_members')
          .delete()
          .eq('user_id', userId)
          .eq('room_id', widget.roomId);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You have left the room')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to quit: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A).withOpacity(0.95), // ডার্ক ব্যাকগ্রাউন্ড
          borderRadius: BorderRadius.zero,
          border: Border.all(color: Colors.white12, width: 1),
        ),
        child: Column(
          children: [
            // === টপ সেকশন (প্রোফাইল ও আইডি) ===
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey[700],
                    backgroundImage: _roomCoverImage.startsWith('http')
                        ? NetworkImage(_roomCoverImage) as ImageProvider
                        : null,
                    child: !_roomCoverImage.startsWith('http')
                        ? const Icon(Icons.person, color: Colors.white, size: 30)
                        : null,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_roomName.isEmpty ? '~ZODIAC~' : _roomName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Row(
                          children: const [
                            Text('Member: 2421', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            SizedBox(width: 15),
                            Text('Follower: 494', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text('ID: ${_roomNumber.isEmpty ? widget.roomId : _roomNumber}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.refresh, color: Colors.white, size: 20), onPressed: () {}),
                      IconButton(icon: const Icon(Icons.more_horiz, color: Colors.white, size: 20), onPressed: () {}),
                    ],
                  )
                ],
              ),
            ),

            // === ট্যাব সেকশন ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Row(
                children: const [
                  Text('Profile', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(width: 20),
                  Text('Member', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(width: 20),
                  Text('Activity', style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // === মেইন কন্টেন্ট (স্ক্রলেবল) ===
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Announcement'),
                    const Padding(
                      padding: EdgeInsets.only(left: 10, bottom: 15),
                      child: Text('Welcome', style: TextStyle(color: Colors.white70)),
                    ),
                    
                    _buildSectionTitle('Country'),
                    const Padding(
                      padding: EdgeInsets.only(left: 10, bottom: 15),
                      child: Text('Bangladesh', style: TextStyle(color: Colors.white70)),
                    ),
                    
                    _buildSectionTitle('Level'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Padding(
                          padding: EdgeInsets.only(left: 10),
                          child: Text('LV 24', style: TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        Text('Rules >', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // প্রোগ্রেস বার
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: 0.6, // ডেমো ভ্যালু
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text('To upgrade : 36945672/320000000', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                    const SizedBox(height: 20),

                    _buildSectionTitle('Room Medal'),
                    const SizedBox(height: 10),
                    
                    // মেডেল গ্রিড
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        return _buildMedalPlaceholder((index + 1) * 30);
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // === নিচের বাটন ===
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.rocket_launch, color: Colors.white),
                      label: const Text('Top', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withOpacity(0.8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                    Expanded(
                      child: _loading
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : (_currentUserRole == 'owner' || _currentUserRole == 'manager')
                              ? ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                  MaterialPageRoute(builder: (_) => SettingsScreen(roomId: widget.roomId, initialRoomName: _roomName)),
                                ).then((_) => _fetchRoomData()).then((_) { if (mounted) Navigator.of(context).pop(true); });
                                  },
                                  icon: const Icon(Icons.settings, color: Colors.white),
                                  label: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent.withOpacity(0.8),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                )
                              : ElevatedButton.icon(
                                  onPressed: _quitMyRole,
                                  icon: const Icon(Icons.person_off, color: Colors.white),
                                  label: const Text('Quit my role', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.greenAccent.withOpacity(0.8),
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                    ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(width: 4, height: 16, color: Colors.greenAccent, margin: const EdgeInsets.only(right: 8)),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ডেমো মেডেল (পরে আপনি এখানে ছবি বসাতে পারবেন)
  Widget _buildMedalPlaceholder(int million) {
    return Column(
      children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.amber.withOpacity(0.2),
            border: Border.all(color: Colors.amber, width: 2),
            boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 5)],
          ),
          child: const Icon(Icons.military_tech, color: Colors.amber, size: 30),
        ),
        const SizedBox(height: 4),
        Text('${million}M', style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
