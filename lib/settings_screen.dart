import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _roomPassword = '';

  @override
  void initState() {
    super.initState();
    _loadRoomPassword();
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
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                return Container(
                  color: Colors.grey[800],
                  child: Center(
                    child: Text('Theme ${index + 1}', style: const TextStyle(color: Colors.white)),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showMicSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Select Number of Mics', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            height: 200,
            width: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 20,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: const TextStyle(color: Colors.white)),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Setting',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          _buildProfileHeader(),
          _buildDivider(),
          GestureDetector(
                onTap: () => _showTextEditDialog(context, 'Change Room Name', '~ZODIAC~'),
                child: _buildSettingsItem('Room Name', '~ZODIAC~'),
              ),
          _buildDivider(),
          GestureDetector(
                onTap: () => _showTextEditDialog(context, 'Change Announcement', 'Welcome'),
                child: _buildSettingsItem('Announcement', 'Welcome'),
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
                onTap: () => _showThemeSelectionDialog(context),
                child: _buildSettingsItem('Theme', '', showArrow: true),
              ),
          _buildDivider(),
          GestureDetector(
                onTap: () => _showMicSelectionDialog(context),
                child: _buildSettingsItem('Number of Mic', '15'),
              ),
          _buildDivider(),
          _buildSettingsItem('Dice Count', '3'),
          _buildDivider(),
          GestureDetector(
                onTap: () => _showTextEditDialog(context, 'Change Membership Fee', '0'),
                child: _buildSettingsItem('Membership Fee', '0'),
              ),
          _buildDivider(),
          _buildSwitchItem('Only room members can enter', true),
          _buildDivider(),
          _buildSwitchItem('Permission to take the mic of guest', false),
          _buildDivider(),
          _buildSwitchItem('Send emojis to the chatting area', false),
          _buildDivider(),
          _buildSettingsItem('Guest send text level', 'Not allow'),
          _buildDivider(),
          _buildSettingsItem('Blocked List', '', showArrow: true),
          _buildDivider(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Profile',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: AssetImage('assets/room_icon.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(String title, String value, {bool showArrow = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          Row(
            children: [
              Text(
                value,
                style: const TextStyle(color: Colors.grey, fontSize: 15),
              ),
              if (showArrow) ...[
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchItem(String title, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
          Switch(
            value: value,
            onChanged: (val) {},
            activeColor: Colors.green,
            inactiveTrackColor: Colors.grey[800],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.grey[800], height: 1, thickness: 1);
  }
}
