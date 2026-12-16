import 'package:flutter/material.dart';

class ProfilePlaceholderPage extends StatelessWidget {
  final String title;
  const ProfilePlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8A4FFF),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Colors.black26),
            const SizedBox(height: 12),
            Text('$title — Coming soon',
                style: const TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
