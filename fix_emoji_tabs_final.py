import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Pattern to find the _showEmojiMenu function
pattern = r"void _showEmojiMenu\(BuildContext context\) \{.*?\n  \}"

# The new code with 2 icon-only tabs. 
# First tab has 27 emojis. Second tab has premium emojis (we use premium1 to premium15 for now).
new_func = """void _showEmojiMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return DefaultTabController(
          length: 2,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.45,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Colors.amber,
                  labelPadding: EdgeInsets.zero,
                  tabs: [
                    Tab(icon: Icon(Icons.emoji_emotions_outlined)),
                    Tab(icon: Icon(Icons.star_outline)),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Tab 1: Normal Emojis (1 to 27)
                      GridView.builder(
                        padding: const EdgeInsets.all(15),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 27,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Lottie.asset('assets/emoji${index + 1}.json'),
                          );
                        },
                      ),
                      // Tab 2: Premium Emojis (premium1 to premium15)
                      GridView.builder(
                        padding: const EdgeInsets.all(15),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: 15,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Lottie.asset('assets/premium${index + 1}.json'),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }"""

content = re.sub(pattern, new_func, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated Emoji Menu with 27 normal and 15 premium emojis!")
