path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# ১) itemBuilder-এর ভেতরের পুরনো কোডটুকু খুঁজে বের করি
old_item = """            itemBuilder: (context, index) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 5),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _roomMessages[index],
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              );
            },"""

new_item = """            itemBuilder: (context, index) {
              return _buildPremiumMessage(index);
            },"""

if old_item not in code:
    raise SystemExit("ERROR: পুরনো itemBuilder ব্লক পাওয়া যায়নি!")

code = code.replace(old_item, new_item, 1)

# ২) নতুন মেথড যোগ করি — ক্লাসের শেষে (শেষ '}' এর আগে)
method = """
  Widget _buildPremiumMessage(int index) {
    final String text = _roomMessages[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // অ্যাভাটার
          const CircleAvatar(
            radius: 20,
            backgroundImage: AssetImage('assets/icon_fruity.png'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // নাম + ব্যাজের সারি
                Row(
                  children: [
                    const Text(
                      'ZODIAC',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    // ফ্যামিলি ব্যাজ
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'ZODIA..',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // SVIP1 ব্যাজ
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.teal.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'SVIP1',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // সেন্ড লেভেল (হলুদ)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '70',
                        style: TextStyle(color: Colors.black, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 3),
                    // রিসিভ লেভেল (গোলাপি)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.pinkAccent.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '72',
                        style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // মেসেজ বাবল
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
"""

# ক্লাসের শেষ '}' এর আগে মেথড বসাই
last_brace = code.rfind("}")
if last_brace == -1:
    raise SystemExit("ERROR: ফাইলের শেষ '}' পাওয়া যায়নি!")

code = code[:last_brace] + method + "\n" + code[last_brace:]

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: _buildPremiumMessage যোগ ও itemBuilder আপডেট হয়েছে।")
