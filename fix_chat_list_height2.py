path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# ১) height: 420, → 280,  (কমেন্ট অক্ষুণ্ণ থাকবে, শুধু সংখ্যা বদলাবে)
if code.count("height: 420,") != 1:
    raise SystemExit(f"ERROR: height: 420, কতবার আছে: {code.count('height: 420,')}")
code = code.replace("height: 420,", "height: 280,", 1)

# ২) margin: const EdgeInsets.only(top: 60, bottom: 0), → bottom: 90
old_margin = "margin: const EdgeInsets.only(top: 60, bottom: 0),"
new_margin = "margin: const EdgeInsets.only(top: 60, bottom: 90),"
if code.count(old_margin) != 1:
    raise SystemExit(f"ERROR: margin লাইন কতবার আছে: {code.count(old_margin)}")
code = code.replace(old_margin, new_margin, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: height 420->280 এবং margin bottom 0->90 করা হয়েছে।")
