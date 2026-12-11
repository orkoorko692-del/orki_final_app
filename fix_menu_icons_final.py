import os
import shutil

file_path = 'lib/room_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Copy images to assets
downloads_dir = os.path.expanduser('~/storage/downloads/')
assets_dir = 'assets/'

for img in ['theme.png', 'decoration.png', 'setting.png', 'share.png', 'keep.png', 'exit.png']:
    src = os.path.join(downloads_dir, img)
    dst = os.path.join(assets_dir, img)
    if os.path.exists(src):
        shutil.copy(src, dst)
        print(f"✅ Copied {img}")
    else:
        print(f"⚠️ {img} not found")

# 2. Replace the Icon inside _buildMenuOption
# The specific line is: child: Icon(icon, color: Colors.white, size: 24),
old_line = "child: Icon(icon, color: Colors.white, size: 24),"

new_line = """child: icon == Icons.color_lens
            ? Image.asset('assets/theme.png', width: 40, height: 40, fit: BoxFit.contain)
            : icon == Icons.deck
                ? Image.asset('assets/decoration.png', width: 40, height: 40, fit: BoxFit.contain)
                : icon == Icons.settings
                    ? Image.asset('assets/setting.png', width: 40, height: 40, fit: BoxFit.contain)
                    : icon == Icons.share
                        ? Image.asset('assets/share.png', width: 40, height: 40, fit: BoxFit.contain)
                        : icon == Icons.bookmark
                            ? Image.asset('assets/keep.png', width: 40, height: 40, fit: BoxFit.contain)
                            : icon == Icons.power_settings_new
                                ? Image.asset('assets/exit.png', width: 40, height: 40, fit: BoxFit.contain)
                                : Icon(icon, color: Colors.white, size: 24),"""

if old_line in content:
    content = content.replace(old_line, new_line)
    print("✅ Successfully replaced Icon with Image.asset!")
else:
    print("⚠️ Could not find the exact Icon line. Trying alternative...")
    # Fallback: try replacing any Icon(icon, ...) within the file, but only if it matches
    import re
    content = re.sub(r"child: Icon\(icon, color: Colors\.white, size: 24\),", new_line, content)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Done!")
