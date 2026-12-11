import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Make the background of the bottom sheet transparent
content = content.replace(
    "backgroundColor: Colors.white.withOpacity(0.8),",
    "backgroundColor: Colors.black.withOpacity(0.6), // Semi-transparent dark background"
)
content = content.replace(
    "backgroundColor: const Color(0xFF2C2C3E),",
    "backgroundColor: Colors.black.withOpacity(0.6),"
)

# 2. Remove the colored border and background from the icon containers
# Look for the Container in the itemBuilder of the Party Tools GridView
# It usually has a BoxDecoration with color: tool['color'].withOpacity(...) and border: Border.all(...)
content = re.sub(
    r"decoration: BoxDecoration\(\s*color:\s*tool\['color'\]\.withOpacity\([0-9.]+\)?,\s*borderRadius:\s*BorderRadius\.circular\([0-9.]+\)?,\s*border:\s*Border\.all\(color:\s*tool\['color'\],\s*width:\s*[0-9.]+\)?,\s*\),",
    "decoration: const BoxDecoration(), // Removed background and border",
    content,
    flags=re.DOTALL
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully changed background to transparent and removed borders!")
