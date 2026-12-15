import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class MusicPlayerWidget extends StatefulWidget {
  final VoidCallback onClose;
  final VoidCallback? onMinimize;
  const MusicPlayerWidget({super.key, required this.onClose, this.onMinimize});

  @override
  State<MusicPlayerWidget> createState() => _MusicPlayerWidgetState();
}

class _MusicPlayerWidgetState extends State<MusicPlayerWidget> {
  AudioPlayer? _player;
  bool _isPlaying = false;
  int _currentIndex = 0;
  final List<String> _demoSongs = ['Demo Song 1', 'Demo Song 2', 'Demo Song 3'];

  Future<void> _playCurrent() async {
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(AssetSource('demo.wav'));
      setState(() { _isPlaying = true; });
    } catch (e) {
      debugPrint('Audio error: $e');
    }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player?.pause();
      setState(() { _isPlaying = false; });
    } else {
      await _playCurrent();
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.5), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.music_note, color: Colors.purpleAccent, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _demoSongs[_currentIndex],
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.onMinimize != null)
                GestureDetector(
                  onTap: widget.onMinimize,
                  child: const Icon(Icons.remove, color: Colors.white70, size: 18),
                ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: widget.onClose,
                child: const Icon(Icons.close, color: Colors.white70, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _currentIndex = (_currentIndex - 1 + _demoSongs.length) % _demoSongs.length;
                  });
                },
                child: const Icon(Icons.skip_previous, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle),
                  child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _currentIndex = (_currentIndex + 1) % _demoSongs.length;
                  });
                },
                child: const Icon(Icons.skip_next, color: Colors.white, size: 26),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _isPlaying ? 0.7 : 0.0,
              child: Container(
                decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildSongItem(0),
          _buildSongItem(1),
          _buildSongItem(2),
        ],
      ),
    );
  }

  Widget _buildSongItem(int i) {
    final bool active = i == _currentIndex;
    return GestureDetector(
      onTap: () {
        setState(() { _currentIndex = i; });
        _playCurrent();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Icon(
              active ? Icons.music_note : Icons.music_note_outlined,
              color: active ? Colors.purpleAccent : Colors.white54,
              size: 14,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _demoSongs[i],
                style: TextStyle(
                  color: active ? Colors.purpleAccent : Colors.white70,
                  fontSize: 11,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
