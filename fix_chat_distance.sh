#!/bin/bash

cat << 'PYEOF' > fix_distance.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. SizedBox(height: 200) এর মান কমিয়ে ২০ করা (যাতে চ্যাট বক্স মাইকের কাছে চলে আসে)
content = content.replace("const SizedBox(height: 200),", "const SizedBox(height: 20),")

# ২. চ্যাট বক্সের প্যাডিং ঠিক করা (একদম আগের মতোই রাখা হচ্ছে, শুধু নিচে একটু জায়গা দেওয়া হচ্ছে)
content = content.replace("padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),", 
                          "padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),")

with open(file_path, 'w') as f:
    f.write(content)

print("Success! Reduced the distance between mics and chat box.")
PYEOF

python fix_distance.py

# ৩. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Reduced gap between mics and chat box safely"
git push origin main

echo "Done! Check GitHub Actions."
