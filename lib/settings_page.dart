import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _msgNotif = true;
  bool _giftNotif = true;
  bool _sayHi = false;
  bool _onlyFollowed = false;
  bool _hiddenStatus = false;
  bool _darkMode = false;

  Widget _switchTile(String label, bool value, ValueChanged<bool> onChanged) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 15))),
          Switch(
            value: value,
            activeColor: const Color(0xFF8A4FFF),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _arrowTile(String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 15))),
            const Icon(Icons.chevron_right, color: Colors.black38),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(height: 8, color: const Color(0xFFF3F7FB));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8A4FFF),
        title: const Text('Setting', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.white),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _arrowTile('Account'),
          _divider(),
          _switchTile('Message Notification', _msgNotif, (v) => setState(() => _msgNotif = v)),
          _divider(),
          _switchTile('Received Gift notification', _giftNotif, (v) => setState(() => _giftNotif = v)),
          _divider(),
          _switchTile('SayHi Function', _sayHi, (v) => setState(() => _sayHi = v)),
          _divider(),
          _switchTile('Only the people you followed can go after you', _onlyFollowed, (v) => setState(() => _onlyFollowed = v)),
          _divider(),
          _switchTile('Hidden in-room status', _hiddenStatus, (v) => setState(() => _hiddenStatus = v)),
          _divider(),
          _switchTile('Dark Mode', _darkMode, (v) => setState(() => _darkMode = v)),
          _divider(),
          _arrowTile('Add-friend level requirements'),
          _divider(),
          _arrowTile('Blocked List'),
          _divider(),
          _arrowTile('Clear Cache'),
          _divider(),
          _arrowTile('Invitation'),
          _divider(),
          _arrowTile('About'),
          _divider(),
          InkWell(
            onTap: () {},
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: const Center(
                child: Text('Switch account', style: TextStyle(color: Colors.black87, fontSize: 15)),
              ),
            ),
          ),
          _divider(),
          InkWell(
            onTap: () {},
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: const Center(
                child: Text('Exit', style: TextStyle(color: Colors.redAccent, fontSize: 15)),
              ),
            ),
          ),
          _divider(),
        ],
      ),
    );
  }
}
