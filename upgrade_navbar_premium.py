f = 'lib/main_screen.dart'
c = open(f, 'r', encoding='utf-8').read()

# 1. shrink all icon sizes 28 -> 22
c = c.replace("size: 28)", "size: 22)")

# 2. deeper purple selected color
c = c.replace("selectedItemColor: const Color(0xFF7B1FA2),",
              "selectedItemColor: const Color(0xFF6A1B9A),")

# 3. add compact height + small label size right after backgroundColor line
c = c.replace(
    "backgroundColor: Colors.white, // লাইট থিম",
    "backgroundColor: Colors.white,\n        height: 58,\n        iconSize: 22,\n        selectedFontSize: 11,\n        unselectedFontSize: 11,"
)

open(f, 'w', encoding='utf-8').write(c)
print("✅ BottomNavigationBar upgraded: smaller icons, compact height, deeper purple")
