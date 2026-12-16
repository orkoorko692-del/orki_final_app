import 'package:flutter/material.dart';

class BlockedListPage extends StatefulWidget {
  const BlockedListPage({super.key});
  @override
  State<BlockedListPage> createState() => _BlockedListPageState();
}

class _BlockedListPageState extends State<BlockedListPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF8A4FFF),
        title: const Text('Blocked List', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        leading: const BackButton(color: Colors.white),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: const Color(0xFFF2F4F8), borderRadius: BorderRadius.circular(24)),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Room ID/ User ID',
                  hintStyle: TextStyle(color: Colors.black54),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.black54, size: 20),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _tab = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: _tab == 0 ? const Color(0xFFF0E6FF) : const Color(0xFFF2F4F8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('User',
                        style: TextStyle(
                            color: _tab == 0 ? const Color(0xFF8A4FFF) : Colors.black54,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => setState(() => _tab = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: _tab == 1 ? const Color(0xFFF0E6FF) : const Color(0xFFF2F4F8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Room',
                        style: TextStyle(
                            color: _tab == 1 ? const Color(0xFF8A4FFF) : Colors.black54,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.inbox_outlined, size: 72, color: Colors.black26),
                  SizedBox(height: 8),
                  Text('Empty~', style: TextStyle(color: Colors.black38, fontSize: 14)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
