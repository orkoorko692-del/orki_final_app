import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyMusicPage extends StatefulWidget {
  final List<SongModel> initialSongs;
  const MyMusicPage({super.key, this.initialSongs = const []});
  @override
  State<MyMusicPage> createState() => _MyMusicPageState();
}

class _MyMusicPageState extends State<MyMusicPage> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final TextEditingController _search = TextEditingController();
  List<SongModel> _selected = [];
  List<SongModel> _phoneSongs = [];
  bool _loading = false;
  bool _showPhone = false;
  AudioPlayer? _player;
  int _playingIndex = -1;

  @override
  void initState() {
    super.initState();
    _selected = List<SongModel>.from(widget.initialSongs);
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('my_music_list');
    if (raw != null && raw.isNotEmpty) {
      try {
        final List list = jsonDecode(raw);
        final saved = list.map((e) => SongModel({
          'id': e['id'] ?? 0,
          'title': e['title'] ?? 'Unknown',
          'artist': e['artist'],
          'data': e['data'],
          'duration': e['duration'],
          'album': e['album'],
          'display_name': e['display_name'],
        })).toList();
        setState(() {
          if (_selected.isEmpty) _selected = saved;
        });
      } catch (_) {}
    }
  }

  Future<void> _saveSelected() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _selected.map((s) => {
      'id': s.id,
      'title': s.title,
      'artist': s.artist,
      'data': s.data,
      'duration': s.duration,
      'album': s.album,
      'display_name': s.displayName,
    }).toList();
    await prefs.setString('my_music_list', jsonEncode(data));
  }

  Future<void> _loadPhone() async {
    setState(() { _loading = true; _showPhone = true; });
    try {
      bool ok = await _audioQuery.checkAndRequest(retryRequest: true);
      if (!ok) {
        setState(() { _loading = false; });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission needed'), backgroundColor: Colors.redAccent),
          );
        }
        return;
      }
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      setState(() { _phoneSongs = songs; _loading = false; });
    } catch (e) {
      setState(() { _loading = false; });
    }
  }

  void _toggleSelect(SongModel song) {
    setState(() {
      final i = _selected.indexWhere((s) => s.data == song.data);
      if (i >= 0) {
        _selected.removeAt(i);
      } else {
        _selected.add(song);
      }
      _saveSelected();
    });
  }

  Future<void> _removeFromMyMusic(SongModel song) async {
    setState(() {
      _selected.removeWhere((s) => s.data == song.data);
    });
    await _saveSelected();
  }

  Future<void> _playSong(int index) async {
    try {
      _player ??= AudioPlayer();
      await _player!.stop();
      await _player!.play(DeviceFileSource(_selected[index].data));
      setState(() { _playingIndex = index; });
    } catch (e) { debugPrint('Play error: $e'); }
  }

  @override
  void dispose() {
    _player?.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _showPhone
        ? _phoneSongs.where((s) => s.title.toLowerCase().contains(_search.text.toLowerCase())).toList()
        : _selected.where((s) => s.title.toLowerCase().contains(_search.text.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E2C),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context, _selected),
        ),
        title: Text(_showPhone ? 'Local music' : 'My music',
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [
          if (_showPhone)
            IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: _loadPhone)
          else
            IconButton(icon: const Icon(Icons.add, color: Colors.white), onPressed: _loadPhone),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: TextField(
                controller: _search,
                style: const TextStyle(color: Colors.black, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Search for songs',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.grey, size: 20),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Colors.purpleAccent))
                : filtered.isEmpty
                    ? Center(
                        child: Text(_showPhone ? 'No songs on phone' : 'No songs',
                            style: const TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final song = filtered[i];
                          final selected = _selected.any((s) => s.data == song.data);
                          return ListTile(
                            onTap: _showPhone
                                ? () => _toggleSelect(song)
                                : () => _playSong(_selected.indexWhere((s) => s.data == song.data)),
                            title: Text(song.title,
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                overflow: TextOverflow.ellipsis),
                            subtitle: song.artist != null && song.artist != '<unknown>'
                                ? Text(song.artist!,
                                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                                    overflow: TextOverflow.ellipsis)
                                : null,
                            trailing: _showPhone
                                ? Icon(selected ? Icons.check_circle : Icons.add_circle_outline,
                                    color: selected ? Colors.green : Colors.white54)
                                : (i == _playingIndex
                                    ? const Icon(Icons.graphic_eq, color: Colors.purpleAccent)
                                    : IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.white54),
                                        onPressed: () => _removeFromMyMusic(song),
                                      )),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
