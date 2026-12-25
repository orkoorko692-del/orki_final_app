import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'membership_fee_screen.dart';
import 'mic_count_screen.dart';
import 'room_theme_screen.dart';

class SettingsScreen extends StatefulWidget {
  final String? roomId;
  final String? initialRoomName;
  const SettingsScreen({Key? key, this.roomId, this.initialRoomName}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _roomPassword = '';
  String _announcement = "";
  int _micCount = 15;
  int _membershipFee = 0;
  bool _isLocked = false;
  bool _allowGuestMic = false;
  bool _allowEmojis = false;
  String _guestTextLevel = 'not_allow';
  String _roomName = '';

  @override
  void initState() {
    super.initState();
    _roomName = widget.initialRoomName ?? '';
    _loadRoomPassword();
    _loadRoomName();
  }

  Future<void> _loadRoomName() async {
    try {
    _loadAnnouncement();
    _loadMembershipFee();
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        final data = await Supabase.instance.client
            .from('rooms')
            .select('name')
            .eq('id', widget.roomId!)
            .maybeSingle();
        if (data != null && mounted) {
          setState(() => _roomName = (data['name'] ?? '').toString());
        }
        return;
      }
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final data = await Supabase.instance.client
          .from('rooms')
          .select('name')
          .eq('host_id', userId)
          .eq('is_active', true)
          .maybeSingle();
      if (data != null && mounted) {
        setState(() => _roomName = (data['name'] ?? '').toString());
      }
    } catch (e) {
      print('Load room name error: $e');
    }
  }

