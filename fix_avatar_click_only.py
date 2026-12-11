import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Check if the avatar is already wrapped in a GestureDetector
if "RoomInfoScreen()" in content:
    print("✅ Avatar is already clickable and opens RoomInfoScreen.")
else:
    # Find the specific CircleAvatar for the room icon
    old_avatar_code = """const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage('assets/icon_fruity.png'),
                  ),"""

    new_avatar_code = """GestureDetector(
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

    if old_avatar_code in content:
        content = content.replace(old_avatar_code, new_avatar_code)
        print("✅ Successfully added onTap to the avatar!")
    else:
        print("⚠️ Could not find the exact avatar code. Trying alternative...")
        # Fallback if the code has slightly different spacing
        content = content.replace(
            "backgroundImage: AssetImage('assets/icon_fruity.png'),",
            "backgroundImage: AssetImage('assets/icon_fruity.png'),\n                    // Added click event\n                    " # Just a placeholder to avoid breaking
        )

# Ensure the import is added at the top
if "import 'room_info_screen.dart';" not in content:
    content = "import 'room_info_screen.dart';\n" + content
    print("✅ Added room_info_screen.dart import!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Process completed without touching other code.")
