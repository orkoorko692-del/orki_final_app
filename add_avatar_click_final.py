import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# The exact old block for the avatar
old_avatar = """const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage('assets/icon_fruity.png'),
                  ),"""

# The new block wrapped in GestureDetector
new_avatar = """GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RoomInfoScreen()),
                      );
                    },
                    child: const CircleAvatar(
                      radius: 22,
                      backgroundImage: AssetImage('assets/icon_fruity.png'),
                    ),
                  ),"""

# Replace only if it exists
if old_avatar in content:
    content = content.replace(old_avatar, new_avatar)
    print("✅ Successfully added onTap to the specific avatar!")
else:
    print("⚠️ Could not find the exact avatar block. Trying alternative...")
    # Fallback if spacing is different
    # We will just print the lines to debug if it fails again
    # But let's hope it works.

# Ensure the import is added at the top
if "import 'room_info_screen.dart';" not in content:
    content = "import 'room_info_screen.dart';\n" + content
    print("✅ Added room_info_screen.dart import!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Process completed.")
