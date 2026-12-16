import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'my_music_page.dart';

class MusicPlayerWidget extends StatefulWidget {
  final VoidCallback onClose;
  final VoidCallback? onMinimize;
  final List<SongModel> songs;
  final int startIndex;
  const MusicPlayerWidget({
    super.key,
    required this.onClose,
    this.onMinimize,
    this.songs = const [],
    this.startIndex = 0,
  });

  @override
  State<MusicPlayerWidget> createState() => _MusicPlayerWidgetState();
}

class _MusicPlayerWidgetState extends State<MusicPlayerWidget> {
  AudioPlayer? _player;
  bool _isPlaying = false;
  int _currentIndex = 0;
  double _position = 0;
  double _duration = 1;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _compSub;
  late List<SongModel> _songs;

  @override
  void initState() {
    super.initState();
    _songs = List<SongModel>.from(widget.songs);
    _currentIndex = widget.startIndex.clamp(0, _songs.isEmpty ? 0 : _songs.length - 1);
    _initPlayer();
    if (_songs.isNotEmpty) _playCurrent();
  }

  void _initPlayer() {
    _player ??= AudioPlayer();
    _posSub?.cancel();
    _durSub?.cancel();
    _compSub?.cancel();
    _posSub = _player!.onPositionChanged.listen((d) {
      if (mounted) setState(() => _position = d.inMilliseconds.toDouble());
    });
    _durSub = _player!.onDurationChanged.listen((d) {
      if (mounted) {
        setState(() => _duration = d.inMilliseconds.toDouble().clamp(1, double.infinity));
      }
    });
    _compSub = _player!.onPlayerComplete.listen((_) {
      if (mounted) _next();
    });
  }

  Future<void> _playCurrent() async {
    if (_songs.isEmpty) return;
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(DeviceFileSource(_songs[_currentIndex].data));
      setState(() { _isPlaying = true; _position = 0; });
    } catch (e) { debugPrint('Play error: $e'); }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player?.pause();
      setState(() => _isPlaying = false);
    } else {
      await _playCurrent();
    }
  }

  void _next() {
    if (_songs.isEmpty) return;
    setState(() => _currentIndex = (_currentIndex + 1) % _songs.length);
    _playCurrent();
  }

  void _prev() {
    if (_songs.isEmpty) return;
    setState(() => _currentIndex = (_currentIndex - 1 + _songs.length) % _songs.length);
    _playCurrent();
  }

  Future<void> _openList() async {
    final result = await Navigator.push<List<SongModel>>(
      context,
      MaterialPageRoute(builder: (_) => MyMusicPage(initialSongs: _songs)),
    );
    if (result != null && mounted) {
      setState(() {
        _songs = List<SongModel>.from(result);
        if (_songs.isNotEmpty) {
          _currentIndex = _currentIndex.clamp(0, _songs.length - 1);
        } else {
          _currentIndex = 0;
        }
      });
      if (_songs.isNotEmpty && !_isPlaying) _playCurrent();
    }
  }

  String _fmt(double ms) {
    final d = Duration(milliseconds: ms.toInt());
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _compSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = _songs.isNotEmpty ? _songs[_currentIndex].title : 'No song';
    return Container(
      width: 280,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purpleAccent.withOpacity(0.5), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 12)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            const Icon(Icons.music_note, color: Colors.purpleAccent, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(title,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis),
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
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Text(_fmt(_position), style: const TextStyle(color: Colors.white54, fontSize: 10)),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                ),
                child: Slider(
                  value: _position.clamp(0, _duration),
                  max: _duration,
                  activeColor: Colors.purpleAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (v) {
                    _player?.seek(Duration(milliseconds: v.toInt()));
                    setState(() => _position = v);
                  },
                ),
              ),
            ),
            Text(_fmt(_duration), style: const TextStyle(color: Colors.white54, fontSize: 10)),
          ]),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            IconButton(icon: const Icon(Icons.replay, color: Colors.white60, size: 20), onPressed: () { _player?.seek(Duration.zero); }),
            IconButton(icon: const Icon(Icons.skip_previous, color: Colors.white, size: 28), onPressed: _prev),
            GestureDetector(
              onTap: _togglePlay,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle),
                child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 26),
              ),
            ),
            IconButton(icon: const Icon(Icons.skip_next, color: Colors.white, size: 28), onPressed: _next),
            GestureDetector(
              onTap: _openList,
              child: const Icon(Icons.queue_music, color: Colors.purpleAccent, size: 24),
            ),
          ]),
        ],
      ),
    );
  }
}
