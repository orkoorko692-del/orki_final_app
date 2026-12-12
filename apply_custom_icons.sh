#!/bin/bash

cat << 'PYEOF' > final_fix.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. tools লিস্টের ভেতরের আইকনগুলো রিপ্লেস করা এবং isAsset: true যোগ করা
replacements = {
    "'icon': Icons.campaign": "'icon': 'assets/icons/broadcast.png', 'isAsset': true",
    "'icon': Icons.flag": "'icon': 'assets/icons/gathering.png', 'isAsset': true",
    "'icon': Icons.track_changes": "'icon': 'assets/icons/wheel.png', 'isAsset': true",
    "'icon': Icons.back_hand": "'icon': 'assets/icons/mora.png', 'isAsset': true",
    "'icon': Icons.card_giftcard": "'icon': 'assets/icons/treasure.png', 'isAsset': true",
    "'icon': Icons.music_note": "'icon': 'assets/icons/music.png', 'isAsset': true",
    "'icon': Icons.bolt": "'icon': 'assets/icons/room_pk.png', 'isAsset': true",
    "'icon': Icons.flash_on": "'icon': 'assets/icons/pk.png', 'isAsset': true",
    "'icon': Icons.calculate": "'icon': 'assets/icons/calculator.png', 'isAsset': true",
    "'icon': Icons.play_circle_fill": "'icon': 'assets/icons/video.png', 'isAsset': true",
    "'icon': Icons.cleaning_services": "'icon': 'assets/icons/clean.png', 'isAsset': true",
}

for old, new in replacements.items():
    content = content.replace(old, new)

# ২. child: Icon(tool['icon'], color: tool['color'], size: 40) কে কন্ডিশনাল করে দেওয়া
# আমরা একটু ফ্লেক্সিবল রেজেক্স ব্যবহার করছি যাতে স্পেসিংয়ের সমস্যা না হয়
pattern = r"child:\s*Icon\(\s*tool\['icon'\](?:\s*,\s*color:\s*tool\['color'\])?(?:\s*,\s*size:\s*\d+)?\s*\)"
new_widget = """child: tool['isAsset'] == true 
                        ? Image.asset(tool['icon'], width: 40, height: 40)
                        : Icon(tool['icon'], color: tool['color'], size: 40)"""

content = re.sub(pattern, new_widget, content)

with open(file_path, 'w') as f:
    f.write(content)

print("Success! Tools list updated and Icon widget converted to Image.asset.")
PYEOF

python final_fix.py

# ৩. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Finally fixed Party Tools custom icons with conditional rendering"
git push origin main

echo "Done! Check GitHub Actions."
