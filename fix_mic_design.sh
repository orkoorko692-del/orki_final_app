#!/bin/bash

cat << 'PYEOF' > update_mic_ui.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. Container এর width এবং height বাড়ানো (৪৫ থেকে ৬৫)
content = content.replace("width: 45,", "width: 65,")
content = content.replace("height: 45,", "height: 65,")

# ২. CircleAvatar এর radius বাড়ানো (১৯ থেকে ২৮)
content = content.replace("radius: 19,", "radius: 28,")

# ৩. বর্ডার রিমুভ করা (Border.all লাইনটি ট্রান্সপারেন্ট করে দেওয়া)
content = content.replace("border: Border.all(color: isActive ? Colors.purpleAccent : Colors.amber, width: 2),", 
                          "border: Border.all(color: Colors.transparent, width: 0),")

# ৪. ব্যাকগ্রাউন্ড কালার আয়নার মতো স্বচ্ছ করা (Colors.black45 থেকে Colors.white.withOpacity(0.1))
content = content.replace("backgroundColor: isActive ? Colors.purpleAccent : Colors.black45,", 
                          "backgroundColor: isActive ? Colors.purpleAccent.withOpacity(0.3) : Colors.white.withOpacity(0.1),")

with open(file_path, 'w') as f:
    f.write(content)

print("Mic sizes increased, golden border removed, and background made transparent!")
PYEOF

python update_mic_ui.py

# ৫. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Updated mic design: bigger size, transparent background, no golden border"
git push origin main

echo "Done! Check GitHub Actions."
