import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class YoutubePlayerWidget extends StatefulWidget {
  final VoidCallback onClose;
  final bool embedded;
  const YoutubePlayerWidget({super.key, required this.onClose, this.embedded = true});

  @override
  State<YoutubePlayerWidget> createState() => _YoutubePlayerWidgetState();
}

class _YoutubePlayerWidgetState extends State<YoutubePlayerWidget> {
  WebViewController? _controller;
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  bool _showSearchSheet = true;
  String? _videoId;
  double _progress = 0;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) {
          if (mounted) setState(() => _isLoading = true);
        },
        onPageFinished: (_) {
          if (mounted) setState(() => _isLoading = false);
        },
        onNavigationRequest: (request) {
          // YouTube watch URL থেকে video id ধরে embed প্লেয়ারে লোড করা
          final uri = Uri.tryParse(request.url);
          if (uri != null && (uri.host.contains('youtube.com') || uri.host.contains('youtu.be'))) {
            String? id = uri.queryParameters['v'];
            if (uri.host.contains('youtu.be')) {
              id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
            }
            if (id != null && id.isNotEmpty) {
              _loadEmbed(id);
              return NavigationDecision.prevent;
            }
          }
          return NavigationDecision.navigate;
        },
      ));
  }

  String _embedHtml(String id) => '''
<!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
  html, body { margin:0; padding:0; background:#000; overflow:hidden; width:100%; height:100%; }
  #player { width:100%; height:100%; }
</style>
</head>
<body>
<div id="player"></div>
<script src="https://www.youtube.com/iframe_api"></script>
<script>
  var player;
  function onYouTubeIframeAPIReady() {
    player = new YT.Player('player', {
      height: '100%',
      width: '100%',
      videoId: '$id',
      playerVars: {
        'autoplay': 1,
        'controls': 1,
        'rel': 0,
        'modestbranding': 1,
        'playsinline': 1,
        'origin': 'https://www.youtube.com'
      },
      events: {
        'onReady': function(event) { event.target.playVideo(); },
        'onStateChange': function(event) {
          if (event.data === 1) { window.FlutterChannel?.postMessage('playing'); }
          if (event.data === 2) { window.FlutterChannel?.postMessage('paused'); }
        }
      }
    });
  }
  function playPause() {
    if (player && player.getPlayerState) {
      if (player.getPlayerState() === 1) player.pauseVideo();
      else player.playVideo();
    }
  }
  function seekBy(sec) {
    if (player && player.getCurrentTime) player.seekTo(player.getCurrentTime() + sec, true);
  }
</script>
</body>
</html>
''';

  void _loadEmbed(String id) {
    setState(() {
      _videoId = id;
      _isLoading = true;
      _showSearchSheet = false;
    });
    _controller?.loadHtmlString(
      _embedHtml(id),
      baseUrl: 'https://www.youtube.com',
    );
  }

  void _search(String query) {
    if (query.trim().isEmpty) return;
    setState(() => _isLoading = true);
    final url = 'https://m.youtube.com/results?search_query=${Uri.encodeComponent(query.trim())}';
    _controller?.loadRequest(Uri.parse(url));
  }

  Future<void> _seekBy(int sec) async {
    await _controller?.runJavaScript('seekBy($sec)');
  }

  Future<void> _togglePlay() async {
    await _controller?.runJavaScript('playPause()');
    setState(() => _isPlaying = !_isPlaying);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return Container(
        height: 300,
        color: const Color(0xFF0E0E14),
        child: Column(
          children: [
            // উপরের সার্চ বার
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showSearchSheet = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.search, color: Colors.white54, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text('Searching for videos on YouTube',
                                  style: TextStyle(color: Colors.white54, fontSize: 12),
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: widget.onClose,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(14)),
                      child: const Text('Close',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
            // ভিডিও ডিসপ্লে
            Expanded(
              child: _videoId == null
                  ? _searchInstructions()
                  : Stack(
                      children: [
                        if (_controller != null) WebViewWidget(controller: _controller!),
                        if (_isLoading)
                          const Center(child: CircularProgressIndicator(color: Colors.redAccent)),
                        Positioned(
                          bottom: 6,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => _seekBy(-10),
                                child: const Icon(Icons.replay_10, color: Colors.white, size: 26),
                              ),
                              const SizedBox(width: 18),
                              GestureDetector(
                                onTap: _togglePlay,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                      color: Colors.purpleAccent, shape: BoxShape.circle),
                                  child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                                      color: Colors.white, size: 24),
                                ),
                              ),
                              const SizedBox(width: 18),
                              GestureDetector(
                                onTap: () => _seekBy(10),
                                child: const Icon(Icons.forward_10, color: Colors.white, size: 26),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      );
    }

    // ফুল স্ক্রিন (expand) অবস্থা
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 12),
                const Icon(Icons.play_circle_fill, color: Colors.red, size: 22),
                const SizedBox(width: 6),
                const Text('YouTube',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(16)),
                    child: const Text('Close',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(child: _searchInstructions()),
          ],
        ),
      ),
    );
  }

  Widget _searchInstructions() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF1E1E2A),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Searching for videos on YouTube',
                hintStyle: TextStyle(color: Colors.white54),
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.white54),
              ),
              onSubmitted: _search,
            ),
          ),
          const SizedBox(height: 16),
          const Text('1. Search for the YouTube video title.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.8)),
          const Text('2. Play the video you want to watch together.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.8)),
          const Text('3. Click the button at the bottom to play the video.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.8)),
          const Text('4. All users in the room will watch the video with you.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.8)),
          const Text('5. Only the room administrator can play the video.',
              style: TextStyle(color: Colors.white, fontSize: 13, height: 1.8)),
        ],
      ),
    );
  }
}
