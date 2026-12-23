f = 'lib/room_screen.dart'
c = open(f, 'r', encoding='utf-8').read()

old = """              callback: (payload) {
                _loadMessages();
              },"""

new = """              callback: (payload) {
                final m = payload['new'] ?? payload['record'] ?? payload;
                if (m == null) return;
                final newMsg = RoomMessage(
                  id: (m['id'] ?? '').toString(),
                  userId: (m['user_id'] ?? '').toString(),
                  userName: (m['user_name'] ?? 'User').toString(),
                  userAvatar: (m['user_avatar'] ?? '').toString(),
                  text: (m['message'] ?? '').toString(),
                  createdAt: DateTime.tryParse((m['created_at'] ?? '').toString()) ?? DateTime.now(),
                );
                if (mounted) {
                  setState(() {
                    _roomMessages.add(newMsg);
                  });
                }
              },"""

if old in c:
    c = c.replace(old, new)
    open(f, 'w', encoding='utf-8').write(c)
    print("✅ Realtime now adds only the new message")
else:
    print("⚠️ callback block not matched — need exact lines")
