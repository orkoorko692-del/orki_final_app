import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add the _showRoomMenu function before the build method
# We find "Widget build(BuildContext context) {" and insert our function before it
new_func = """
  void _showRoomMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: 250,
          decoration: const BoxDecoration(
            color: Color(0xFF2C2C3E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildMenuOption(Icons.color_lens, 'Theme'),
                  _buildMenuOption(Icons.deck, 'Decoration'),
                  _buildMenuOption(Icons.settings, 'Setting'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildMenuOption(Icons.share, 'Share'),
                  _buildMenuOption(Icons.bookmark, 'Keep'),
                  _buildMenuOption(Icons.power_settings_new, 'Exit'),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuOption(IconData icon, String label) {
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
  }

  @override
  Widget build(BuildContext context) {"""

# Replace the existing build method with our new code
content = content.replace("  @override\n  Widget build(BuildContext context) {", new_func, 1)

# 2. Update the onPressed of the arrow button to call _showRoomMenu
content = content.replace(
    "onPressed: () {},",
    "onPressed: () => _showRoomMenu(context),",
    1 # only replace the first one (the arrow button)
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added room menu!")
