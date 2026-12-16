path = ".github/workflows/build.yml"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# flutter-version লাইনটি সরিয়ে দিই (channel: stable থাকবে)
old = "          flutter-version: '3.19.0'\n"
if old not in code:
    raise SystemExit("ERROR: flutter-version লাইন পাওয়া যায়নি!")
code = code.replace(old, "", 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: flutter-version সরানো হয়েছে, এখন channel: stable ব্যবহার হবে।")
