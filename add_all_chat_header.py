f = 'lib/room_screen.dart'
c = open(f, 'r', encoding='utf-8').read()

marker = "                // === মেসেজ লিস্ট (রুমের স্ক্রিনে) ===\n                if (_roomMessages.isNotEmpty)"

header = """                // === ছোট All / Chat হেডার ===
                Padding(
                  padding: const EdgeInsets.only(left: 20, bottom: 4),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: const Text(
                          'All',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () {},
                        child: const Text(
                          'Chat',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // === মেসেজ লিস্ট (রুমের স্ক্রিনে) ===
                if (_roomMessages.isNotEmpty)"""

if marker in c:
    c = c.replace(marker, header)
    open(f, 'w', encoding='utf-8').write(c)
    print("✅ Added All / Chat header above message list")
else:
    print("⚠️ marker not matched — need exact lines")
