path = "android/app/build.gradle.kts"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

if "multiDexEnabled" in code:
    raise SystemExit("ERROR: multiDexEnabled ইতোমধ্যে আছে!")

old = """        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion"""

new = """        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        multiDexEnabled = true"""

if old not in code:
    raise SystemExit("ERROR: minSdk/targetSdk ব্লক পাওয়া যায়নি!")

code = code.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: multiDexEnabled = true যোগ হয়েছে।")
