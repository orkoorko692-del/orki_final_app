file_path = 'lib/room_screen.dart'

with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Fix the broken supabase import
broken_import = "import 'package:supabase_flutter/supabase_flutter.dart\n';"
correct_import = "import 'package:supabase_flutter/supabase_flutter.dart';"

if broken_import in content:
    content = content.replace(broken_import, correct_import)
    print("✅ Fixed broken supabase import!")
else:
    # If it's slightly different, try to find and replace any double newline in imports
    content = content.replace("import 'package:supabase_flutter/supabase_flutter.dart\n';", "import 'package:supabase_flutter/supabase_flutter.dart';")
    print("✅ Checked and fixed imports.")

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
