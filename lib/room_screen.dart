import 'package:flutter/material.dart';

class RoomScreen extends StatelessWidget {
  final String roomId;
  final String roomName;
  final bool isHost;

  const RoomScreen({Key? key, required this.roomId, required this.roomName, required this.isHost}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: Text('Room: $roomName', style: const TextStyle(color: Colors.amber)),
        backgroundColor: const Color(0xFF1E1E2D),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: const Center(
        child: Text(
          'Room UI Coming Next...\n(Audio integration will go here)',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }
}
