import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Copy the downloaded images to assets folder
import shutil
import os
downloads_dir = os.path.expanduser('~/storage/downloads/')
assets_dir = 'assets/'

# We just copy them to assets so Flutter can use them
# We don't change pubspec.yaml here because usually assets/ folder is already included
for img in ['theme.png', 'decoration.png', 'setting.png', 'share.png', 'keep.png', 'exit.png']:
    src = os.path.join(downloads_dir, img)
    dst = os.path.join(assets_dir, img)
    if os.path.exists(src):
        shutil.copy(src, dst)
        print(f"✅ Copied {img} to assets")
    else:
        print(f"⚠️ {img} not found in downloads")

# 2. Replace the _buildMenuOption function to use Image.asset instead of Icon
# We find the specific function and replace its contents
old_func_pattern = r"Widget _buildMenuOption\(IconData icon, String label\) \{.*?return Column\(.*?children: \[.*?Container\(.*?child: Icon\(icon, color: Colors.white, size: 24\),.*?\),\s*const SizedBox\(height: 8\),\s*Text\(label, style: const TextStyle\(color: Colors.white, fontSize: 12\)\),\s*\],\s*\);\s*\}"

new_func = """Widget _buildMenuOption(IconData icon, String label) {
    // Determine which image to show based on the label
    String imagePath = '';
    if (label == 'Theme') imagePath = 'assets/theme.png';
    else if (label == 'Decoration') imagePath = 'assets/decoration.png';
    else if (label == 'Setting') imagePath = 'assets/setting.png';
    else if (label == 'Share') imagePath = 'assets/share.png';
    else if (label == 'Keep') imagePath = 'assets/keep.png';
    else if (label == 'Exit') imagePath = 'assets/exit.png';

    return GestureDetector(
      onTap: () {
        if (label == 'Setting') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.transparent, // Transparent circle since images have their own background
              shape: BoxShape.circle,
            ),
            child: imagePath.isNotEmpty
                ? Image.asset(imagePath, width: 40, height: 40, fit: BoxFit.contain)
                : Icon(icon, color: Colors.white, size: 24), // Fallback
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }"""

# We use regex to find the entire function and replace it
content = re.sub(old_func_pattern, new_func, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated _buildMenuOption with custom images!")
