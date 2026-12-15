path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# Positioned-এর ভেতরের ChatSystem(autoFocus: true, শুধু এই একটি জায়গায় false করি
old_block = """        Positioned(
          bottom: 60, // নিচের বাটনগুলোর ঠিক উপরে
          left: 0,
          right: 0,
          child: ChatSystem(autoFocus: true, onSendMessage: (msg) { setState(() { _roomMessages.add(msg); }); }),
        ),"""

new_block = """        Positioned(
          bottom: 60, // নিচের বাটনগুলোর ঠিক উপরে
          left: 0,
          right: 0,
          child: ChatSystem(autoFocus: false, onSendMessage: (msg) { setState(() { _roomMessages.add(msg); }); }),
        ),"""

if old_block not in code:
    raise SystemExit("ERROR: Positioned+ChatSystem ব্লক পাওয়া যায়নি! (হোয়াইটস্পেস ভিন্ন হতে পারে)")

code = code.replace(old_block, new_block, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: রুমে ঢোকার সময়ের ChatSystem-এ autoFocus: false করা হয়েছে (মেসেজ আইকনেরটি অপরিবর্তিত)।")
