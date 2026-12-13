#!/bin/bash

cat << 'PYEOF' > replace_chat.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. "All / Chat" লেখার শুরু থেকে SizedBox(height: 10) পর্যন্ত অংশটুকু খুঁজে বের করা
old_block = """const SizedBox(height: 20), // লেখাটা নিচে নামানোর জন্য বড় ফাঁকা জায়গা
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                    child: Row(
                      children: const [
                        Text('All', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        SizedBox(width: 10),
                        Text('Chat', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Spacer(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),"""

# ২. নতুন ব্লক (শুধু ChatSystem)
new_block = """// === চ্যাট সিস্টেম (All/Chat হেডার সহ) ===
                  const ChatSystem(),"""

# ৩. রিপ্লেস করা
if old_block in content:
    content = content.replace(old_block, new_block)
    print("Success! Replaced All/Chat text with ChatSystem.")
else:
    print("Warning: Could not find the exact block. Please check the code structure.")

with open(file_path, 'w') as f:
    f.write(content)
PYEOF

python replace_chat.py
cat << 'EOF' > lib/chat_system.dart
import 'package:flutter/material.dart';

class ChatSystem extends StatefulWidget {
  const ChatSystem({Key? key}) : super(key: key);

  @override
  State<ChatSystem> createState() => _ChatSystemState();
}

class _ChatSystemState extends State<ChatSystem> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _messages = [
    "Welcome to Orki. Please respect each other and chat in a decent manner."
  ];

  void _sendMessage() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() {
        _messages.add(_controller.text.trim());
        _controller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // হেডার (All / Chat)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
            child: Row(
              children: [
                const Text('All', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Text('Chat', style: TextStyle(color: Colors.grey.withOpacity(0.8), fontSize: 12)),
                const Spacer(),
              ],
            ),
          ),
          // মেসেজ লিস্ট (স্ক্রলযোগ্য)
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 5),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _messages[index],
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                );
              },
            ),
          ),
          // ইনপুট বক্স
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: Colors.black.withOpacity(0.8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Say something...',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.purpleAccent, size: 20),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
