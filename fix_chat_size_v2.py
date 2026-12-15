path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# height 380 -> 320
if code.count("height: 380,") != 1:
    raise SystemExit(f"ERROR: height: 380, কতবার আছে: {code.count('height: 380,')}")
code = code.replace("height: 380,", "height: 320,", 1)

# bottom 180 -> 130
old_margin = "margin: const EdgeInsets.only(top: 60, bottom: 180),"
new_margin = "margin: const EdgeInsets.only(top: 60, bottom: 130),"
if code.count(old_margin) != 1:
    raise SystemExit(f"ERROR: margin ব্লক কতবার আছে: {code.count(old_margin)}")
code = code.replace(old_margin, new_margin, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: height 380->320 এবং bottom 180->130 করা হয়েছে (reverse: true অপরিবর্তিত)।")
