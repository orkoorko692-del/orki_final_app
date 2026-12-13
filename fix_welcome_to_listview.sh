#!/bin/bash

cat << 'PYEOF' > fix_welcome.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. পুরনো Welcome to Orki টেক্সট ব্লকটি খুঁজে বের করা
old_block = """Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Text(
                        'Welcome to Orki. Please respect each other and chat in a decent manner.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11, // আগে ছোট করা হলো
                          fontWeight: FontWeight.w500,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
                            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(-1, -1)),
                          ]
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),"""

# ২. নতুন স্ক্রলযোগ্য চ্যাট বক্স (ListView) তৈরি করা
# এটি স্ক্রিনের একটি নির্দিষ্ট অংশ দখল করবে এবং মেসেজগুলো উপরে স্ক্রল হবে
new_block = """Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Welcome to Orki. Please respect each other and chat in a decent manner.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),"""

# ৩. রিপ্লেস করা
if old_block in content:
    content = content.replace(old_block, new_block)
    print("Success! Welcome message moved into a scrollable ListView.")
else:
    # যদি স্পেসিং ভিন্ন হয়, তবে রেজেক্স দিয়ে চেষ্টা করা
    content = re.sub(r"Padding\(\s*padding:\s*const\s*EdgeInsets\.symmetric\(horizontal:\s*20,\s*vertical:\s*10\),\s*child:\s*Text\(\s*'Welcome to Orki\..*?\),\s*style:\s*const\s*TextStyle\(.*?\),\s*\),\s*\),", new_block, content, flags=re.DOTALL)
    print("Tried regex replacement for Welcome message.")

with open(file_path, 'w') as f:
    f.write(content)
PYEOF

python fix_welcome.py

# ৪. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Moved welcome message to a scrollable ListView for chat-like behavior"
git push origin main

echo "Done! Check GitHub Actions."
