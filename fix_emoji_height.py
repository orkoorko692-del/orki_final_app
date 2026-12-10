import re

file_path = 'lib/room_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Find the Container inside the showModalBottomSheet for emoji and change its height
# We will increase the height to 300 and change the background color
content = content.replace(
    "height: 200,", 
    "height: 300,"
)
content = content.replace(
    "color: Color(0xFF2C2C3E), // Dark background for emoji menu",
    "color: Colors.black.withOpacity(0.8),"
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Increased emoji menu height and adjusted background!")
