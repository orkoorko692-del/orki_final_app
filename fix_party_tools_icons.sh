#!/bin/bash

# ১. প্রথমে চেক করা ছবিগুলো assets ফোল্ডারে আছে কি না
echo "Checking if icons exist in assets/icons folder..."
ls -l assets/icons/

# ২. পাইথন স্ক্রিপ্ট তৈরি করা (শুধু room_screen.dart এর জন্য)
cat << 'PYEOF' > fix_icons.py
import re

file_path = 'lib/room_screen.dart'
try:
    with open(file_path, 'r') as f:
        content = f.read()

    # tools লিস্টের ভেতরে Icons.xxx কে assets/icons/xxx.png দিয়ে রিপ্লেস করা
    # আমরা আগের ভুলগুলো শুধরে এখানে সরাসরি স্ট্রিং বসিয়ে দিচ্ছি
    replacements = {
        "'icon': Icons.campaign": "'icon': 'assets/icons/broadcast.png'",
        "'icon': Icons.flag": "'icon': 'assets/icons/gathering.png'",
        "'icon': Icons.track_changes": "'icon': 'assets/icons/wheel.png'",
        "'icon': Icons.back_hand": "'icon': 'assets/icons/mora.png'",
        "'icon': Icons.card_giftcard": "'icon': 'assets/icons/treasure.png'",
        "'icon': Icons.music_note": "'icon': 'assets/icons/music.png'",
        "'icon': Icons.bolt": "'icon': 'assets/icons/room_pk.png'",
        "'icon': Icons.flash_on": "'icon': 'assets/icons/pk.png'",
        "'icon': Icons.calculate": "'icon': 'assets/icons/calculator.png'",
        "'icon': Icons.play_circle_fill": "'icon': 'assets/icons/video.png'",
        "'icon': Icons.cleaning_services": "'icon': 'assets/icons/clean.png'",
    }

    for old, new in replacements.items():
        content = content.replace(old, new)

    # ৩. child: Icon(...) কে Image.asset(...) এ কনভার্ট করা
    # আমরা একটু ফ্লেক্সিবল রেজেক্স ব্যবহার করছি যাতে স্পেসিংয়ের সমস্যা না হয়
    pattern = r"child:\s*Icon\(\s*tool\['icon'\](?:\s*,\s*color:\s*tool\['color'\])?(?:\s*,\s*size:\s*\d+)?\s*\)"
    
    # যেহেতু আমরা সরাসরি String পাথ বসিয়েছি, তাই এখানে কন্ডিশন লাগবে না
    new_widget = "child: Image.asset(tool['icon'], width: 40, height: 40)"

    content = re.sub(pattern, new_widget, content)

    with open(file_path, 'w') as f:
        f.write(content)

    print("Success! room_screen.dart updated. Icons changed to Image.asset.")
    
except Exception as e:
    print(f"Error updating file: {e}")
PYEOF

# ৩. পাইথন স্ক্রিপ্ট রান করা
python fix_icons.py

# ৪. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Fixed Party Tools custom icons rendering issue"
git push origin main

echo "Done! Check GitHub Actions."
