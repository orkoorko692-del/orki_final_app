import re

file_path = 'lib/room_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Insert the _showEmojiMenu function after _isOnMic = false;
if "_showEmojiMenu" not in content:
    func_code = """
  void _showEmojiMenu(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Emoji Menu"),
        content: const Text("Animated emojis will appear here."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }
"""
    content = content.replace("bool _isOnMic = false;", "bool _isOnMic = false;\n" + func_code)
    print("✅ Added _showEmojiMenu function!")

# 2. Make the Emoji button clickable by wrapping it with GestureDetector
# The button code is: Image.asset('assets/room_bottom_emoji.png', ...)
target_img = "Image.asset('assets/room_bottom_emoji.png', width: 40, height: 40, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.emoji_emotions, color: Colors.white, size: 40))"

if target_img in content and "GestureDetector(onTap: () => _showEmojiMenu(context), child: " + target_img not in content:
    wrapped_img = "GestureDetector(\n                        onTap: () => _showEmojiMenu(context),\n                        child: " + target_img + ",\n                      )"
    content = content.replace(target_img, wrapped_img)
    print("✅ Made Emoji button clickable!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
