#!/bin/bash

cat << 'PYEOF' > add_chat_ui.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. চ্যাট বাটনে onTap যোগ করা (যদি আগে থেকে না থাকে)
old_icon_pattern = r"_buildGlassIcon\('assets/room_bottom_chat\.png',\s*26\),"
new_icon_pattern = r"_buildGlassIcon('assets/room_bottom_chat.png', 26, onTap: () => _showChatBox(context)),"

if old_icon_pattern in content:
    content = re.sub(old_icon_pattern, new_icon_pattern, content)
    print("Chat icon onTap added.")
else:
    print("Chat icon already has onTap or not found.")

# ২. _showChatBox ফাংশনটি তৈরি করা (শুধুমাত্র UI, কোনো ডাটাবেস নেই)
if "_showChatBox(" not in content:
    chat_box_function = """
  void _showChatBox(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.45, // চ্যাট বক্সের উচ্চতা
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E2C), // ডার্ক থিম
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // টাইটেল
                const Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Text(
                    'Room Chat',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(color: Colors.grey, height: 1),
                // মেসেজ লিস্ট (স্ক্রলযোগ্য খালি অবস্থা)
                const Expanded(
                  child: Center(
                    child: Text(
                      'No messages yet. Start chatting!',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ),
                ),
                // ইনপুট বক্স
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          style: const TextStyle(color: Colors.white, fontSize: 13), // ছোট ফন্ট
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundColor: Colors.purpleAccent,
                        radius: 20,
                        child: IconButton(
                          icon: const Icon(Icons.send, color: Colors.white, size: 18),
                          onPressed: () {
                            // মেসেজ পাঠানোর লজিক পরে ডাটাবেসের সাথে যোগ হবে
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
"""
    # ফাইলের শেষে ফাংশনটি যোগ করা
    last_brace_index = content.rfind('}')
    if last_brace_index != -1:
        content = content[:last_brace_index] + chat_box_function + content[last_brace_index:]

with open(file_path, 'w') as f:
    f.write(content)

print("Chat UI successfully added!")
PYEOF

python add_chat_ui.py

# ৩. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Added Chat UI layout only for structure ready"
git push origin main

echo "Done! Check GitHub Actions."
