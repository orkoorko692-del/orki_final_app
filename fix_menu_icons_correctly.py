import re
import os
import shutil

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Copy the images to assets folder first
downloads_dir = os.path.expanduser('~/storage/downloads/')
assets_dir = 'assets/'

for img in ['theme.png', 'decoration.png', 'setting.png', 'share.png', 'keep.png', 'exit.png']:
    src = os.path.join(downloads_dir, img)
    dst = os.path.join(assets_dir, img)
    if os.path.exists(src):
        shutil.copy(src, dst)
        print(f"✅ Copied {img} to assets")
    else:
        print(f"⚠️ {img} not found in downloads")

# 2. Replace the Icon with Image.asset ONLY inside _buildMenuOption
# We will find the specific Icon widget inside the function and replace it.
old_icon_line = "child: Icon(icon, color: Colors.white, size: 24),"

new_icon_code = """child: Builder(
            builder: (context) {
              String imagePath = '';
              if (label == 'Theme') imagePath = 'assets/theme.png';
              else if (label == 'Decoration') imagePath = 'assets/decoration.png';
              else if (label == 'Setting') imagePath = 'assets/setting.png';
              else if (label == 'Share') imagePath = 'assets/share.png';
              else if (label == 'Keep') imagePath = 'assets/keep.png';
              else if (label == 'Exit') imagePath = 'assets/exit.png';

              if (imagePath.isNotEmpty) {
                return Image.asset(imagePath, width: 40, height: 40, fit: BoxFit.contain);
              }
              return Icon(icon, color: Colors.white, size: 24);
            },
          ),"""

content = content.replace(old_icon_line, new_icon_code)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated icons only in the menu!")
