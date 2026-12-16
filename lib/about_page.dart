import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Widget _tile(String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 14))),
            const Icon(Icons.chevron_right, color: Colors.black26, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(height: 6, color: const Color(0xFFF3F7FB));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8A4FFF),
        title: const Text('About', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.white),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Column(
              children: const [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFF8A4FFF),
                  child: Icon(Icons.mic, color: Colors.white, size: 44),
                ),
                SizedBox(height: 10),
                Text('Orki Voice Party V1.0.0', style: TextStyle(color: Colors.black87, fontSize: 13)),
              ],
            ),
          ),
          _divider(),
          _tile('Terms of Service'),
          _divider(),
          _tile('Privacy Policy'),
          _divider(),
          _tile('Copyright Policy'),
          _divider(),
          _tile('Community Guidelines'),
          _divider(),
          _tile('Check New Version'),
          _divider(),
          _tile('Network Test'),
          _divider(),
          _tile('Rate Us'),
          _divider(),
          _tile('Official Website'),
          _divider(),
        ],
      ),
    );
  }
}
