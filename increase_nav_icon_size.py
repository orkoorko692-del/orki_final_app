path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old_icon = "width: 28, height: 28)"
new_icon = "width: 32, height: 32)"
count_icon = code.count(old_icon)
if count_icon != 4:
    raise SystemExit(f"ERROR: width:28,height:28 কতবার আছে: {count_icon} (৪ হওয়ার কথা)")
code = code.replace(old_icon, new_icon)

old_size = "size: 30),"
new_size = "size: 34),"
count_size = code.count(old_size)
if count_size != 4:
    raise SystemExit(f"ERROR: size:30 কতবার আছে: {count_size} (৪ হওয়ার কথা)")
code = code.replace(old_size, new_size)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: আনসিলেক্টেড 28->32 এবং সিলেক্টেড 30->34 করা হয়েছে।")
