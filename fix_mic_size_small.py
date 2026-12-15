path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# নিশ্চিত করি আমরা _buildSeat ফাংশনটাই ধরছি
seat_start = code.find("Widget _buildSeat(")
if seat_start == -1:
    raise SystemExit("ERROR: _buildSeat পাওয়া যায়নি!")

# _buildSeat এর শেষ বন্ধনী পর্যন্ত অংশ আলাদা করি
# (পরের void _showChatBox পর্যন্ত)
chat_start = code.find("void _showChatBox", seat_start)
if chat_start == -1:
    raise SystemExit("ERROR: _showChatBox পাওয়া যায়নি!")

seat_block = code[seat_start:chat_start]

# পুরনো মানগুলো যাচাই
checks = [
    ("width: 40,", True),
    ("height: 40,", True),
    ("size: 20)", True),
    ("fontSize: 10,", True),
]
for s, _ in checks:
    if s not in seat_block:
        raise SystemExit(f"ERROR: '{s}' _buildSeat এর ভেতরে পাওয়া যায়নি!")

# পরিবর্তনগুলো করি
seat_block_new = seat_block.replace("width: 40,", "width: 48,", 1)
seat_block_new = seat_block_new.replace("height: 40,", "height: 48,", 1)
seat_block_new = seat_block_new.replace("size: 20)", "size: 24)", 1)
seat_block_new = seat_block_new.replace("fontSize: 10,", "fontSize: 11,", 1)

code_new = code[:seat_start] + seat_block_new + code[chat_start:]

with open(path, "w", encoding="utf-8") as f:
    f.write(code_new)

print("SUCCESS: মাইকের সাইজ ৪০->৪৮, আইকন ২০->২৪, ফন্ট ১০->১১ করা হয়েছে।")
