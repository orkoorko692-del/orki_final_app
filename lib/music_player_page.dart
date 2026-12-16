import 'package:flutter/material.dart';
import 'music_player_widget.dart';

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({super.key});
  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  bool _minimized = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          if (!_minimized)
            Positioned(
              left: 12,
              bottom: 200,
              child: MusicPlayerWidget(
                onMinimize: () { setState(() { _minimized = true; }); },
                onClose: () { Navigator.pop(context); },
              ),
            ),
          if (_minimized)
            Positioned(
              left: 12,
              bottom: 200,
              child: GestureDetector(
                onTap: () { setState(() { _minimized = false; }); },
                child: Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2C),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.purpleAccent, width: 1.5),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 8)],
                  ),
                  child: const Icon(Icons.music_note, color: Colors.purpleAccent, size: 26),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
