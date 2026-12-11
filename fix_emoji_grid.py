import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

pattern = r"void _showEmojiMenu\(BuildContext context\) \{.*?\n  \}"

new_func = """void _showEmojiMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(15),
          decoration: const BoxDecoration(
            color: Color(0xFF2C2C3E), // Solid dark background
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Emojis',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        // TODO: Send broadcast and show animation
                      },
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Lottie.asset('assets/emoji${index + 1}.json'),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }"""

content = re.sub(pattern, new_func, content, flags=re.DOTALL)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully updated Emoji Grid with 10 emojis!")
