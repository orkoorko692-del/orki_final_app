path = "android/app/src/main/AndroidManifest.xml"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

if "READ_MEDIA_AUDIO" in code:
    raise SystemExit("ERROR: পারমিশন ইতোমধ্যে আছে!")

old = '<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
new = '''<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.INTERNET"/>'''

if old not in code:
    raise SystemExit("ERROR: <manifest> লাইন পাওয়া যায়নি!")

code = code.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: READ_MEDIA_AUDIO, READ_EXTERNAL_STORAGE, INTERNET পারমিশন যোগ হয়েছে।")
