path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# আনসিলেক্টেড: 32 -> 30
old_icon = "width: 32, height: 32)"
new_icon = "width: 30, height: 30)"
count_icon = code.count(old_icon)
if count_icon != 4:
    raise SystemExit(f"ERROR: width:32,height:32 কতবার আছে: {count_icon} (৪ হওয়ার কথা)")
code = code.replace(old_icon, new_icon)

# সিলেক্টেড: 34 -> 32
old_size = "size: 34),"
new_size = "size: 32),"
count_size = code.count(old_size)
if count_size != 4:
    raise SystemExit(f"ERROR: size:34 কতবার আছে: {count_size} (৪ হওয়ার কথা)")
code = code.replace(old_size, new_size)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: আনসিলেক্টেড 32->30 এবং সিলেক্টেড 34->32 করা হয়েছে।")
