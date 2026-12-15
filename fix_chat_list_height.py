path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old_height = "height: 420, // উচ্চতা বাড়ানো হয়েছে"
new_height = "height: 280, // উচ্চতা কমানো হয়েছে যাতে নিচের বাটনে না ঢোকে"

if old_height not in code:
    raise SystemExit("ERROR: height: 420 লাইন (কমেন্টসহ) পাওয়া যায়নি!")

code = code.replace(old_height, new_height, 1)

old_margin = "margin: const EdgeInsets.only(top: 60, bottom: 0), // উপরে-নিচে ফাঁকা জায়গা"
new_margin = "margin: const EdgeInsets.only(top: 60, bottom: 90), // নিচের বাটনের উপরে শেষ হবে"

if old_margin not in code:
    raise SystemExit("ERROR: margin ব্লক (কমেন্টসহ) পাওয়া যায়নি!")

code = code.replace(old_margin, new_margin, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: মেসেজ বক্সের height 420->280 এবং bottom margin 0->90 করা হয়েছে (top: 60 অপরিবর্তিত)।")
