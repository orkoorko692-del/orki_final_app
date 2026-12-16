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
  final ValueChanged<bool>? onPlayingChanged;
  const MusicPlayerWidget({
    super.key,
    required this.onClose,
    this.onMinimize,
    this.songs = const [],
    this.startIndex = 0,
    this.onPlayingChanged,
  });

  @override
  State<MusicPlayerWidget> createState() => _MusicPlayerWidgetState();
}

class _MusicPlayerWidgetState extends State<MusicPlayerWidget> {
  AudioPlayer? _player;
  bool _isPlaying = false;
  bool _isLooping = false;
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
      if (!mounted) return;
      if (_isLooping) { _playCurrent(); } else { _next(); }
    });
  }

  Future<void> _playCurrent() async {
    if (_songs.isEmpty) return;
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(DeviceFileSource(_songs[_currentIndex].data));
      if (mounted) setState(() { _isPlaying = true; _position = 0; });
      widget.onPlayingChanged?.call(true);
    } catch (e) { debugPrint('Play error: $e'); }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player?.pause();
      if (mounted) setState(() => _isPlaying = false);
      widget.onPlayingChanged?.call(false);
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
          _isPlaying = false;
        }
      });
      if (_songs.isNotEmpty) _playCurrent();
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
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 290,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: BoxDecoration(
          color: const Color(0xFF28243D),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.deepPurpleAccent.withOpacity(0.6), width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.55), blurRadius: 16)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              const Icon(Icons.auto_awesome, color: Colors.white54, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
              ),
              const Icon(Icons.volume_up, color: Colors.white54, size: 20),
              if (widget.onMinimize != null) ...[
                const SizedBox(width: 10),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onMinimize,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.remove, color: Colors.white54, size: 18),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close, color: Colors.white54, size: 18),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Text(_fmt(_position), style: const TextStyle(color: Colors.white60, fontSize: 11)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                    activeTrackColor: Colors.deepPurpleAccent,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: Colors.white,
                  ),
                  child: Slider(
                    value: _position.clamp(0, _duration),
                    max: _duration,
                    onChanged: (v) {
                      _player?.seek(Duration(milliseconds: v.toInt()));
                      setState(() => _position = v);
                    },
                  ),
                ),
              ),
              Text(_fmt(_duration), style: const TextStyle(color: Colors.white60, fontSize: 11)),
            ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _isLooping = !_isLooping),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(Icons.repeat,
                      color: _isLooping ? Colors.deepPurpleAccent : Colors.white54, size: 22),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _prev,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.skip_previous_rounded, color: Colors.deepPurpleAccent, size: 32),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePlay,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.deepPurpleAccent,
                    size: 42,
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _next,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.skip_next_rounded, color: Colors.deepPurpleAccent, size: 32),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _openList,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.queue_music, color: Colors.white70, size: 24),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
