path = "lib/room_details_popup.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old1 = "insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 40),"
new1 = "insetPadding: EdgeInsets.zero,"

old2 = "borderRadius: BorderRadius.circular(20),"
new2 = "borderRadius: BorderRadius.zero,"

if old1 not in code:
    raise SystemExit("ERROR: insetPadding লাইন পাওয়া যায়নি!")
if old2 not in code:
    raise SystemExit("ERROR: borderRadius(20) লাইন পাওয়া যায়নি!")

code = code.replace(old1, new1, 1)
code = code.replace(old2, new2, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: insetPadding শূন্য ও borderRadius শূন্য করা হয়েছে।")
