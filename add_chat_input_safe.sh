#!/bin/bash

cat << 'PYEOF' > add_input.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. "All / Chat" এর Row শেষ হওয়ার পরের অংশটুকু খুঁজে বের করা (লাইন ৩৭৬)
# আমরা Row শেষ হওয়ার পরের সেই নির্দিষ্ট প্যাটার্নটি খুঁজব
old_block = """              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                'Welcome to Orki. Please respect each other and chat in a decent manner.',"""

# ২. নতুন ব্লক (TextField + Welcome text)
new_block = """              ),
            ),
            
            // === চ্যাট ইনপুট বক্স ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15), // স্বচ্ছ কাঁচের মতো
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Say something...',
                          hintStyle: TextStyle(color: Colors.grey, fontSize: 12),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.send, color: Colors.purpleAccent, size: 20),
                      onPressed: () {
                        // মেসেজ পাঠানোর লজিক এখানে বসবে
                      },
                    ),
                  ],
                ),
              ),
            ),
            // === ইনপুট বক্স শেষ ===

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Text(
                'Welcome to Orki. Please respect each other and chat in a decent manner.',"""

# ৩. রিপ্লেস করা
if old_block in content:
    content = content.replace(old_block, new_block)
    print("Success! Added inline TextField safely above the welcome text.")
else:
    print("Warning: Could not find the exact block. Please check the code structure.")

with open(file_path, 'w') as f:
    f.write(content)
PYEOF

python add_input.py

# ৪. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Safely added inline chat TextField below All/Chat label"
git push origin main

echo "Done! Check GitHub Actions."
