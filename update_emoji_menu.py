import re

file_path = 'lib/room_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Find the existing _showEmojiMenu function and replace its body
new_function = """
  void _showEmojiMenu(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 3, // We will start with 3 emojis
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    // Here we will add the logic to show the animation on the mic
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Lottie.asset('assets/lottie.json'),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
"""

# Replace the old function with the new one
pattern = r"void _showEmojiMenu\(BuildContext context\) \{.*?\n  \}"
content = re.sub(pattern, new_function, content, flags=re.DOTALL)

# Ensure Lottie is imported
if "import 'package:lottie/lottie.dart';" not in content:
    content = "import 'package:lottie/lottie.dart';\n" + content
    print("✅ Added Lottie import!")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Updated _showEmojiMenu with Lottie animation!")
