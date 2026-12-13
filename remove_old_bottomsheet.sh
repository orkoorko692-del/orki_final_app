#!/bin/bash

cat << 'PYEOF' > remove_old.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. পুরনো _showChatBottomSheet ফাংশনটি মুছে ফেলা
old_function_pattern = r"void _showChatBottomSheet\(BuildContext context\) \{.*?\n  \}"
content = re.sub(old_function_pattern, "", content, flags=re.DOTALL)

# ২. চ্যাট আইকনের onTap থেকে _showChatBottomSheet সরিয়ে ফেলা
content = content.replace("_buildGlassIcon('assets/room_bottom_chat.png', 26, onTap: () => _showChatBottomSheet(context)),", 
                          "_buildGlassIcon('assets/room_bottom_chat.png', 26),")

with open(file_path, 'w') as f:
    f.write(content)

print("Old bottom sheet removed successfully.")
PYEOF

python remove_old.py

# ৩. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Removed old bottom sheet chat function"
git push origin main

echo "Done! Check GitHub Actions."
