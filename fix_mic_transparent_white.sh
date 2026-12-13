#!/bin/bash

cat << 'PYEOF' > fix_mic_bg.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. আমরা _buildSeat ফাংশনের ভেতরের CircleAvatar-এর backgroundColor খুঁজব
# এবং সেটাকে স্বচ্ছ সাদা (Colors.white.withOpacity(0.2)) করে দেব।
# এখানে isActive শব্দটা বাদ দিয়ে দিচ্ছি, যাতে আর কোনো এরর না হয়।

# Regex দিয়ে CircleAvatar এর ভেতরের backgroundColor লাইনটা খোঁজা
pattern = r"(CircleAvatar\([\s\S]*?backgroundColor:\s*)([^,]+)(,)"
replacement = r"\1Colors.white.withOpacity(0.2)\3"

# ফাইলের ভেতরে প্রথম যে CircleAvatar (মাইকের) পাওয়া যাবে, শুধু সেটার backgroundColor পরিবর্তন হবে
content = re.sub(pattern, replacement, content, count=1)

# ২. বাইরের Container-এর বর্ডারটা হালকা সাদা করা (যদি থাকে)
content = re.sub(r"border:\s*Border\.all\(color:\s*Colors\.[a-zA-Z0-9_.]+(?:\.withOpacity\([^)]+\))?,\s*width:\s*[0-9.]+\),", 
                 "border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),", content)

# ৩. গ্লো (boxShadow) রিমুভ করা
content = re.sub(r"boxShadow:\s*\[BoxShadow\([^\]]+\)\],", "boxShadow: [],", content)

with open(file_path, 'w') as f:
    f.write(content)

print("Mic background changed to transparent white successfully!")
PYEOF

python fix_mic_bg.py

# ৪. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Changed mic background to transparent white glass"
git push origin main

echo "Done! Check GitHub Actions."
