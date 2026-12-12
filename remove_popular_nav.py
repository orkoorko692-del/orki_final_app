import re

file_path = 'lib/popular_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Remove the 'Popular' BottomNavigationBarItem from the items list
pattern = r"BottomNavigationBarItem\([^)]*label:\s*'Popular'[^)]*\),"
content = re.sub(pattern, "", content, flags=re.DOTALL)

# We also need to adjust currentIndex if it was pointing to Popular (index 1)
# Since we removed Popular, the indices shift. We'll set currentIndex to 0 (Home) temporarily.
content = content.replace("currentIndex: 1, // Popular is index 1", "currentIndex: 0, // Default to Home")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully removed Popular from bottom nav!")
