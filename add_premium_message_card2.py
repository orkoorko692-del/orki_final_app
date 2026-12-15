import re

path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# itemBuilder-এর ভেতরের পুরনো ব্লক (return Align ... }; পর্যন্ত) রেজেক্স দিয়ে খুঁজি
pattern = re.compile(
    r"itemBuilder:\s*\(context,\s*index\)\s*\{.*?return\s+Align\(.*?\n\s*\},\s*\n\s*\),",
    re.DOTALL,
)

match = pattern.search(code)
if not match:
    raise SystemExit("ERROR: itemBuilder ব্লক রেজেক্সে পাওয়া যায়নি!")

replacement = """itemBuilder: (context, index) {
              return _buildPremiumMessage(index);
            },
          ),"""

code = code[:match.start()] + replacement + code[match.end():]

# নতুন মেথড _buildPremiumMessage যোগ করি (শেষ '}' এর আগে)
method = """
  Widget _buildPremiumMessage(int index) {
    final String text = _roomMessages[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundImage: AssetImage('assets/icon_fruity.png'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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

last_brace = code.rfind("}")
if last_brace == -1:
    raise SystemExit("ERROR: ফাইলের শেষ '}' পাওয়া যায়নি!")

code = code[:last_brace] + method + "\n" + code[last_brace:]

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: _buildPremiumMessage যোগ ও itemBuilder রেজেক্সে আপডেট হয়েছে।")
