import re

file_path = 'lib/home_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# The double InkWell looks like this:
# InkWell(
#   onTap: () { ... },
#   child: InkWell(
#     onTap: () { ... },
#     child: Text('Popular', ...),
#   ),
# ),

# We will replace the entire double block with a single clean InkWell.
pattern = r"InkWell\(\s*onTap:\s*\(\)\s*\{.*?child:\s*InkWell\(.*?child:\s*Text\('Popular'.*?\),\s*\),\s*\),"

new_code = """InkWell(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PopularScreen()),
    );
  },
  child: Text('Popular', style: TextStyle(color: Colors.grey, fontSize: 18, fontWeight: FontWeight.bold)),
),"""

content = re.sub(pattern, new_code, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully fixed double Popular!")
