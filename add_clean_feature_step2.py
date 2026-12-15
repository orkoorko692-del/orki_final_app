path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# নিশ্চিত করি ধাপ ১ আগে হয়েছে (_cleanRoomMessages আছে)
if "_cleanRoomMessages" not in code:
    raise SystemExit("ERROR: আগে ধাপ ১ (add_clean_feature_step1.py) চালাননি!")

old_block = """              var tool = tools[index];
              return Column(
                children: [
                  Container("""

new_block = """              var tool = tools[index];
              return GestureDetector(
                onTap: () {
                  if (tool['name'] == 'Clean') {
                    _cleanRoomMessages(context);
                  }
                },
                child: Column(
                  children: [
                    Container("""

if old_block not in code:
    raise SystemExit("ERROR: itemBuilder-এর Column ব্লক পাওয়া যায়নি!")

code = code.replace(old_block, new_block, 1)

# Column-এর ক্লোজিং ঠিক করতে হবে — Column(...) এখন GestureDetector(child: Column(...))।
# বর্তমান结构中最后一个 '],\n              );' -> '],\n                ),\n              );'
old_close = """                  ],
                );
              },"""

new_close = """                  ],
                ),
              );
              },"""

if old_close not in code:
    raise SystemExit("ERROR: itemBuilder-এর ক্লোজিং ব্লক পাওয়া যায়নি!")

code = code.replace(old_close, new_close, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: GestureDetector + onTap (শুধু Clean-এ) যোগ হয়েছে।")
