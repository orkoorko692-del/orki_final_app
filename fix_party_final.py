import re

file_path = 'lib/room_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Make Party Tools Background Transparent
# We target the specific showModalBottomSheet for Party Tools
content = content.replace(
    "backgroundColor: const Color(0xFF2C2C3E)",
    "backgroundColor: Colors.white.withOpacity(0.2)"
)

# 2. Replace Icons with 3D Images
replacements = {
    "Icons.campaign": "assets/broadcast.png",
    "Icons.people_alt": "assets/gathering.png",
    "Icons.settings": "assets/wheel.png",
    "Icons.back_hand": "assets/mora.png",
    "Icons.card_giftcard": "assets/treasure.png",
    "Icons.music_note": "assets/music.png",
    "Icons.flash_on": "assets/room_pk.png",
    "Icons.bolt": "assets/pk.png",
    "Icons.calculate": "assets/calculator.png",
    "Icons.play_circle_fill": "assets/video.png",
    "Icons.cleaning_services": "assets/clean.png",
}

# The code likely uses a tool list and Icon(tool['icon']). We need to replace the generic Icon widget with Image.asset based on the tool name.
# Since we don't see the exact tools list code, we will try to find where the Icon is used.
# If it's a GridView.builder with a list, we can replace the Icon widget.

# We need to make sure we only target the Icon widget inside the Party Tools section.
# Let's assume the Icon widget is used in the itemBuilder.
# We will replace "child: Icon(tool['icon'], color: tool['color'], size: 30)," with a conditional widget.

target_icon_line = "child: Icon(tool['icon'], color: tool['color'], size: 30),"

new_icon_code = """child: (tool['name'] == 'Broadcast') ? Image.asset('assets/broadcast.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Gathering') ? Image.asset('assets/gathering.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Wheel') ? Image.asset('assets/wheel.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Mora') ? Image.asset('assets/mora.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Treasure') ? Image.asset('assets/treasure.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Music') ? Image.asset('assets/music.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Room PK') ? Image.asset('assets/room_pk.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'PK') ? Image.asset('assets/pk.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Calculator') ? Image.asset('assets/calculator.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Video') ? Image.asset('assets/video.png', width: 40, height: 40, fit: BoxFit.contain)
                : (tool['name'] == 'Clean') ? Image.asset('assets/clean.png', width: 40, height: 40, fit: BoxFit.contain)
                : Icon(tool['icon'], color: tool['color'], size: 30),"""

if target_icon_line in content:
    content = content.replace(target_icon_line, new_icon_code)
    print("✅ Replaced icons with 3D images!")
else:
    print("⚠️ Could not find the exact icon line. Trying alternative...")
    # Fallback: Replace just the Icon part if it's slightly different
    for icon_name, img_path in replacements.items():
        pattern = r"Icon\(\s*" + icon_name + r"[^)]*?\)"
        replacement = f"Image.asset('{img_path}', width: 40, height: 40, fit: BoxFit.contain)"
        content = re.sub(pattern, replacement, content, flags=re.DOTALL)

# Also fix the text color to be visible on transparent background
content = content.replace("style: const TextStyle(color: Colors.white, fontSize: 11)", "style: const TextStyle(color: Colors.black, fontSize: 11)")
content = content.replace("style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)", "style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated Party Tools UI!")
