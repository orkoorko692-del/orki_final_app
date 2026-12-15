path = "lib/room_details_popup.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# ১) Dialog(...) -> Scaffold(...) এবং insetPadding সরানো
old_head = """    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 40),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A).withOpacity(0.95), // ডার্ক ব্যাকগ্রাউন্ড
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12, width: 1),
        ),"""

new_head = """    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFF1E1E1E),"""

if old_head not in code:
    # একটু ভিন্ন ফরম্যাট হলে (হোয়াইটস্পেস) সেটাও ধরার চেষ্টা করি
    import re
    pattern = r"return Dialog\(\s*backgroundColor:\s*Colors\.transparent,\s*insetPadding:\s*const EdgeInsets\.symmetric\(horizontal:\s*10,\s*vertical:\s*40\),\s*child:\s*Container\(\s*width:\s*double\.infinity,\s*decoration:\s*BoxDecoration\(\s*color:\s*const Color\(0xFF2A2A2A\)\.withOpacity\(0\.95\),[^)]*\),\s*borderRadius:\s*BorderRadius\.circular\(20\),\s*border:\s*Border\.all\(color:\s*Colors\.white12,\s*width:\s*1\),\s*\),"
    match = re.search(pattern, code)
    if not match:
        raise SystemExit("ERROR: Dialog হেডার ব্লক খুঁজে পাওয়া যায়নি!")
    code = code[:match.start()] + new_head + code[match.end():]
else:
    code = code.replace(old_head, new_head, 1)

# ২) শেষের দিকে Dialog-এর ক্লোজিং ব্র্যাকেটের সাথে Scaffold/SafeArea/Container বন্ধ করতে হবে।
# বর্তমান ফাইলের শেষে কেমন আছে তা দেখি: সাধারণত
#       ),
#     );
#   }
# }
# এটাকে বদলে দিতে হবে:
#           ),
#         ),
#       ),
#     );
#   }
# }

# নিশ্চিত করি শেষে ঠিক আছে কি না
if not code.rstrip().endswith("}"):
    raise SystemExit("ERROR: ফাইলের শেষে '}' নেই!")

# শেষ অংশে (শেষ ৪০০ অক্ষরে) '      ),\n    );\n  }\n}' খুঁজি
tail_idx = code.rfind("      ),\n    );\n  }\n}")
if tail_idx == -1:
    # বিকল্প: '    );\n  }\n}' খুঁজি
    tail_idx = code.rfind("    );\n  }\n}")
    if tail_idx == -1:
        raise SystemExit("ERROR: ফাইলের শেষ ক্লোজিং ব্লক খুঁজে পাওয়া যায়নি!")

# শেষের এই অংশের আগে অতিরিক্ত ক্লোজিং যোগ করতে হবে:
# Container, SafeArea, Scaffold বন্ধ করার জন্য ৩টি অতিরিক্ত ')' দরকার
# বর্তমান: '      ),\n    );\n  }\n}' -> '          ),\n        ),\n      ),\n    );\n  }\n}'

if code.endswith("      ),\n    );\n  }\n}"):
    code = code[:-len("      ),\n    );\n  }\n}")] + """          ),
        ),
      ),
    );
  }
}"""
elif code.endswith("    );\n  }\n}"):
    code = code[:-len("    );\n  }\n}")] + """          ),
        ),
      ),
    );
  }
}"""
else:
    raise SystemExit("ERROR: শেষের ক্লোজিং প্যাটার্ন অপ্রত্যাশিত!")

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: RoomDetailsPopup ফুল স্ক্রিন Scaffold-এ রূপান্তরিত হয়েছে।")
