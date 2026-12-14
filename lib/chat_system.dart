import 'package:flutter/material.dart';

class ChatSystem extends StatefulWidget {
  final Function(String) onSendMessage;
  const ChatSystem({Key? key, required this.onSendMessage}) : super(key: key);

  @override
  State<ChatSystem> createState() => _ChatSystemState();
}

class _ChatSystemState extends State<ChatSystem> {
  final TextEditingController _controller = TextEditingController();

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
    return AlertDialog(
      backgroundColor: Colors.black87,
      title: const Text('Room Chat', style: TextStyle(color: Colors.white, fontSize: 16)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'Type a message...',
          hintStyle: TextStyle(color: Colors.grey),
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _send(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          onPressed: _send,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent),
          child: const Text('Send'),
        ),
      ],
    );
  }
}
