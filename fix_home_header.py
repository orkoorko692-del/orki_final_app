import re

file_path = 'lib/home_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Replace the Hot text with Popular, Activity, News and adjust the Row
# We need to find the block starting from Text('Mine') to the end of the Row
old_header_pattern = r"Text\('Mine'.*?Text\('Hot'.*?\),\s*\),\s*IconButton\(icon: const Icon\(Icons\.search.*?\),\s*IconButton\(icon: const Icon\(Icons\.menu.*?\),\s*\]"

new_header = """Text('Mine', style: const TextStyle(color: Colors.black87, fontSize: 24, fontWeight: FontWeight.bold)),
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
content = re.sub(old_header_pattern, new_header, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated home header!")
