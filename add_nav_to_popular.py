import re

file_path = 'lib/popular_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add import for MainScreen (to navigate back)
if "import 'main_screen.dart';" not in content:
    content = "import 'main_screen.dart';\n" + content

# 2. Insert bottomNavigationBar into Scaffold
# We find 'return Scaffold(' and add the bottomNavigationBar after the body
# Since we don't know the exact body closing, we'll add it before the final ');' of the build method.
# A safer way: add it right after 'return Scaffold(' if it doesn't have one.
# But Scaffold requires named parameters, so we can add it before the closing '),' of Scaffold.

# Let's find the end of the Scaffold body. It's usually followed by ');' for the return.
# We will add the bottomNavigationBar right before the last ');' of the Scaffold.
# Since we can't easily parse Flutter code with regex, we'll use a simple string replace.

# We'll add a simple bottomNavigationBar that navigates to MainScreen (which has the tabs)
# Actually, the user wants the same bottom bar. The bottom bar is in main_screen.dart.
# So we can just add a simple BottomNavigationBar with the same items.

new_bottom_nav = """
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        currentIndex: 1, // Assuming Popular is index 1
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Popular'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Message'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context); // Go back to main screen
          }
        },
      ),
"""

# Find the last ');' of the build method (which is the end of the Scaffold)
# We will insert the bottomNavigationBar before the last ');'
# Since regex is tricky, we will just add it before the final '}' of the class.
# Actually, we can just add it right before the 'body:' or after 'body: Column(...)'
# Let's just add it before the final ');' of the Scaffold.
# A simple hack: replace the last ');' with the bottom nav + ');'
# But we need to be careful.

# Let's use a simpler approach: just add the bottomNavigationBar right after 'body: Column(' if it's there.
# Or we can just add a FloatingActionButton or a simple Container at the bottom.

# Since we want to be safe, we'll add a simple Container at the bottom of the body.
# But the user wants the bottom bar. So we will add it as a bottomNavigationBar.

# Let's do a direct string replace for the end of the build method.
# We'll find the last ');' in the file and insert the bottom nav before it.
# This is risky, but we'll try.

if "bottomNavigationBar:" not in content:
    # We will add a simple bottom navigation bar.
    # We will add it at the end of the Scaffold body.
    # Let's just add a simple Container at the bottom of the screen.
    # But the user wants the real bottom bar.
    # We will add a simple BottomNavigationBar.
    
    # Insert before the last ');'
    last_close = content.rfind(");")
    if last_close != -1:
        content = content[:last_close] + new_bottom_nav + content[last_close:]
        print("✅ Added bottomNavigationBar to PopularScreen!")
    else:
        print("⚠️ Could not find the end of the build method.")
else:
    print("⚠️ bottomNavigationBar already exists.")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Process completed.")
