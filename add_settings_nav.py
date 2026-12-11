import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We need to wrap the Column inside _buildMenuOption with a GestureDetector
# And add the onTap logic for only the 'Setting' label.

old_func = """  Widget _buildMenuOption(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }"""

new_func = """  Widget _buildMenuOption(IconData icon, String label) {
    return GestureDetector(
      onTap: () {
        if (label == 'Setting') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SettingsScreen()),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }"""

content = content.replace(old_func, new_func)

# Ensure the import for SettingsScreen is there
if "import 'settings_screen.dart';" not in content and "import 'screens/settings_screen.dart';" not in content:
    content = "import 'settings_screen.dart';\n" + content
    print("✅ Added settings_screen.dart import!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added navigation to SettingsScreen!")
