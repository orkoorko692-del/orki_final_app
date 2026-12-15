path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old_margin = "margin: const EdgeInsets.only(top: 60, bottom: 130),"
new_margin = "margin: const EdgeInsets.only(top: 60, bottom: 180),"

if code.count(old_margin) != 1:
    raise SystemExit(f"ERROR: margin ব্লক কতবার আছে: {code.count(old_margin)}")

code = code.replace(old_margin, new_margin, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: bottom 130 -> 180 করা হয়েছে (height 380, top 60 অপরিবর্তিত)।")
