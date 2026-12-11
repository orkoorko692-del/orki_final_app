import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);


  void _showEditRoomNameDialog(BuildContext context) {
    final TextEditingController _controller = TextEditingController(text: "~ZODIAC~"); // Placeholder
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Change Room Name', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter new room name",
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
                // Here we will eventually update Supabase
                print('New name: ${_controller.text}');
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
            ),
          ],
        );
      },
    );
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
                // Here we will eventually update Supabase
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
          _buildSettingsItem('Room Name', '~ZODIAC~'),
          _buildDivider(),
          _buildSettingsItem('Announcement', 'Welcome'),
          _buildDivider(),
          _buildSettingsItem('Automatic Welcome', 'Welcome to my room wish you hav...'),
          _buildDivider(),
          _buildSettingsItem('Theme', '', showArrow: true),
          _buildDivider(),
          _buildSettingsItem('Number of Mic', '15'),
          _buildDivider(),
          _buildSettingsItem('Dice Count', '3'),
          _buildDivider(),
          _buildSettingsItem('Membership Fee', '0'),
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
    return GestureDetector(
      onTap: () {
        if (title == 'Room Name') {
          _showEditRoomNameDialog(context);
        }
      },
      child: Padding(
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
