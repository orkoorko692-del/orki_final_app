import re

file_path = 'lib/home_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add import for PopularScreen
if "import 'popular_screen.dart';" not in content:
    content = "import 'popular_screen.dart';\n" + content

# 2. Add onTap to Popular
content = content.replace(
    "Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),",
    """InkWell(
      onTap: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const PopularScreen())); },
      child: Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
    ),"""
)

# 3. Add onTap to Activity (placeholder for now)
content = content.replace(
    "Text('Activity', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),",
    """InkWell(
      onTap: () { /* Activity screen later */ },
      child: Text('Activity', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
    ),"""
)

# 4. Add onTap to News (placeholder for now)
content = content.replace(
    "Text('News', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),",
    """InkWell(
      onTap: () { /* News screen later */ },
      child: Text('News', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
    ),"""
)

# 5. Add onTap to Search
content = content.replace(
    "IconButton(icon: const Icon(Icons.search, color: Colors.black87), onPressed: () {}),",
    "IconButton(icon: const Icon(Icons.search, color: Colors.black87), onPressed: () { /* Search screen later */ }),"
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added onTap to Popular, Activity, News, and Search!")
