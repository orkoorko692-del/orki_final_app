path = "pubspec.yaml"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old = """  lottie: ^3.1.3
dev_dependencies:"""

new = """  lottie: ^3.1.3
  on_audio_query: ^2.9.0
  just_audio: ^0.9.36
  permission_handler: ^11.0.1
dev_dependencies:"""

if old not in code:
    raise SystemExit("ERROR: lottie লাইন বা dev_dependencies পাওয়া যায়নি!")

code = code.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: on_audio_query, just_audio, permission_handler যোগ হয়েছে।")
