import re

file_path = 'lib/popular_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Insert the bottomNavigationBar into the Scaffold
# We will find 'return Scaffold(' and add the bottomNavigationBar right after it.
# But Scaffold requires named parameters, so we can add it before 'appBar:' or 'body:'
# A safer way: replace 'appBar:' with 'bottomNavigationBar: ..., appBar:'

bottom_nav = """
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1, // Popular is index 1
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Popular'),
          BottomNavigationBarItem(icon: Icon(Icons.gamepad), label: 'Game'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Message'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context); // Go back to main screen
          }
        },
      ),
"""

# Insert before 'appBar: AppBar('
content = content.replace(
    "appBar: AppBar(",
    bottom_nav + "      appBar: AppBar("
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added bottom navigation bar to PopularScreen!")
