#!/bin/bash

# ১. assets/icons ফোল্ডার তৈরি করা
mkdir -p assets/icons/

# ২. ডাউনলোড ফোল্ডার থেকে সব ছবি এখানে কপি করা
# (আমরা ~/storage/downloads/ ব্যবহার করছি কারণ তোমার ছবিগুলো ওখানেই আছে)
echo "Copying images..."
cp ~/storage/downloads/broadcast.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/calculator.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/clean.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/gathering.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/mora.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/music.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/pk.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/room_pk.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/treasure.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/video.png assets/icons/ 2>/dev/null
cp ~/storage/downloads/wheel.png assets/icons/ 2>/dev/null

# ৩. চেক করা ছবিগুলো কপি হয়েছে কি না
echo "Checking copied files:"
ls -la assets/icons/

# ৪. pubspec.yaml আপডেট করা (যাতে assets/ এবং assets/icons/ দুটোই থাকে)
# আমরা পুরো ফাইলটা না ছুঁয়ে শুধু assets: ব্লকটা ঠিক করব
python3 -c "
import re
with open('pubspec.yaml', 'r') as f:
    content = f.read()
# যদি assets: থাকে, তবে তার নিচে icons যোগ করি
if 'assets:' in content:
    content = content.replace('assets:', 'assets:\n    - assets/\n    - assets/icons/')
    # ডুপ্লিকেট এড়াতে
    content = content.replace('- assets/\n    - assets/\n    - assets/icons/', '- assets/\n    - assets/icons/')
else:
    content += '\n  assets:\n    - assets/\n    - assets/icons/\n'
with open('pubspec.yaml', 'w') as f:
    f.write(content)
print('pubspec.yaml updated safely.')
"

# ৫. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Created assets/icons folder, copied images, and fixed pubspec.yaml"
git push origin main

echo "Done! Check GitHub Actions."
