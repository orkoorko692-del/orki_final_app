path = ".github/workflows/build.yml"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# ১) flutter create . সরানো (এটা আমাদের android/ পরিবর্তন মুছে দেয়)
old_create = "      - run: flutter create .\n"
if old_create not in code:
    raise SystemExit("ERROR: 'flutter create .' স্টেপ পাওয়া যায়নি!")
code = code.replace(old_create, "", 1)

# ২) flutter build apk --debug → yes | flutter build apk --debug
old_build = "      - run: flutter build apk --debug"
new_build = "      - run: yes | flutter build apk --debug"
if old_build not in code:
    raise SystemExit("ERROR: 'flutter build apk --debug' স্টেপ পাওয়া যায়নি!")
code = code.replace(old_build, new_build, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: flutter create . সরানো হয়েছে এবং build কমান্ডে 'yes |' যোগ হয়েছে।")
