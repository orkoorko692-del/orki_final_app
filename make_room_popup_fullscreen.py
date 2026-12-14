f = 'lib/room_screen.dart'
c = open(f, 'r', encoding='utf-8').read()

old = """                    showDialog(
                      context: context,
                      builder: (context) => const RoomDetailsPopup(),
                    );"""

new = """                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RoomDetailsPopup()),
                    );"""

if old in c:
    c = c.replace(old, new)
    open(f, 'w', encoding='utf-8').write(c)
    print("✅ RoomDetailsPopup now opens full screen")
else:
    print("⚠️ block not matched — need exact lines")
