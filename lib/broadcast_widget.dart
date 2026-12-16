import 'dart:async';
import 'package:flutter/material.dart';

class BroadcastItem {
  final String message;
  final String sender;
  final String avatar;
  final String time;
  final String badge;
  BroadcastItem({
    required this.message,
    this.sender = 'Six',
    this.avatar = '',
    this.time = '5min',
    this.badge = 'SVIP1',
  });
}

class BroadcastController {
  static final ValueNotifier<BroadcastItem?> latest = ValueNotifier(null);
  static void send(BroadcastItem item) {
    Future.delayed(const Duration(seconds: 5), () {
      latest.value = item;
    });
  }
}

class BroadcastSheet extends StatefulWidget {
  final List<BroadcastItem> initial;
  const BroadcastSheet({super.key, this.initial = const []});
  @override
  State<BroadcastSheet> createState() => _BroadcastSheetState();
}

class _BroadcastSheetState extends State<BroadcastSheet> {
  final TextEditingController _controller = TextEditingController();
  late List<BroadcastItem> _items;

  @override
  void initState() {
    super.initState();
    _items = widget.initial.isEmpty
        ? [
            BroadcastItem(
              message: 'Happy victory day to all Bangladeshi users 🇧🇩🌸',
              sender: 'Six ❤️',
              time: '5min',
            ),
            BroadcastItem(
              message: 'বিজয়ের ৫৫তম বছরে স্বাগতম বাংলাদেশ 🇧🇩🌸',
              sender: 'Six ❤️',
              time: '6min',
            ),
          ]
        : List<BroadcastItem>.from(widget.initial);
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final item = BroadcastItem(message: text, sender: 'You', time: 'now');
    setState(() {
      _items.insert(0, item);
      _controller.clear();
    });
    BroadcastController.send(item);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black54),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Text('Broadcast',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 48),
            ],
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _items.length,
              itemBuilder: (context, i) {
                final it = _items[i];
                final isOrange = i < 2;
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isOrange
                          ? [const Color(0xFFFF7A18), const Color(0xFFFF2D1A)]
                          : [Colors.white, Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black12),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.black12,
                        child: Icon(Icons.person, color: Colors.white.withOpacity(0.9)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it.message,
                                style: TextStyle(
                                    color: isOrange ? Colors.white : Colors.black87,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('${it.sender}  •  ${it.time}',
                                style: TextStyle(
                                    color: isOrange ? Colors.white70 : Colors.black45,
                                    fontSize: 11)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(it.badge,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Broadcast(50000 golds)',
                      hintStyle: const TextStyle(color: Colors.black45),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _send,
                  child: const Icon(Icons.send, color: Colors.black54, size: 28),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BroadcastBanner extends StatefulWidget {
  const BroadcastBanner({super.key});
  @override
  State<BroadcastBanner> createState() => _BroadcastBannerState();
}

class _BroadcastBannerState extends State<BroadcastBanner> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String? _msg;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    BroadcastController.latest.addListener(_onNew);
    _onNew();
  }

  void _onNew() {
    final item = BroadcastController.latest.value;
    if (item == null) return;
    setState(() => _msg = item.message);
    _controller.forward(from: 0);
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 9), () {
      if (mounted) setState(() => _msg = null);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    BroadcastController.latest.removeListener(_onNew);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_msg == null) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // ডান থেকে বাঁয়ে যাচ্ছে
        final w = MediaQuery.of(context).size.width;
        final x = w * (1 - _controller.value);
        // মানুষ টানছে: একটু ওঠানামা
        final pull = 0.5 + 0.5 * (1 - (2 * _controller.value - 1).abs());
        return Positioned(
          top: 190,
          left: 0,
          right: 0,
          height: 40,
          child: Transform.translate(
            offset: Offset(x - w * 0.6, 0),
            child: Row(
              children: [
                Transform.translate(
                  offset: Offset(-20 * pull, 0),
                  child: const Text('🧑‍🦲', style: TextStyle(fontSize: 24)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.redAccent, Colors.deepOrange]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6)],
                  ),
                  child: Text(
                    _msg!,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
