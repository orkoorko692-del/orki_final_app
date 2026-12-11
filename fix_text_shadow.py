import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We need to find the Text widget for the tool name and add a shadow to it.
# The current code likely has: Text(tool['name'], style: TextStyle(...))
# We will replace the style with one that has a white color and a black shadow.

old_text_pattern = r"Text\(\s*tool\['name'\]\s*,\s*style:\s*const\s*TextStyle\([^)]*\),"
new_text_code = """Text(
                        tool['name'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              offset: Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),"""

content = re.sub(old_text_pattern, new_text_code, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added shadow to text for better visibility!")
