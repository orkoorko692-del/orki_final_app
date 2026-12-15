path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old = "_roomMessages.add(msg)"
new = "_roomMessages.insert(0, msg)"

count = code.count(old)
if count != 2:
    raise SystemExit(f"ERROR: _roomMessages.add(msg) কতবার আছে: {count} (২ হওয়ার কথা)")

code = code.replace(old, new)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: ২ জায়গায় _roomMessages.add(msg) -> insert(0, msg) করা হয়েছে।")
