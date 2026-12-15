path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old = "const BottomNavigationBarItem("
new = "BottomNavigationBarItem("

count = code.count(old)
if count != 4:
    raise SystemExit(f"ERROR: const BottomNavigationBarItem কতবার আছে: {count} (৪ হওয়ার কথা)")

code = code.replace(old, new)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: ৪টি BottomNavigationBarItem থেকে const সরানো হয়েছে।")
