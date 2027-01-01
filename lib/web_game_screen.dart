import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebGameScreen extends StatefulWidget {
  final String title;
  final String htmlPath;
  const WebGameScreen({
    super.key,
    required this.title,
    required this.htmlPath,
  });

  @override
  State<WebGameScreen> createState() => _WebGameScreenState();
}

class _WebGameScreenState extends State<WebGameScreen> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF07241B))
      ..addJavaScriptChannel('AppBridge', onMessageReceived: _onJsMessage)
      ..loadFlutterAsset(widget.htmlPath);
    _controller.setNavigationDelegate(NavigationDelegate(
      onPageFinished: (_) {
        if (mounted) setState(() => _loading = false);
      },
    ));
  }

  Future<void> _onJsMessage(JavaScriptMessage msg) async {
    final data = msg.message;
    if (data == 'BACK') {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07241B),
      body: SafeArea(
        child: Stack(
          children: [
            _loading
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : WebViewWidget(controller: _controller),
            Positioned(
              top: 8, left: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0D3F2F).withOpacity(0.85),
                    border: Border.all(color: const Color(0xFFE0B044), width: 2),
                  ),
                  child: const Icon(Icons.arrow_back, color: Color(0xFFFFD54F), size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