  Future<void> _loadRoomPassword() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final data = await Supabase.instance.client
          .from('rooms')
          .select('password')
          .eq('host_id', userId)
          .eq('is_active', true)
          .maybeSingle();
      if (data != null && mounted) {
        setState(() => _roomPassword = (data['password'] ?? '').toString());
      }
    } catch (e) {
      print('Load password error: $e');
    }
  }

  Future<void> _showRoomNameDialog(BuildContext context) async {
    final controller = TextEditingController(text: _roomName);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C3E),
        title: const Text('Change Room Name', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter room name',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client
            .from('rooms')
            .update({'name': result})
            .eq('id', widget.roomId!);
      } else {
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) return;
        await Supabase.instance.client
            .from('rooms')
            .update({'name': result})
            .eq('host_id', userId)
            .eq('is_active', true);
      }
      if (mounted) {
        setState(() => _roomName = result);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Room name updated')),
        );
      }
    } catch (e) {
      print('Save room name error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update room name')),
        );
      }
    }
  }


  Future<void> _loadMembershipFee() async {
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        final data = await Supabase.instance.client
            .from('rooms')
            .select('membership_fee')
            .eq('id', widget.roomId!)
            .maybeSingle();
        if (data != null && mounted) {
          setState(() => _membershipFee = (data['membership_fee'] ?? 0) is int
              ? (data['membership_fee'] ?? 0)
              : int.tryParse((data['membership_fee'] ?? '0').toString()) ?? 0);
        }
      }
        final data2 = await Supabase.instance.client
            .from('rooms')
            .select('is_locked, allow_guest_mic, allow_emojis, guest_text_level')
            .eq('id', widget.roomId!)
            .maybeSingle();
        if (data2 != null && mounted) {
          setState(() {
            _isLocked = data2['is_locked'] == true;
            _allowGuestMic = data2['allow_guest_mic'] == true;
            _allowEmojis = data2['allow_emojis'] == true;
            _guestTextLevel = (data2['guest_text_level'] ?? 'not_allow').toString();
          });
        }

    } catch (e) {
      print('Load membership fee error: $e');
    }
  }

  Future<void> _openMembershipFee() async {
    final res = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => MembershipFeeScreen(roomId: widget.roomId, initialFee: _membershipFee)),
    );
    if (res != null && mounted) setState(() => _membershipFee = res);
  }


  Future<void> _updateIsLocked(bool v) async {
    setState(() => _isLocked = v);
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client.from('rooms').update({'is_locked': v}).eq('id', widget.roomId!);
      }
    } catch (e) { print('Update is_locked error: $e'); }
  }

  Future<void> _updateAllowGuestMic(bool v) async {
    setState(() => _allowGuestMic = v);
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client.from('rooms').update({'allow_guest_mic': v}).eq('id', widget.roomId!);
      }
    } catch (e) { print('Update allow_guest_mic error: $e'); }
  }

  Future<void> _updateAllowEmojis(bool v) async {
    setState(() => _allowEmojis = v);
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client.from('rooms').update({'allow_emojis': v}).eq('id', widget.roomId!);
      }
    } catch (e) { print('Update allow_emojis error: $e'); }
  }

  Future<void> _showGuestTextLevelDialog() async {
    final options = ['not_allow', 'text', 'text_pic'];
    final labels = ['Not allow', 'Text', 'Text + Picture'];
    final idx = options.indexOf(_guestTextLevel);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C3E),
        title: const Text('Guest send text level', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(options.length, (i) => ListTile(
            title: Text(labels[i], style: const TextStyle(color: Colors.white)),
            trailing: idx == i ? const Icon(Icons.check, color: Color(0xFFE040FB)) : null,
            onTap: () => Navigator.pop(ctx, options[i]),
          )),
        ),
      ),
    );
    if (result == null) return;
    setState(() => _guestTextLevel = result);
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client.from('rooms').update({'guest_text_level': result}).eq('id', widget.roomId!);
      }
    } catch (e) { print('Update guest_text_level error: $e'); }
  }

  void _showTextEditDialog(BuildContext context, String title, String initialValue) {
    final TextEditingController _controller = TextEditingController(text: initialValue);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter new value",
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                print('New value: ${_controller.text}');
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showRoomPasswordDialog(BuildContext context) async {
    final controller = TextEditingController(text: _roomPassword);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C3E),
        title: const Text('Room Password', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter password (empty to remove)',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
          ),
        ],
      ),
    );
    if (result == null) return;
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await Supabase.instance.client
          .from('rooms')
          .update({'password': result.isEmpty ? null : result})
          .eq('host_id', userId)
          .eq('is_active', true);
      if (mounted) {
        setState(() => _roomPassword = result);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.isEmpty ? 'Password removed' : 'Password saved')),
        );
      }
    } catch (e) {
      print('Save password error: $e');
    }
  }

  void _showThemeSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Select Theme', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            height: 200,
            width: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
              itemCount: 1,
              itemBuilder: (context, index) {
                return const Icon(Icons.palette, color: Colors.white);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader() {
    return const SizedBox(height: 60);
  }

  Widget _buildDivider() {
    return const Divider(color: Colors.white24);
  }

  Widget _buildSettingsItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
          Row(
            children: [
              Text(value, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        leading: const Icon(Icons.arrow_back_ios, color: Colors.white),
        title: const Text(
          'Setting',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          _buildProfileHeader(),
          _buildDivider(),
          GestureDetector(
            onTap: () => _showRoomNameDialog(context),
            child: _buildSettingsItem('Room Name', _roomName.isEmpty ? '~ZODIAC~' : _roomName),
          ),
          _buildDivider(),
          GestureDetector(
            onTap: () => _showAnnouncementDialog(context),
            child: _buildSettingsItem('Announcement', _announcement.isEmpty ? 'Welcome' : _announcement),
          ),
          _buildDivider(),
          GestureDetector(
            onTap: () => _showRoomPasswordDialog(context),
            child: _buildSettingsItem(
              'Room Password',
              _roomPassword.isEmpty ? 'Not set' : '••••••',
            ),
          ),
          _buildDivider(),
          GestureDetector(
            onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => RoomThemeScreen(roomId: widget.roomId))); },
            child: _buildSettingsItem('Theme', ''),
          ),
          _buildDivider(),
          GestureDetector(
              onTap: () async {
                final res = await Navigator.push<int>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MicCountScreen(roomId: widget.roomId, initialCount: _micCount),
                  ),
                );
                if (res != null && mounted) {
                  setState(() => _micCount = res);
                  Navigator.of(context).pop(res);
                }
              },
              child: _buildSettingsItem('Number of Mic', '${_micCount}'),
            ),
          _buildDivider(),
          _buildSettingsItem('Dice Count', '3'),
          _buildDivider(),
          GestureDetector(
              onTap: _openMembershipFee,
              child: _buildSettingsItem('Membership Fee', '$_membershipFee'),
            ),
          _buildDivider(),
          _buildDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(child: Text('Only room members can enter', style: TextStyle(color: Colors.white, fontSize: 13))),
                Switch(value: _isLocked, onChanged: _updateIsLocked, activeColor: const Color(0xFFE040FB), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
              ],
            ),
          ),
          _buildDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(child: Text('Permission to take the mic of guest', style: TextStyle(color: Colors.white, fontSize: 13))),
                Switch(value: _allowGuestMic, onChanged: _updateAllowGuestMic, activeColor: const Color(0xFFE040FB), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
              ],
            ),
          ),
          _buildDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(child: Text('Send emojis to the chatting area', style: TextStyle(color: Colors.white, fontSize: 13))),
                Switch(value: _allowEmojis, onChanged: _updateAllowEmojis, activeColor: const Color(0xFFE040FB), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
              ],
            ),
          ),
          _buildDivider(),
          GestureDetector(
            onTap: _showGuestTextLevelDialog,
            child: _buildSettingsItem('Guest send text level', _guestTextLevel == 'not_allow' ? 'Not allow' : (_guestTextLevel == 'text' ? 'Text' : 'Text + Picture')),
          ),
          _buildDivider(),
        ],
      ),
    );
  }

  Future<void> _loadAnnouncement() async {
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        final data = await Supabase.instance.client
            .from('rooms')
            .select('description')
            .eq('id', widget.roomId!)
            .maybeSingle();
        if (data != null && mounted) {
          setState(() => _announcement = (data['description'] ?? '').toString());
        }
      }
    } catch (e) {
      print('Load announcement error: $e');
    }
  }

  Future<void> _showAnnouncementDialog(BuildContext context) async {
    final controller = TextEditingController(text: _announcement.isEmpty ? 'Welcome' : _announcement);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C3E),
        title: const Text('Change Announcement', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Enter announcement',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
          ),
        ],
      ),
    );
    if (result == null) return;
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client
            .from('rooms')
            .update({'description': result})
            .eq('id', widget.roomId!);
      }
      if (mounted) {
        setState(() => _announcement = result);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement updated')),
        );
      }
    } catch (e) {
      print('Save announcement error: $e');
    }
  }

  Widget _buildSwitchItem(String title, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15))),
          Switch(value: value, onChanged: (v) {}, activeColor: Colors.greenAccent),
        ],
      ),
    );
  }
}
