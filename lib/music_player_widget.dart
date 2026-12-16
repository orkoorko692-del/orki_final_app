import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:on_audio_query/on_audio_query.dart';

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
  bool _showPhoneList = false;
  bool _loadingPhone = false;
  List<SongModel> _phoneSongs = [];
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final List<String> _demoSongs = ['Demo Song 1', 'Demo Song 2', 'Demo Song 3'];

  Future<void> _playCurrentDemo() async {
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(AssetSource('demo.wav'));
      setState(() { _isPlaying = true; });
    } catch (e) {
      debugPrint('Audio error: $e');
      setState(() { _isPlaying = true; });
    }
  }

  Future<void> _playPhoneSong(SongModel song) async {
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(DeviceFileSource(song.data));
      setState(() { _isPlaying = true; });
    } catch (e) {
      debugPrint('Phone audio error: $e');
    }
  }

  Future<void> _loadPhoneSongs() async {
    setState(() { _loadingPhone = true; _showPhoneList = true; });
    try {
      bool hasPerm = await _audioQuery.checkAndRequest(retryRequest: true);
      if (!hasPerm) {
        setState(() { _loadingPhone = false; });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('গান লোড করতে পারমিশন দরকার')));
        }
        return;
      }
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      setState(() { _phoneSongs = songs; _loadingPhone = false; });
      if (songs.isEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ফোনে কোনো MP3 গান পাওয়া যায়নি')));
      }
    } catch (e) {
      debugPrint('Load error: $e');
      setState(() { _loadingPhone = false; });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('লোড ব্যর্থ: $e')));
      }
    }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player?.pause();
      setState(() { _isPlaying = false; });
    } else {
      if (_showPhoneList && _phoneSongs.isNotEmpty) {
        await _playPhoneSong(_phoneSongs[_currentIndex.clamp(0, _phoneSongs.length - 1)]);
      } else {
        await _playCurrentDemo();
      }
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTitle = _showPhoneList && _phoneSongs.isNotEmpty
        ? (_phoneSongs[_currentIndex.clamp(0, _phoneSongs.length - 1)].title)
        : _demoSongs[_currentIndex];

    return Container(
      width: 250,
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
          Row(children: [
            const Icon(Icons.music_note, color: Colors.purpleAccent, size: 18),
            const SizedBox(width: 6),
            Expanded(child: Text(currentTitle, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
            if (widget.onMinimize != null) GestureDetector(onTap: widget.onMinimize, child: const Icon(Icons.remove, color: Colors.white70, size: 18)),
            const SizedBox(width: 6),
            GestureDetector(onTap: widget.onClose, child: const Icon(Icons.close, color: Colors.white70, size: 18)),
          ]),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            GestureDetector(onTap: () { setState(() { if (_showPhoneList && _phoneSongs.isNotEmpty) { _currentIndex = (_currentIndex - 1 + _phoneSongs.length) % _phoneSongs.length; } else { _currentIndex = (_currentIndex - 1 + _demoSongs.length) % _demoSongs.length; } }); }, child: const Icon(Icons.skip_previous, color: Colors.white, size: 26)),
            const SizedBox(width: 14),
            GestureDetector(onTap: _togglePlay, child: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle), child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 24))),
            const SizedBox(width: 14),
            GestureDetector(onTap: () { setState(() { if (_showPhoneList && _phoneSongs.isNotEmpty) { _currentIndex = (_currentIndex + 1) % _phoneSongs.length; } else { _currentIndex = (_currentIndex + 1) % _demoSongs.length; } }); }, child: const Icon(Icons.skip_next, color: Colors.white, size: 26)),
          ]),
          const SizedBox(height: 10),
          Container(height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)), child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: _isPlaying ? 0.7 : 0.0, child: Container(decoration: BoxDecoration(color: Colors.purpleAccent, borderRadius: BorderRadius.circular(4))))),
          const SizedBox(height: 8),
          // ট্যাব: Demo / Phone Music
          Row(children: [
            Expanded(child: GestureDetector(onTap: () { setState(() { _showPhoneList = false; }); }, child: Container(padding: const EdgeInsets.symmetric(vertical: 4), decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _showPhoneList ? Colors.transparent : Colors.purpleAccent, width: 2))), child: const Text('Demo', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))))),
            Expanded(child: GestureDetector(onTap: _loadPhoneSongs, child: Container(padding: const EdgeInsets.symmetric(vertical: 4), decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _showPhoneList ? Colors.purpleAccent : Colors.transparent, width: 2))), child: const Text('Phone Music', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))))),
          ]),
          const SizedBox(height: 6),
          if (_loadingPhone)
            const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(color: Colors.purpleAccent, strokeWidth: 2))
          else if (_showPhoneList)
            _phoneSongs.isEmpty
                ? const Padding(padding: EdgeInsets.all(8), child: Text('ফোনে কোনো গান পাওয়া যায়নি', style: TextStyle(color: Colors.white54, fontSize: 11)))
                : SizedBox(
                    height: 150,
                    child: ListView.builder(
                      itemCount: _phoneSongs.length,
                      itemBuilder: (context, i) => GestureDetector(
                        onTap: () { setState(() { _currentIndex = i; }); _playPhoneSong(_phoneSongs[i]); },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(children: [
                            Icon(i == _currentIndex ? Icons.music_note : Icons.music_note_outlined, color: i == _currentIndex ? Colors.purpleAccent : Colors.white54, size: 14),
                            const SizedBox(width: 4),
                            Expanded(child: Text(_phoneSongs[i].title, style: TextStyle(color: i == _currentIndex ? Colors.purpleAccent : Colors.white70, fontSize: 11), overflow: TextOverflow.ellipsis)),
                          ]),
                        ),
                      ),
                    ),
                  )
          else
            _buildDemoItems(),
        ],
      ),
    );
  }

  Widget _buildDemoItems() {
    return Column(
      children: [0, 1, 2].map((i) {
        final active = i == _currentIndex;
        return GestureDetector(
          onTap: () { setState(() { _currentIndex = i; }); _playCurrentDemo(); },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Icon(active ? Icons.music_note : Icons.music_note_outlined, color: active ? Colors.purpleAccent : Colors.white54, size: 14),
              const SizedBox(width: 4),
              Expanded(child: Text(_demoSongs[i], style: TextStyle(color: active ? Colors.purpleAccent : Colors.white70, fontSize: 11), overflow: TextOverflow.ellipsis)),
            ]),
          ),
        );
      }).toList(),
    );
  }
}
