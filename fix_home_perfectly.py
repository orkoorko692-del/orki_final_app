import re

file_path = 'lib/home_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We will match the exact block from Text('Mine') down to the end of the IconButton(Icons.menu)
# This regex looks for: Text('Mine'...), then anything, then IconButton(... Icons.menu ...)
pattern = r"Text\('Mine'.*?IconButton\(icon: const Icon\(Icons\.menu.*?\),\s*\)"

# The new block with Popular, Activity, News and ONLY the Search icon
new_block = """Text('Mine', style: const TextStyle(color: Colors.black87, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(width: 15),
                Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(width: 15),
                Text('Activity', style: TextStyle(color: Colors.grey, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(width: 15),
                Text('News', style: TextStyle(color: Colors.grey, fontSize: 24, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.search, color: Colors.black87), onPressed: () {}),
              ]"""

# Perform the replacement
new_content = re.sub(pattern, new_block, content, flags=re.DOTALL)

if new_content == content:
    print("⚠️ Could not find the exact block. No changes made.")
else:
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(new_content)
    print("✅ Successfully updated home header perfectly!")

