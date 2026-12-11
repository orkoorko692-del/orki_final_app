import re

file_path = 'lib/settings_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Update the _buildSettingsItem function to handle taps for Room Name and Announcement
old_func_pattern = r"Widget _buildSettingsItem\(String title, String value, \{bool showArrow = true\}\) \{.*?return Padding\(.*?child: Row\(.*?children: \[.*?Text\(\s*title,.*?style: const TextStyle\(color: Colors.white, fontSize: 15\),\s*\),\s*Row\(.*?children: \[.*?Text\(\s*value,.*?style: const TextStyle\(color: Colors.grey, fontSize: 15\),\s*\),"

# Since regex is tricky, we will do a direct string replace for the specific parts
# We know the function starts like this:
old_start = """  Widget _buildSettingsItem(String title, String value, {bool showArrow = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),"""

new_start = """  Widget _buildSettingsItem(String title, String value, {bool showArrow = true}) {
    return GestureDetector(
      onTap: () {
        if (title == 'Room Name') {
          _showTextEditDialog(context, 'Change Room Name', value);
        } else if (title == 'Announcement') {
          _showTextEditDialog(context, 'Change Announcement', value);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),"""

content = content.replace(old_start, new_start)

# We need to close the GestureDetector at the end of the function
# The function ends with:
old_end = """        ],
      ),
    );
  }"""

new_end = """        ],
      ),
      ),
    );
  }"""
content = content.replace(old_end, new_end, 1) # Only replace the first occurrence to avoid breaking other functions

# 2. Add the _showTextEditDialog function to the class
dialog_func = """
  void _showTextEditDialog(BuildContext context, String title, String initialValue) {
    final TextEditingController _controller = TextEditingController(text: initialValue);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: TextField(
            controller: _controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter new value",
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
                print('New value: ${_controller.text}');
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

print("✅ Successfully added dialogs for Room Name and Announcement!")
