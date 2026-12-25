import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'account_page.dart';
import 'blocked_list_page.dart';
import 'invitation_page.dart';
import 'about_page.dart';
import 'auth_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _msgNotif = prefs.getBool('msg_notif') ?? true;
      _giftNotif = prefs.getBool('gift_notif') ?? true;
      _sayHi = prefs.getBool('say_hi') ?? false;
      _onlyFollowed = prefs.getBool('only_followed') ?? false;
      _hiddenStatus = prefs.getBool('hidden_status') ?? false;
      _darkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  Future<void> _setPref(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  void _premiumToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Only for premium users'), backgroundColor: Colors.orangeAccent),
    );
  }

  void _clearCache() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('Are you sure you want to clear cache?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cache cleared'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _showLevelRequirementDialog() async {
    final prefs = await SharedPreferences.getInstance();
    final ctrl = TextEditingController(text: (prefs.getInt('friend_level') ?? 1).toString());
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Center(
          child: Text('Level requirement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Users need to reach the specified level to apply.',
                style: TextStyle(fontSize: 13, color: Colors.black87)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Level requirement',
                filled: true,
                fillColor: const Color(0xFFF2F4F8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () async {
                  final v = int.tryParse(ctrl.text.trim());
                  if (v != null && v >= 1) {
                    await prefs.setInt('friend_level', v);
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8A4FFF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 0,
                ),
                child: const Text('Confirm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  side: const BorderSide(color: Colors.black12),
                ),
                child: const Text('Cancel', style: TextStyle(color: Colors.black38)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _switchAccount() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  Future<void> _exitLogout() async {
    try {
      // 1. Sign out from Supabase
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      print('Supabase signOut error: $e');
    }
    try {
      // 2. Sign out from Google
      final googleSignIn = GoogleSignIn();
      if (await googleSignIn.isSignedIn()) {
        await googleSignIn.signOut();
      }
    } catch (e) {
      print('Google signOut error: $e');
    }
    try {
      // 3. Clear local session data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_avatar');
    } catch (e) {
      print('Prefs clear error: $e');
    }
    if (!mounted) return;
    // 4. Go to Auth screen, clear all back stack
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  Widget _switchTile(String label, bool value, ValueChanged<bool> onChanged, {bool locked = false}) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 13))),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              activeColor: const Color(0xFF8A4FFF),
              onChanged: (v) {
                if (locked) {
                  _premiumToast();
                } else {
                  onChanged(v);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _arrowTile(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 13))),
            const Icon(Icons.chevron_right, color: Colors.black26, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _centerTile(String label, {Color color = Colors.black87, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Center(child: Text(label, style: TextStyle(color: color, fontSize: 13))),
      ),
    );
  }

  Widget _divider() => Container(height: 3, color: const Color(0xFFF3F7FB));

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
          _arrowTile('Account', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountPage()));
          }),
          _divider(),
          _switchTile('Message Notification', _msgNotif, (v) {
            setState(() => _msgNotif = v);
            _setPref('msg_notif', v);
          }),
          _divider(),
          _switchTile('Received Gift notification', _giftNotif, (v) {
            setState(() => _giftNotif = v);
            _setPref('gift_notif', v);
          }),
          _divider(),
          _switchTile('SayHi Function', _sayHi, (v) {
            setState(() => _sayHi = v);
            _setPref('say_hi', v);
          }),
          _divider(),
          _switchTile('Only the people you followed can go after you', _onlyFollowed, (v) {
            setState(() => _onlyFollowed = v);
            _setPref('only_followed', v);
          }),
          _divider(),
          _switchTile('Hidden in-room status', _hiddenStatus, (v) {
            setState(() => _hiddenStatus = v);
            _setPref('hidden_status', v);
          }, locked: true),
          _divider(),
          _switchTile('Dark Mode', _darkMode, (v) {
            setState(() => _darkMode = v);
            _setPref('dark_mode', v);
          }),
          _divider(),
          _arrowTile('Add-friend level requirements', _showLevelRequirementDialog),
          _divider(),
          _arrowTile('Blocked List', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const BlockedListPage()));
          }),
          _divider(),
          _arrowTile('Clear Cache', _clearCache),
          _divider(),
          _arrowTile('Invitation', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const InvitationPage()));
          }),
          _divider(),
          _arrowTile('About', () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutPage()));
          }),
          _divider(),
          _centerTile('Switch account', onTap: _switchAccount),
          _divider(),
          _centerTile('Log out', color: Colors.redAccent, onTap: _exitLogout),
          _divider(),
        ],
      ),
    );
  }
}
