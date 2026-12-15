path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

if code.count("height: 280,") != 1:
    raise SystemExit(f"ERROR: height: 280, কতবার আছে: {code.count('height: 280,')}")

code = code.replace("height: 280,", "height: 380,", 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: height 280 -> 380 করা হয়েছে।")
