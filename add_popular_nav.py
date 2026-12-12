import re

file_path = 'lib/home_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We need to wrap the Text('Popular') with a GestureDetector
# The current line is likely: Text('Popular', style: TextStyle(...))
# We will replace it with a GestureDetector that navigates to PopularScreen

old_text = """Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),"""
new_text = """GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const PopularScreen()),
                    );
                  },
                  child: Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
                ),"""

if old_text in content:
    content = content.replace(old_text, new_text)
    print("✅ Successfully added onTap to Popular!")
else:
    print("⚠️ Could not find the exact Popular text. Trying alternative...")
    # Fallback: just replace any Text('Popular'...)
    content = re.sub(
        r"Text\('Popular'[^)]*\)", 
        new_text, 
        content
    )

# Ensure the import is added at the top
if "import 'popular_screen.dart';" not in content:
    content = "import 'popular_screen.dart';\n" + content
    print("✅ Added popular_screen.dart import!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Process completed.")
