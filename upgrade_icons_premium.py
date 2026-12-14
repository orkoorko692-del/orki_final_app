
# ---------- 1. main_screen.dart : nav bar icons ----------
f1 = 'lib/main_screen.dart'
c1 = open(f1, 'r', encoding='utf-8').read()

old_nav = """          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_home.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.home)),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_game.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.gamepad)),
            label: 'Game',
          ),
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_message.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.message)),
            label: 'Message',
          ),
          BottomNavigationBarItem(
            icon: Image.asset('assets/nav_me.png', width: 30, height: 30, errorBuilder: (c, o, s) => const Icon(Icons.person)),
            label: 'Me',
          ),"""

new_nav = """          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded, size: 28),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_esports_rounded, size: 28),
            label: 'Game',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_rounded, size: 28),
            label: 'Message',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded, size: 28),
            label: 'Me',
          ),"""

if old_nav in c1:
    c1 = c1.replace(old_nav, new_nav)
    open(f1, 'w', encoding='utf-8').write(c1)
    print("✅ main_screen.dart nav icons updated")
else:
    print("⚠️ main_screen.dart nav block not matched — skipped")

# ---------- 2. me_screen.dart : menu icons ----------
f2 = 'lib/me_screen.dart'
c2 = open(f2, 'r', encoding='utf-8').read()

# lighter, less-heavy color for menu icons
c2 = c2.replace("Icon(icon, color: Colors.black87, size: 24),",
                "Icon(icon, color: const Color(0xFF5A6478), size: 24),")

# premium rounded icon set for menu
menu_map = {
    "Icons.account_balance_wallet_rounded": "Icons.account_balance_wallet_outlined",
    "Icons.workspace_premium_rounded": "Icons.workspace_premium_outlined",
    "Icons.verified_rounded": "Icons.verified_outlined",
    "Icons.favorite_rounded": "Icons.favorite_border_rounded",
    "Icons.card_giftcard_rounded": "Icons.card_giftcard_outlined",
    "Icons.emoji_events_rounded": "Icons.emoji_events_outlined",
    "Icons.backpack_rounded": "Icons.backpack_outlined",
    "Icons.settings_rounded": "Icons.settings_outlined",
}
for old_i, new_i in menu_map.items():
    c2 = c2.replace(old_i, new_i)

open(f2, 'w', encoding='utf-8').write(c2)
print("✅ me_screen.dart menu icons updated")
