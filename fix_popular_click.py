import re

file_path = 'lib/home_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Remove const from the children list
content = content.replace("children: const [", "children: [")

# 2. Wrap 'Popular' with InkWell
old_popular = "Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),"
new_popular = """InkWell(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PopularScreen()),
    );
  },
  child: Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
),"""

content = content.replace(old_popular, new_popular)

# 3. Ensure import is added
if "import 'popular_screen.dart';" not in content:
    content = "import 'popular_screen.dart';\n" + content

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added click to Popular!")
