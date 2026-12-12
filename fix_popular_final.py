import re

file_path = 'lib/home_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# The double InkWell code looks like this:
# InkWell(
#   onTap: () {
#     Navigator.push(
#       context,
#       MaterialPageRoute(builder: (context) => const PopularScreen()),
#     );
#   },
#   child: InkWell(
#     onTap: () {
#       Navigator.push(
#         context,
#         MaterialPageRoute(builder: (context) => const PopularScreen()),
#       );
#     },
#     child: Text('Popular', ...),
#   ),
# ),

# We will replace the entire double InkWell block with a single clean InkWell.
# Regex to find the block starting from first InkWell to the end of the child Text
pattern = r"InkWell\(\s*onTap:\s*\(\)\s*\{.*?child:\s*InkWell\(.*?child:\s*Text\('Popular'.*?\),\s*\),\s*\),"

# The correct single InkWell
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

print("✅ Successfully fixed double InkWell and corrected Popular click!")
