import re

file_path = 'lib/main.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add services import
if "import 'package:flutter/services.dart';" not in content:
    content = "import 'package:flutter/services.dart';\n" + content

# 2. Inside main(), before runApp, set the system UI overlay style
# Insert after WidgetsFlutterBinding.ensureInitialized();
if "SystemChrome.setSystemUIOverlayStyle" not in content:
    content = content.replace(
        "WidgetsFlutterBinding.ensureInitialized();",
        """WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
    ),
  );"""
    )

# 3. Add systemOverlayStyle to ThemeData
if "systemOverlayStyle" not in content:
    content = content.replace(
        "primaryColor: Colors.amber,",
        """primaryColor: Colors.amber,
        appBarTheme: const AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle(
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarDividerColor: Colors.transparent,
            statusBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.dark,
            statusBarIconBrightness: Brightness.dark,
          ),
        ),"""
    )

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully set transparent system navigation bar!")
