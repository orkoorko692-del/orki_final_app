import 'package:flutter/material.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Widget _tile(IconData icon, String label, {Color? iconColor, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? Colors.grey, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(color: Colors.black87, fontSize: 15))),
            const Icon(Icons.chevron_right, color: Colors.black26, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8A4FFF),
        title: const Text('Account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.white),
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _tile(Icons.facebook, 'Facebook', iconColor: Colors.grey),
          _tile(Icons.g_mobiledata, 'Google', iconColor: Colors.redAccent),
          _tile(Icons.snapchat, 'Snapchat', iconColor: Colors.grey),
          _tile(Icons.phone_iphone, 'Phone', iconColor: Colors.grey),
          _tile(Icons.email, 'Email', iconColor: Colors.grey),
          _tile(Icons.wechat, 'Wechat', iconColor: Colors.grey),
          Container(height: 4, color: const Color(0xFFF3F7FB)),
          _tile(Icons.delete_outline, 'Delete account', iconColor: Colors.grey),
        ],
      ),
    );
  }
}
