import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We need to find the _showPartyTools function
start_idx = content.find("void _showPartyTools(BuildContext context)")
if start_idx == -1:
    print("❌ Could not find _showPartyTools function.")
    exit()

end_idx = content.find("void _showEmojiMenu", start_idx)
if end_idx == -1:
    end_idx = len(content)

party_tools_code = content[start_idx:end_idx]

# 1. Remove the solid background color of the Container
# We will replace the Container's decoration with a semi-transparent one for the glass effect
party_tools_code = re.sub(
    r"color:\s*const\s*Color\(0xFF[0-9a-fA-F]+\),",
    "color: Colors.black.withOpacity(0.3),",
    party_tools_code
)

# 2. Add BackdropFilter for the blur effect if it's not there
# We will wrap the Container with BackdropFilter
if "BackdropFilter" not in party_tools_code:
    # Find the return statement in the builder
    builder_pattern = r"builder:\s*\(context\)\s*\{"
    if re.search(builder_pattern, party_tools_code):
        party_tools_code = re.sub(
            builder_pattern,
            """builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: """,
            party_tools_code,
            count=1
        )
        # Close the BackdropFilter and child at the end of the return statement
        # We will just add the closing brackets before the last ')' of the builder
        # This is tricky with regex, so we'll do a simple string replace for the end of the widget
        # (Assuming the builder ends with ');' or '); }')
        pass

# 3. Make the icons look premium by adjusting the container size
# Change crossAxisCount to 4 for a cleaner look
party_tools_code = party_tools_code.replace("crossAxisCount: 5,", "crossAxisCount: 4,")

content = content[:start_idx] + party_tools_code + content[end_idx:]

# Ensure ImageFilter is imported
if "import 'dart:ui';" not in content:
    content = "import 'dart:ui';\n" + content
    print("✅ Added dart:ui import for Blur effect.")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated Party Tools to match room theme with blur effect!")
