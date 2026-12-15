import 'package:flutter/material.dart';

class ChatSystem extends StatefulWidget {
  final Function(String) onSendMessage;
  final bool autoFocus;
  const ChatSystem({Key? key, required this.onSendMessage, this.autoFocus = false}) : super(key: key);

  @override
  State<ChatSystem> createState() => _ChatSystemState();
}

class _ChatSystemState extends State<ChatSystem> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.autoFocus) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSendMessage(text);
      _controller.clear();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.only(bottom: 0, left: 0, right: 0),
      alignment: Alignment.bottomCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // সাদা ইনপুট বার
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                focusNode: _focusNode,
                    autofocus: widget.autoFocus,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: '',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.teal, size: 22),
                  onPressed: _send,
                ),
              ],
            ),
          ),
          // নিচের আইকন বার
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Icon(Icons.image, color: Colors.grey, size: 22),
                Icon(Icons.bolt, color: Colors.grey, size: 22),
                Icon(Icons.casino, color: Colors.grey, size: 22),
                Icon(Icons.mic, color: Colors.grey, size: 22),
                Icon(Icons.flag, color: Colors.grey, size: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
