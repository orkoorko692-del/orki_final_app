import re

file_path = 'lib/popular_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Replace the generic icons with the 3D images
content = content.replace(
    "BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home')",
    "BottomNavigationBarItem(icon: Image.asset('assets/nav_home.png', width: 30, height: 30), label: 'Home')"
)

content = content.replace(
    "BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Popular')",
    "BottomNavigationBarItem(icon: Image.asset('assets/nav_game.png', width: 30, height: 30), label: 'Popular')"
)

content = content.replace(
    "BottomNavigationBarItem(icon: Icon(Icons.gamepad), label: 'Game')",
    "BottomNavigationBarItem(icon: Image.asset('assets/nav_game.png', width: 30, height: 30), label: 'Game')"
)

content = content.replace(
    "BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Message')",
    "BottomNavigationBarItem(icon: Image.asset('assets/nav_message.png', width: 30, height: 30), label: 'Message')"
)

content = content.replace(
    "BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me')",
    "BottomNavigationBarItem(icon: Image.asset('assets/nav_me.png', width: 30, height: 30), label: 'Me')"
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully replaced generic icons with 3D images!")
