path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

def set_line(idx_1based, new_content):
    # idx_1based → 0-based
    lines[idx_1based - 1] = new_content + "\n"

set_line(44, "          icon: Image.asset('assets/nav_home.png', width: 28, height: 28),")
set_line(45, "          activeIcon: Image.asset('assets/nav_home.png', width: 30, height: 30),")
set_line(49, "          icon: Image.asset('assets/nav_game.png', width: 28, height: 28),")
set_line(50, "          activeIcon: Image.asset('assets/nav_game.png', width: 30, height: 30),")
set_line(54, "          icon: Image.asset('assets/nav_message.png', width: 28, height: 28),")
set_line(55, "          activeIcon: Image.asset('assets/nav_message.png', width: 30, height: 30),")
set_line(59, "          icon: Image.asset('assets/nav_me.png', width: 28, height: 28),")
set_line(60, "          activeIcon: Image.asset('assets/nav_me.png', width: 30, height: 30),")

with open(path, "w", encoding="utf-8") as f:
    f.writelines(lines)

print("SUCCESS: লাইন ৪৪,৪৫,৪৯,৫০,৫৪,৫৫,৫৯,৬০-এ nav_*.png আইকন বসানো হয়েছে।")
