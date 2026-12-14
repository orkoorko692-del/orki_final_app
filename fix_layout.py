import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. Column থেকে ChatSystem সরানো
content = content.replace("const ChatSystem(),\n", "")

# ২. Stack-এর children: [ এর ঠিক পরে Positioned বসানো
# আমরা 'body: Stack(' খুঁজে বের করব এবং 'children: [' এর পরের অংশে Positioned বসাব
old_stack = "body: Stack(\n      children: ["
new_stack = """body: Stack(
      children: [
        // === চ্যাট সিস্টেম (Stack-এর ভেতরে Positioned) ===
        Positioned(
          bottom: 60, // নিচের বাটনগুলোর ঠিক উপরে
          left: 0,
          right: 0,
          child: ChatSystem(focusNode: _chatFocusNode),
        ),
        // === চ্যাট সিস্টেম শেষ ==="""

if old_stack in content:
    content = content.replace(old_stack, new_stack)
    print("Success! ChatSystem moved to Stack with Positioned.")
else:
    # যদি স্পেসিং ভিন্ন হয়, তবে রেজেক্স দিয়ে চেষ্টা
    content = re.sub(r"body: Stack\(\s*children: \[", new_stack, content)
    print("Tried regex replacement for Stack.")

with open(file_path, 'w') as f:
    f.write(content)
