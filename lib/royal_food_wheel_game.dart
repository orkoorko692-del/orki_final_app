import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoyalFoodWheelGame extends StatefulWidget {
  const RoyalFoodWheelGame({super.key});
  @override
  State<RoyalFoodWheelGame> createState() => _RoyalFoodWheelGameState();
}

class _RoyalFoodWheelGameState extends State<RoyalFoodWheelGame> {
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
      debugPrint('royal food wheel balance error: $e');
    }

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF05060A))
      ..addJavaScriptChannel('AppBridge', onMessageReceived: _onJsMessage)
      ..loadFlutterAsset('assets/games/royal_food_wheel.html');

    Future.delayed(const Duration(milliseconds: 800), () {
      _controller.runJavaScript('window.setGameBalance($_userBalance);');
    });

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _onJsMessage(JavaScriptMessage msg) async {
    try {
      final data = msg.message;
      if (data.startsWith('BET:')) {
        final jsonStr = data.substring(4);
        final amountMatch = RegExp(r'"amount":(\d+)').firstMatch(jsonStr);
        final amount = amountMatch != null ? int.parse(amountMatch.group(1)!) : 0;
        if (amount > 0 && _userId != null) {
          final newBal = (_userBalance - amount).clamp(0, 1 << 62);
          await Supabase.instance.client
              .from('users')
              .update({'coins': newBal}).eq('id', _userId!);
          _userBalance = newBal;
        }
      } else if (data.startsWith('RESULT:')) {
        final winMatch = RegExp(r'"winAmount":(\d+)').firstMatch(data);
        final win = winMatch != null ? int.parse(winMatch.group(1)!) : 0;
        if (win > 0 && _userId != null) {
          final newBal = _userBalance + win;
          await Supabase.instance.client
              .from('users')
              .update({'coins': newBal}).eq('id', _userId!);
          _userBalance = newBal;
        }
      }
    } catch (e) {
      debugPrint('royal food wheel bridge error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05060A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1018),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.amber, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Royal Food Wheel',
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
