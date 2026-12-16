import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'user_profile.dart';

class SmPost {
  final String text;
  final List<String> mediaPaths;
  final DateTime time;
  final String userName;
  final String userId;
  final int svip;
  int likes;
  final List<Map<String, String>> comments;
  bool liked;

  SmPost({
    required this.text,
    this.mediaPaths = const [],
    required this.time,
    required this.userName,
    required this.userId,
    required this.svip,
    this.likes = 0,
    List<Map<String, String>>? comments,
    this.liked = false,
  }) : comments = comments ?? [];
}

class OrkiSmPage extends StatefulWidget {
  const OrkiSmPage({super.key});
  @override
  State<OrkiSmPage> createState() => _OrkiSmPageState();
}

class _OrkiSmPageState extends State<OrkiSmPage> with SingleTickerProviderStateMixin {
  late AnimationController _shine;
  int _tab = 0;
  final ImagePicker _picker = ImagePicker();
  final List<SmPost> _posts = [];
  String _myName = 'orko';
  String _myId = '56005600';
  int _mySvip = 0;

  final List<String> _feedTabs = ['For You', 'Following', 'Trending'];

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _loadMe();
  }

  Future<void> _loadMe() async {
    final n = await UserProfile.getName();
    final id = await UserProfile.getId();
    final s = await UserProfile.getSvip();
    if (!mounted) return;
    setState(() {
      _myName = n;
      _myId = id;
      _mySvip = s;
    });
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  Future<void> _openComposer() async {
    final ctrl = TextEditingController();
    final List<String> picked = [];
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Container(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              decoration: const BoxDecoration(
                color: Color(0xFF24143A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(radius: 18, backgroundColor: Colors.purpleAccent, child: Icon(Icons.person, color: Colors.white, size: 20)),
                          const SizedBox(width: 10),
                          Text(_myName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          if (_mySvip > 0) ...[
                            const SizedBox(width: 8),
                            _svipBadge(_mySvip),
                          ],
                          const Spacer(),
                          IconButton(icon: const Icon(Icons.close, color: Colors.white70), onPressed: () => Navigator.pop(ctx)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: ctrl,
                        maxLines: 4,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: "What's on your mind?",
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (picked.isNotEmpty)
                        SizedBox(
                          height: 80,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: picked.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (_, i) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(File(picked[i]), width: 80, height: 80, fit: BoxFit.cover),
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _composerBtn(Icons.photo, 'Photo', Colors.greenAccent, () async {
                            final x = await _picker.pickImage(source: ImageSource.gallery);
                            if (x != null) setSheet(() => picked.add(x.path));
                          }),
                          const SizedBox(width: 10),
                          _composerBtn(Icons.videocam, 'Video', Colors.redAccent, () async {
                            final x = await _picker.pickVideo(source: ImageSource.gallery);
                            if (x != null) setSheet(() => picked.add(x.path));
                          }),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            final txt = ctrl.text.trim();
                            if (txt.isEmpty && picked.isEmpty) return;
                            setState(() {
                              _posts.insert(
                                0,
                                SmPost(
                                  text: txt,
                                  mediaPaths: List.from(picked),
                                  time: DateTime.now(),
                                  userName: _myName,
                                  userId: _myId,
                                  svip: _mySvip,
                                ),
                              );
                            });
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8A4FFF),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          child: const Text('Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _svipBadge(int svip) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFD4A017), Color(0xFF8A4FFF)]),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text('SVIP$svip', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _composerBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedBuilder(
              animation: _shine,
              builder: (context, _) {
                final t = _shine.value;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-1 + 2 * t, 0),
                      end: Alignment(1 + 2 * t, 0),
                      colors: const [Color(0xFF8A4FFF), Color(0xFF6A1B9A), Color(0xFF8A4FFF)],
                    ),
                  ),
                  child: Row(
                    children: const [
                      Text('Orki S/M',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                      Spacer(),
                      Icon(Icons.notifications_none, color: Colors.white, size: 24),
                      SizedBox(width: 14),
                      Icon(Icons.message_outlined, color: Colors.white, size: 24),
                      SizedBox(width: 14),
                      Icon(Icons.search, color: Colors.white, size: 24),
                    ],
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(_feedTabs.length, (i) {
                  final selected = _tab == i;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _tab = i),
                    child: Column(
                      children: [
                        Text(_feedTabs[i],
                            style: TextStyle(
                                color: selected ? Colors.black87 : Colors.black45,
                                fontSize: 14,
                                fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
                        const SizedBox(height: 4),
                        Container(width: 40, height: 3, color: selected ? const Color(0xFF8A4FFF) : Colors.transparent),
                      ],
                    ),
                  );
                }),
              ),
            ),
            GestureDetector(
              onTap: _openComposer,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(color: const Color(0xFFF3ECFF), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF8A4FFF).withOpacity(0.2))),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 18, backgroundColor: Color(0xFF8A4FFF), child: Icon(Icons.person, color: Colors.white, size: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(_myName, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(width: 6),
                              if (_mySvip > 0) _svipBadge(_mySvip),
                            ],
                          ),
                          const Text("What's on your mind?", style: TextStyle(color: Colors.black45, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.photo_camera_outlined, color: Color(0xFFD7BFFF)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _posts.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.photo_library_outlined, color: Colors.black26, size: 60),
                          SizedBox(height: 10),
                          Text('No posts yet — be the first!', style: TextStyle(color: Colors.white38)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _posts.length,
                      itemBuilder: (context, i) => _buildPostCard(_posts[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(SmPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const CircleAvatar(radius: 20, backgroundColor: Color(0xFF8A4FFF), child: Icon(Icons.person, color: Colors.white)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(post.userName, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(width: 6),
                          if (post.svip > 0) _svipBadge(post.svip),
                        ],
                      ),
                      Text('ID: ${post.userId}  •  ${post.time.hour}:${post.time.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(color: Colors.black45, fontSize: 11)),
                    ],
                  ),
                ),
                const Icon(Icons.more_horiz, color: Colors.black45),
              ],
            ),
          ),
          if (post.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Text(post.text, style: const TextStyle(color: Colors.black87, fontSize: 14)),
            ),
          if (post.mediaPaths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(post.mediaPaths.first), width: double.infinity, height: 240, fit: BoxFit.cover),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      post.liked = !post.liked;
                      post.likes += post.liked ? 1 : -1;
                    });
                  },
                  child: Row(
                    children: [
                      Icon(post.liked ? Icons.favorite : Icons.favorite_border,
                          color: post.liked ? Colors.redAccent : Colors.black54, size: 20),
                      const SizedBox(width: 4),
                      Text('${post.likes}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                GestureDetector(
                  onTap: () => _openComments(post),
                  child: Row(
                    children: [
                      const Icon(Icons.chat_bubble_outline, color: Colors.black54, size: 20),
                      const SizedBox(width: 4),
                      Text('${post.comments.length}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                const Icon(Icons.share_outlined, color: Colors.black54, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openComments(SmPost post) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF24143A),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.5,
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Comments', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: post.comments.isEmpty
                          ? const Center(child: Text('No comments yet', style: TextStyle(color: Colors.white38)))
                          : ListView.builder(
                              itemCount: post.comments.length,
                              itemBuilder: (_, i) {
                                final c = post.comments[i];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  child: Row(
                                    children: [
                                      const CircleAvatar(radius: 14, backgroundColor: Color(0xFF8A4FFF), child: Icon(Icons.person, color: Colors.white, size: 16)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          decoration: BoxDecoration(color: const Color(0xFF3A1F52), borderRadius: BorderRadius.circular(12)),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(c['name'] ?? '', style: const TextStyle(color: Color(0xFFD7BFFF), fontSize: 11, fontWeight: FontWeight.bold)),
                                              Text(c['text'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 13)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: ctrl,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText: 'Write a comment...',
                                hintStyle: const TextStyle(color: Colors.white38),
                                filled: true,
                                fillColor: const Color(0xFF3A1F52),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              final txt = ctrl.text.trim();
                              if (txt.isEmpty) return;
                              setState(() => post.comments.add({'name': _myName, 'text': txt}));
                              ctrl.clear();
                              setSheet(() {});
                            },
                            child: const Icon(Icons.send, color: Color(0xFFD7BFFF)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
