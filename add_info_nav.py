import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Wrap the specific CircleAvatar with a GestureDetector
old_avatar = """const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage('assets/icon_fruity.png'),
                  ),"""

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

content = content.replace(old_avatar, new_avatar)

# Ensure the import is added at the top
if "import 'room_info_screen.dart';" not in content and "import 'screens/room_info_screen.dart';" not in content:
    content = "import 'room_info_screen.dart';\n" + content
    print("✅ Added room_info_screen.dart import!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added navigation to RoomInfoScreen!")
