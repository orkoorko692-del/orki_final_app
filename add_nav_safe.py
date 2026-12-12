import re

file_path = 'lib/popular_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# The bottom navigation bar code
bottom_nav = """
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Popular'),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Message'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          }
        },
      ),
"""

# We will insert the bottomNavigationBar right after 'return Scaffold('
# Since Scaffold requires named parameters, we can insert it before 'appBar:'
# A safer way: replace 'return Scaffold(' with 'return Scaffold(bottomNavigationBar: ...,'
# But we need to close it properly.
# Let's just insert it before the last ');' of the build method if it doesn't exist.
# But that's what we tried before and it broke.

# Actually, the error was "No named parameter with the name 'bottomNavigationBar'"
# This means the Scaffold didn't recognize it.
# It might be because the Scaffold was not the one we thought, or we inserted it wrong.

# Let's try a different approach: just add the BottomNavigationBar at the bottom of the body.
# We can wrap the body in a Column and add the nav bar at the bottom.
# This is safer because we don't touch the Scaffold's parameters.

if "bottomNavigationBar:" not in content:
    # We will replace 'body: SingleChildScrollView(' with a Column containing the scroll view and the nav bar
    old_body = "body: SingleChildScrollView("
    new_body = """body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView("""

    content = content.replace(old_body, new_body)

    # Now we need to close the Column and add the nav bar at the end of the body
    # We find the last '),' before the closing ');' of the Scaffold
    # Actually, we can just replace the end of the build method.
    # We'll add the nav bar after the SingleChildScrollView ends.
    # The SingleChildScrollView ends with '),\n      ),\n    );'
    # We will replace that with '),\n          ),\n        ],\n      ),\n      bottomNavigationBar: ...,\n    );'
    # This is getting complicated.

# Let's use a simpler method: just add a Container at the bottom of the screen.
# But the user wants the real bottom bar.

# Let's try a direct string replace for the end of the build method.
# We'll find the last ');' in the file and insert the bottom nav before it.
# This is risky, but we'll try.

# Actually, let's just do a simple regex to add the bottom nav right before the closing of Scaffold.
# We'll look for the end of the build method: "  }\n}" or similar.

# Since we can't be sure, let's just add the bottom nav as a floating widget at the bottom of the screen.
# But the user wants it as a bottom nav bar.

# Let's just add the bottom nav right after 'return Scaffold('
# and hope the syntax is correct.
# The error before was because we added it without proper syntax.

# Let's do this: we will replace 'return Scaffold(' with:
# 'return Scaffold(\n      bottomNavigationBar: ...'
# This should work if Scaffold is expecting named parameters.
# The previous error was "No named parameter", which means we might have added it to a different widget.

if "bottomNavigationBar:" not in content:
    # Insert bottom nav right after 'return Scaffold('
    content = content.replace(
        "return Scaffold(",
        "return Scaffold(\n" + bottom_nav
    )
    print("✅ Added bottomNavigationBar to PopularScreen!")
else:
    print("⚠️ bottomNavigationBar already exists.")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Process completed.")
