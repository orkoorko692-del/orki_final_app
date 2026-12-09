import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _messageNotification = true;
  bool _privacyToggle = true;
  bool _showAvatar = false;
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Setting', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          _buildSection([_buildListTile('Account', onTap: () {})]),
          _buildSection([
            _buildSwitchTile('Message Notification', _messageNotification, (val) => setState(() => _messageNotification = val)),
            _buildListTile('Received Gift notification', trailing: const Text('Off', style: TextStyle(color: Colors.grey)), onTap: () {}),
          ]),
          _buildSection([
            _buildSwitchTile('Only the people you followed can go after you', _privacyToggle, (val) => setState(() => _privacyToggle = val)),
            _buildSwitchTile('Show user avatar on the room list', _showAvatar, (val) => setState(() => _showAvatar = val)),
          ]),
          _buildSection([
            _buildSwitchTile('Dark Mode', _isDarkMode, (val) => setState(() => _isDarkMode = val)),
          ]),
          _buildSection([_buildListTile('Blocked List', onTap: () {})]),
          _buildSection([
            _buildListTile('Clear Cache', onTap: () {}),
            _buildListTile('About', onTap: () {}),
          ]),
          const SizedBox(height: 20),
          Center(child: TextButton(onPressed: () {}, child: const Text('Exit', style: TextStyle(color: Colors.red, fontSize: 16)))),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
      child: Column(children: children),
    );
  }

  Widget _buildListTile(String title, {Widget? trailing, VoidCallback? onTap}) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 15)),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 15)),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.green,
    );
  }
}
