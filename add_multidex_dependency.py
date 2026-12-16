path = "android/app/build.gradle.kts"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

if "androidx.multidex" in code:
    raise SystemExit("ERROR: multidex dependency ইতোমধ্যে আছে!")

old = "dependencies {"
new = """dependencies {
    implementation("androidx.multidex:multidex:2.0.1")"""

if old not in code:
    raise SystemExit("ERROR: dependencies ব্লক পাওয়া যায়নি!")

code = code.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: androidx.multidex dependency যোগ হয়েছে।")
