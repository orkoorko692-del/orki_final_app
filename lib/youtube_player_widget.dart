import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class YoutubePlayerWidget extends StatefulWidget {
  final VoidCallback onClose;
  const YoutubePlayerWidget({super.key, required this.onClose});
  @override
  State<YoutubePlayerWidget> createState() => _YoutubePlayerWidgetState();
}

class _YoutubePlayerWidgetState extends State<YoutubePlayerWidget> {
  late final WebViewController _controller;
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String _videoId = 'dQw4w9WgXcQ'; // ডিফল্ট ভিডিও

  String _embedHtml(String id) => """
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  body { margin:0; background:#000; overflow:hidden; }
  #player { width:100%; height:100vh; }
</style>
</head>
<body>
<div id="player"></div>
<script>
  var tag = document.createElement('script');
  tag.src = "https://www.youtube.com/iframe_api";
  var firstScriptTag = document.getElementsByTagName('script')[0];
  firstScriptTag.parentNode.insertBefore(tag, firstScriptTag);
  var player;
  function onYouTubeIframeAPIReady() {
    player = new YT.Player('player', {
      height: '100%',
      width: '100%',
      videoId: '$id',
      playerVars: { 'autoplay': 1, 'controls': 0, 'rel': 0, 'modestbranding': 1 },
      events: {
        'onReady': function(event) { event.target.playVideo(); }
      }
    });
  }
  function playPause() { if (player && player.getPlayerState) { if (player.getPlayerState() === 1) { player.pauseVideo(); } else { player.playVideo(); } } }
  function seekBy(sec) { if (player && player.getCurrentTime) { player.seekTo(player.getCurrentTime() + sec, true); } }
  function loadVideo(id) { if (player && player.loadVideoById) { player.loadVideoById(id); } }
</script>
</body>
</html>
""";

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (String url) { setState(() { _isLoading = false; }); },
      ))
      ..loadHtmlString(_embedHtml(_videoId));
  }

  void _search(String query) {
    if (query.trim().isEmpty) return;
    // YouTube সার্চ — WebView-এ m.youtube.com খুলে সার্চ
    final url = 'https://m.youtube.com/results?search_query=${Uri.encodeComponent(query.trim())}';
    setState(() { _isLoading = true; });
    _controller.loadRequest(Uri.parse(url));
  }

  void _playVideoId(String id) {
    setState(() { _videoId = id; _isLoading = true; });
    _controller.loadHtmlString(_embedHtml(id));
  }

  Future<void> _seekBy(int sec) async {
    await _controller.runJavaScript('seekBy($sec)');
  }

  Future<void> _togglePlay() async {
    await _controller.runJavaScript('playPause()');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withOpacity(0.6), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.7), blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            const Icon(Icons.play_circle_fill, color: Colors.red, size: 20),
            const SizedBox(width: 6),
            const Expanded(child: Text('YouTube', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
            GestureDetector(
              onTap: widget.onClose,
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(12)), child: const Text('Close', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
            ),
          ]),
          const SizedBox(height: 6),
          // সার্চবার
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  decoration: const InputDecoration(hintText: 'Search YouTube...', hintStyle: TextStyle(color: Colors.white54, fontSize: 12), border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 6), icon: Icon(Icons.search, color: Colors.white54, size: 16)),
                  onSubmitted: _search,
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: () => _search(_searchController.text),
              child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle), child: const Icon(Icons.search, color: Colors.white, size: 16)),
            ),
          ]),
          const SizedBox(height: 6),
          // ডিসপ্লে (16:9)
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(children: [
                WebViewWidget(controller: _controller),
                if (_isLoading) const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
              ]),
            ),
          ),
          const SizedBox(height: 6),
          // কন্ট্রোল বার
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            GestureDetector(onTap: () => _seekBy(-10), child: const Icon(Icons.replay_10, color: Colors.white, size: 22)),
            const SizedBox(width: 10),
            GestureDetector(onTap: _togglePlay, child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.purpleAccent, shape: BoxShape.circle), child: const Icon(Icons.play_arrow, color: Colors.white, size: 20))),
            const SizedBox(width: 10),
            GestureDetector(onTap: () => _seekBy(10), child: const Icon(Icons.forward_10, color: Colors.white, size: 22)),
          ]),
        ],
      ),
    );
  }
}
