import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We need to replace the Container inside the itemBuilder of the Emoji Grid
# The old code has a Container with padding and decoration
old_container = """child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Lottie.asset('assets/emoji${index + 1}.json'),
                      ),"""

new_container = """child: Lottie.asset('assets/emoji${index + 1}.json'),"""

if old_container in content:
    content = content.replace(old_container, new_container)
    print("✅ Removed the background box from emojis!")
else:
    print("⚠️ Could not find the exact container code. Trying alternative...")
    # Fallback: Try to replace just the Lottie.asset part if the container is slightly different
    content = re.sub(
        r"Container\(\s*padding:\s*const\s*EdgeInsets\.all\(5\),\s*decoration:\s*BoxDecoration\(\s*color:\s*Colors\.white\.withOpacity\(0\.1\),\s*borderRadius:\s*BorderRadius\.circular\(10\),\s*\),\s*child:\s*(Lottie\.asset\('assets/emoji\$\{index \+ 1\}\.json'\)),\s*\)",
        r"\1",
        content,
        flags=re.DOTALL
    )

# Also, remove the outer Container if it's just wrapping the GridView, to make it cleaner.
# Let's keep the main dark background but make it slightly more transparent for premium look.
content = content.replace("color: Color(0xFF2C2C3E), // Solid dark background", "color: Colors.black.withOpacity(0.85),")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated Emoji Menu for premium look!")
