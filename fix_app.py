import os
import re

def fix_flutter_errors():
    count = 0
    for root, dirs, files in os.walk("lib"):
        for file in files:
            if file.endswith(".dart"):
                file_path = os.path.join(root, file)
                with open(file_path, "r", encoding="utf-8") as f:
                    content = f.read()

                # 'Null' is not a subtype of 'String' এরর ফিক্স করা
                # এটি 'as String' কে 'as String? ?? ""' এ পরিবর্তন করবে
                new_content = re.sub(r'as String\b(?!\?)', 'as String? ?? ""', content)
                
                if new_content != content:
                    with open(file_path, "w", encoding="utf-8") as f:
                        f.write(new_content)
                    count += 1
    print(f"✅ সফলভাবে {count} টি ফাইলে এরর ফিক্স করা হয়েছে!")

fix_flutter_errors()
