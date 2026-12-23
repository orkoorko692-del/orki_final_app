f = 'lib/room_screen.dart'
c = open(f, 'r', encoding='utf-8').read()

old = """                final m = payload.newRecord;
                if (m != null) {
                  final newMsg = RoomMessage(
                    id: (m["id"] ?? "").toString(),
                    userId: (m["user_id"] ?? "").toString(),
                    userName: (m["user_name"] ?? "User").toString(),
                    userAvatar: (m["user_avatar"] ?? "").toString(),
                    text: (m["message"] ?? "").toString(),
                    createdAt: DateTime.tryParse((m["created_at"] ?? "").toString()) ?? DateTime.now(),
                  );
                  if (mounted) {
                    setState(() {
                      _roomMessages.add(newMsg);
                    });
                  }
                }"""

new = """                final m = payload.newRecord;
                if (m != null) {
                  final uid = (m["user_id"] ?? "").toString();
                  final txt = (m["message"] ?? "").toString();
                  final mid = (m["id"] ?? "").toString();
                  final cAt = DateTime.tryParse((m["created_at"] ?? "").toString()) ?? DateTime.now();
                  String uname = "User";
                  String uavatar = "";
                  if (uid.isNotEmpty) {
                    try {
                      final u = await Supabase.instance.client
                          .from("users")
                          .select("name, avatar_url")
                          .eq("id", uid)
                          .maybeSingle();
                      if (u != null) {
                        uname = (u["name"] ?? "User").toString();
                        uavatar = (u["avatar_url"] ?? "").toString();
                      }
                    } catch (_) {}
                  }
                  final newMsg = RoomMessage(
                    id: mid,
                    userId: uid,
                    userName: uname,
                    userAvatar: uavatar,
                    text: txt,
                    createdAt: cAt,
                  );
                  if (mounted) {
                    setState(() {
                      _roomMessages.add(newMsg);
                    });
                  }
                }"""

if old in c:
    c = c.replace(old, new)
    # callback must be async to await
    c = c.replace("callback: (payload) {\n                final m = payload.newRecord;",
                  "callback: (payload) async {\n                final m = payload.newRecord;")
    open(f, 'w', encoding='utf-8').write(c)
    print("✅ Realtime now fetches user name + avatar from users table")
else:
    print("⚠️ callback block not matched — need exact lines")
