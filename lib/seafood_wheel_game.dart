import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SeafoodWheelGame extends StatefulWidget {
  const SeafoodWheelGame({super.key});
  @override
  State<SeafoodWheelGame> createState() => _SeafoodWheelGameState();
}

class _SeafoodWheelGameState extends State<SeafoodWheelGame> {
  late final WebViewController _controller;
  int _userBalance = 0;
  String? _userId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  Future<void> _initGame() async {
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid != null) {
        _userId = uid;
        final data = await Supabase.instance.client
            .from('users')
            .select('coins')
            .eq('id', uid)
            .maybeSingle();
        if (data != null) {
          final c = data['coins'];
          _userBalance = c is int ? c : int.tryParse(c.toString()) ?? 0;
        }
      }
    } catch (e) {
      debugPrint('seafood wheel balance error: $e');
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF021D2B))
      ..addJavaScriptChannel('AppBridge', onMessageReceived: _onJsMessage)
      ..loadFlutterAsset('assets/games/seafood_wheel.html');

    Future.delayed(const Duration(milliseconds: 800), () {
      _controller.runJavaScript('window.setGameBalance($_userBalance);');
    });

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _onJsMessage(JavaScriptMessage msg) async {
    // Future-proof: HTML currently doesn't post BET/RESULT, hooks ready for later
    try {
      final data = msg.message;
      if (data.startsWith('BET:')) {
        final jsonStr = data.substring(4);
        final m = RegExp(r'"amount":(\d+)').firstMatch(jsonStr);
        final amount = m != null ? int.parse(m.group(1)!) : 0;
        if (amount > 0 && _userId != null) {
          final newBal = (_userBalance - amount).clamp(0, 1 << 62);
          await Supabase.instance.client
              .from('users').update({'coins': newBal}).eq('id', _userId!);
          _userBalance = newBal;
        }
      } else if (data.startsWith('RESULT:')) {
        final m = RegExp(r'"winAmount":(\d+)').firstMatch(data);
        final win = m != null ? int.parse(m.group(1)!) : 0;
        if (win > 0 && _userId != null) {
          final newBal = _userBalance + win;
          await Supabase.instance.client
              .from('users').update({'coins': newBal}).eq('id', _userId!);
          _userBalance = newBal;
        }
      }
    } catch (e) {
      debugPrint('seafood wheel bridge error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF021D2B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF063D55),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.amber, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('SeaFood',
            style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Row(children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text('$_userBalance',
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ]),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : WebViewWidget(controller: _controller),
    );
  }
}
