import re

file_path = 'lib/settings_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# We need to wrap the _buildSettingsItem's Row with a GestureDetector
# But only trigger onTap if title is 'Room Name'
old_func_start = """  Widget _buildSettingsItem(String title, String value, {bool showArrow = true}) {
    return Padding("""

new_func_start = """  Widget _buildSettingsItem(String title, String value, {bool showArrow = true}) {
    return GestureDetector(
      onTap: () {
        if (title == 'Room Name') {
          _showEditRoomNameDialog(context);
        }
      },
      child: Padding("""

# Replace the start of the function
content = content.replace(old_func_start, new_func_start)

# Find the end of the return statement and add a closing bracket for GestureDetector
# We look for the end of the _buildSettingsItem function
# It ends with: ),\n    );\n  }
old_func_end = """        ],
      ),
    );
  }"""
new_func_end = """        ],
      ),
    ),
    );
  }"""

# Since there might be multiple similar ends, we replace the one right after our function
# We'll just do a direct replace of the first occurrence after our modified start
start_idx = content.find(new_func_start)
if start_idx != -1:
    end_idx = content.find(old_func_end, start_idx)
    if end_idx != -1:
        content = content[:end_idx] + new_func_end + content[end_idx + len(old_func_end):]

# Now add the _showEditRoomNameDialog function to the State class
# We need to find the beginning of the State class and add it there
dialog_func = """
  void _showEditRoomNameDialog(BuildContext context) {
    final TextEditingController _controller = TextEditingController(text: "~ZODIAC~"); // Placeholder
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Change Room Name', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter new room name",
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                // Here we will eventually update Supabase
                print('New name: ${_controller.text}');
                Navigator.pop(context);
              },
              child: const Text('Save', style: TextStyle(color: Colors.greenAccent)),
            ),
          ],
        );
      },
    );
  }
"""

# Insert the dialog function right before the build method
content = content.replace("  @override\n  Widget build(BuildContext context) {", dialog_func + "\n  @override\n  Widget build(BuildContext context) {")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added Room Name click and dialog!")
