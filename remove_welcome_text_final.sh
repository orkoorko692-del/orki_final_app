#!/bin/bash

cat << 'PYEOF' > remove_welcome.py
import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r') as f:
    content = f.read()

# ১. "Welcome to Orki" লেখাটার পুরো ব্লকটি খুঁজে বের করা এবং মুছে ফেলা
old_block = """Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Text(
                        'Welcome to Orki. Please respect each other and chat in a decent manner.',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11, // আগে ছোট করা হলো
                          fontWeight: FontWeight.w500,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(1, 1)),
                            Shadow(color: Colors.black, blurRadius: 4, offset: Offset(-1, -1)),
                          ]
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),"""

# ২. মুছে ফেলা
if old_block in content:
    content = content.replace(old_block, "")
    print("Success! Welcome text block removed.")
else:
    # যদি স্পেসিং ভিন্ন হয়, তবে রেজেক্স দিয়ে চেষ্টা
    pattern = r"Padding\(\s*padding:\s*const\s*EdgeInsets\.symmetric\(horizontal:\s*20,\s*vertical:\s*10\),\s*child:\s*Text\(\s*'Welcome to Orki\..*?\),\s*style:\s*const\s*TextStyle\(.*?\),\s*\),\s*\),"
    content = re.sub(pattern, "", content, flags=re.DOTALL)
    print("Tried regex removal for Welcome text.")

with open(file_path, 'w') as f:
    f.write(content)
PYEOF

python remove_welcome.py

# ৩. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Removed Welcome to Orki text block completely"
git push origin main

echo "Done! Check GitHub Actions."
