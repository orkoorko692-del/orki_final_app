import 'package:flutter/material.dart';

class FloatingMusicList extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onOpenPlayer;
  const FloatingMusicList({super.key, required this.onClose, required this.onOpenPlayer});

  final List<String> demoSongs = const ['Demo Song 1', 'Demo Song 2', 'Demo Song 3'];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E).withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.4), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 16, spreadRadius: 2)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.music_note, color: Colors.purpleAccent, size: 20),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('My Music', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(10)),
                child: Text('${demoSongs.length} Songs', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 6),
              GestureDetector(onTap: onClose, child: const Icon(Icons.close, color: Colors.white70, size: 18)),
            ],
          ),
          const SizedBox(height: 10),
          ...demoSongs.map((song) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                const Icon(Icons.music_note_outlined, color: Colors.purpleAccent, size: 16),
                const SizedBox(width: 6),
                Expanded(child: Text(song, style: const TextStyle(color: Colors.white, fontSize: 12), overflow: TextOverflow.ellipsis)),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle),
                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 14),
                ),
              ],
            ),
          )),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onOpenPlayer,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_circle_fill, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text('Open Player', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
