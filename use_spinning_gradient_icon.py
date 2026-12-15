path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

pairs = [
    ("activeIcon: Image.asset('assets/nav_home.png', width: 30, height: 30),",
     "activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_home.png', size: 30),"),
    ("activeIcon: Image.asset('assets/nav_game.png', width: 30, height: 30),",
     "activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_game.png', size: 30),"),
    ("activeIcon: Image.asset('assets/nav_message.png', width: 30, height: 30),",
     "activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_message.png', size: 30),"),
    ("activeIcon: Image.asset('assets/nav_me.png', width: 30, height: 30),",
     "activeIcon: const _SpinningGradientIcon(assetPath: 'assets/nav_me.png', size: 30),"),
]

for old, new in pairs:
    if code.count(old) != 1:
        raise SystemExit(f"ERROR: কতবার আছে {code.count(old)}: {old[:60]}")
    code = code.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: চারটি activeIcon-এ _SpinningGradientIcon বসানো হয়েছে।")
