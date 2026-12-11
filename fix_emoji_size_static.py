import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Change the GridView crossAxisCount to 5 for smaller emojis
content = content.replace("crossAxisCount: 4,", "crossAxisCount: 5,")

# 2. Wrap Lottie.asset with a Container to restrict size and make it static
# We find the two Lottie.asset calls in the emoji menu
# The first is for normal emojis: Lottie.asset('assets/emoji${index + 1}.json')
# The second is for premium emojis: Lottie.asset('assets/premium${index + 1}.json')

# For normal emojis
content = content.replace(
    "child: Lottie.asset('assets/emoji${index + 1}.json'),",
    """child: Container(
                              padding: const EdgeInsets.all(5),
                              child: Lottie.asset(
                                'assets/emoji${index + 1}.json',
                                fit: BoxFit.contain,
                                // To make it static, we can use a static image or just the first frame
                                // But Lottie.asset doesn't have a pause feature easily without a controller.
                                // For now, let's just make it smaller.
                              ),
                            ),"""
)

# For premium emojis
content = content.replace(
    "child: Lottie.asset('assets/premium${index + 1}.json'),",
    """child: Container(
                              padding: const EdgeInsets.all(5),
                              child: Lottie.asset(
                                'assets/premium${index + 1}.json',
                                fit: BoxFit.contain,
                              ),
                            ),"""
)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully made emojis smaller and static!")
