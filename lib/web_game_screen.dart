import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebGameScreen extends StatefulWidget {
  final String title;
  final String gamePath;
  const WebGameScreen({Key? key, required this.title, required this.gamePath}) : super(key: key);

  @override
  State<WebGameScreen> createState() => _WebGameScreenState();
}

class _WebGameScreenState extends State<WebGameScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('FlutterChannel', onMessageReceived: (JavaScriptMessage message) {
        String msg = message.message;
        if (msg.startsWith('win:')) {
          _showSnackBar('🎉 Congratulations! You won ${msg.split(':')[1]} coins!');
        } else if (msg.startsWith('lose:')) {
          _showSnackBar('You lost ${msg.split(':')[1]} coins.');
        }
      })
      ..loadFlutterAsset(widget.gamePath);
  }

  void _showSnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text, style: const TextStyle(fontWeight: FontWeight.bold))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: WebViewWidget(controller: controller),
    );
  }
}
