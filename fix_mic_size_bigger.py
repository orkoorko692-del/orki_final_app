path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

seat_start = code.find("Widget _buildSeat(")
if seat_start == -1:
    # নতুন নাম होতে পারে _buildGlassIcon
    seat_start = code.find("Widget _buildGlassIcon(")
if seat_start == -1:
    raise SystemExit("ERROR: seat builder function পাওয়া যায়নি!")

chat_start = code.find("void _showChatBox", seat_start)
if chat_start == -1:
    raise SystemExit("ERROR: _showChatBox পাওয়া যায়নি!")

seat_block = code[seat_start:chat_start]

# বর্তমান মান যাচাই (৪৮, ২৪, ১১)
required = ["width: 48,", "height: 48,", "size: 24)", "fontSize: 11,"]
for r in required:
    if r not in seat_block:
        raise SystemExit(f"ERROR: '{r}' পাওয়া যায়নি! আগের পরিবর্তন ঠিক আছে কি না দেখুন।")

seat_block_new = seat_block.replace("width: 48,", "width: 64,", 1)
seat_block_new = seat_block_new.replace("height: 48,", "height: 64,", 1)
seat_block_new = seat_block_new.replace("size: 24)", "size: 32)", 1)
seat_block_new = seat_block_new.replace("fontSize: 11,", "fontSize: 14,", 1)

# নিচের SizedBox(height: 4) → 6 (শুধু seat_block-এর ভেতরে প্রথমটি)
seat_block_new = seat_block_new.replace("const SizedBox(height: 4),", "const SizedBox(height: 6),", 1)

code_new = code[:seat_start] + seat_block_new + code[chat_start:]

with open(path, "w", encoding="utf-8") as f:
    f.write(code_new)

print("SUCCESS: মাইক ৪৮->৬৪, আইকন ২৪->৩২, ফন্ট ১১->১৪, ফাঁকা ৪->৬ করা হয়েছে।")
