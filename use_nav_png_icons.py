path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old_home = """icon: Icon(Icons.home_outlined, size: 26, color: Colors.grey),
          activeIcon: _ShinyGradientIcon(icon: Icons.home_rounded),"""
new_home = """icon: Image.asset('assets/nav_home.png', width: 28, height: 28),
          activeIcon: Image.asset('assets/nav_home.png', width: 30, height: 30),"""

if old_home not in code:
    raise SystemExit("ERROR: Home আইটেমের ব্লক পাওয়া যায়নি!")
code = code.replace(old_home, new_home, 1)

old_game = """icon: Icon(Icons.sports_esports_outlined, size: 26, color: Colors.grey),
          activeIcon: _ShinyGradientIcon(icon: Icons.sports_esports_rounded),"""
new_game = """icon: Image.asset('assets/nav_game.png', width: 28, height: 28),
          activeIcon: Image.asset('assets/nav_game.png', width: 30, height: 30),"""

if old_game not in code:
    raise SystemExit("ERROR: Game আইটেমের ব্লক পাওয়া যায়নি!")
code = code.replace(old_game, new_game, 1)

old_msg = """icon: Icon(Icons.chat_bubble_outline_rounded, size: 26, color: Colors.grey),
          activeIcon: _ShinyGradientIcon(icon: Icons.chat_bubble_rounded),"""
new_msg = """icon: Image.asset('assets/nav_message.png', width: 28, height: 28),
          activeIcon: Image.asset('assets/nav_message.png', width: 30, height: 30),"""

if old_msg not in code:
    raise SystemExit("ERROR: Message আইটেমের ব্লক পাওয়া যায়নি!")
code = code.replace(old_msg, new_msg, 1)

old_me = """icon: Icon(Icons.person_outline_rounded, size: 26, color: Colors.grey),
          activeIcon: _ShinyGradientIcon(icon: Icons.person_rounded),"""
new_me = """icon: Image.asset('assets/nav_me.png', width: 28, height: 28),
          activeIcon: Image.asset('assets/nav_me.png', width: 30, height: 30),"""

if old_me not in code:
    raise SystemExit("ERROR: Me আইটেমের ব্লক পাওয়া যায়নি!")
code = code.replace(old_me, new_me, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: চারটি nav_*.png আইকন BottomNavigationBar-এ বসানো হয়েছে।")
