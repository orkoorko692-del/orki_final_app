import re

file_path = 'lib/settings_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Replace the _buildSettingsItem lines with GestureDetectors
replacements = {
    "_buildSettingsItem('Room Name', '~ZODIAC~'),": """GestureDetector(
                onTap: () => _showTextEditDialog(context, 'Change Room Name', '~ZODIAC~'),
                child: _buildSettingsItem('Room Name', '~ZODIAC~'),
              ),""",
    "_buildSettingsItem('Announcement', 'Welcome'),": """GestureDetector(
                onTap: () => _showTextEditDialog(context, 'Change Announcement', 'Welcome'),
                child: _buildSettingsItem('Announcement', 'Welcome'),
              ),""",
    "_buildSettingsItem('Theme', '', showArrow: true),": """GestureDetector(
                onTap: () => _showThemeSelectionDialog(context),
                child: _buildSettingsItem('Theme', '', showArrow: true),
              ),""",
    "_buildSettingsItem('Number of Mic', '15'),": """GestureDetector(
                onTap: () => _showMicSelectionDialog(context),
                child: _buildSettingsItem('Number of Mic', '15'),
              ),""",
    "_buildSettingsItem('Membership Fee', '0'),": """GestureDetector(
                onTap: () => _showTextEditDialog(context, 'Change Membership Fee', '0'),
                child: _buildSettingsItem('Membership Fee', '0'),
              ),""",
}

for old, new in replacements.items():
    content = content.replace(old, new)

# 2. Add the Dialog functions to the class
dialog_funcs = """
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

  void _showThemeSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Select Theme', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            height: 200,
            width: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                return Container(
                  color: Colors.grey[800],
                  child: Center(
                    child: Text('Theme ${index + 1}', style: const TextStyle(color: Colors.white)),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showMicSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C3E),
          title: const Text('Select Number of Mics', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            height: 200,
            width: 300,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 20,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Center(
                    child: Text('${index + 1}', style: const TextStyle(color: Colors.white)),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
"""

# Insert the dialog functions right before the build method
content = content.replace("  @override\n  Widget build(BuildContext context) {", dialog_funcs + "\n  @override\n  Widget build(BuildContext context) {")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added all settings dialogs!")
