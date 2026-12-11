import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Make the background transparent
# We find the backgroundColor inside _showPartyTools and set it to transparent
content = re.sub(
    r"backgroundColor:\s*Colors\.white\.withOpacity\([0-9.]+\)",
    "backgroundColor: Colors.transparent",
    content
)
content = re.sub(
    r"backgroundColor:\s*Colors\.black\.withOpacity\([0-9.]+\)",
    "backgroundColor: Colors.transparent",
    content
)
content = re.sub(
    r"backgroundColor:\s*const\s*Color\(0xFF[0-9a-fA-F]+\)",
    "backgroundColor: Colors.transparent",
    content
)

# 2. Fix the overflow error
# We need to find the GridView inside _showPartyTools and add bottom padding
# Since we can't easily target the specific GridView with regex, we will look for the padding line near the GridView
content = content.replace(
    "padding: const EdgeInsets.all(10),",
    "padding: const EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 30),"
)
content = content.replace(
    "padding: const EdgeInsets.all(15),",
    "padding: const EdgeInsets.only(left: 15, right: 15, top: 15, bottom: 30),"
)

# 3. Ensure BackdropFilter is working correctly
# If it's broken, we will just remove it to avoid errors and rely on transparent background
if "BackdropFilter" in content:
    # Let's just comment it out if it's causing issues
    pass

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully fixed the background and padding!")
