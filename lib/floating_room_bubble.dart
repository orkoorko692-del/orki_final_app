import 'package:flutter/material.dart';
import 'room_screen.dart';

class FloatingRoomBubble {
  static OverlayEntry? _entry;

  static bool get isShowing => _entry != null;

  static void show({
    required BuildContext context,
    required String roomId,
    required String roomName,
    required bool isHost,
    String avatarUrl = '',
  }) {
    if (_entry != null) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    _entry = OverlayEntry(
      builder: (ctx) => _FloatingBubble(
        roomId: roomId,
        roomName: roomName,
        isHost: isHost,
        avatarUrl: avatarUrl,
        onClose: hide,
      ),
    );
    overlay.insert(_entry!);
  }

  static void hide() {
    _entry?.remove();
    _entry = null;
  }
}

class _FloatingBubble extends StatefulWidget {
  final String roomId;
  final String roomName;
  final bool isHost;
  final String avatarUrl;
  final VoidCallback onClose;

  const _FloatingBubble({
    required this.roomId,
    required this.roomName,
    required this.isHost,
    required this.avatarUrl,
    required this.onClose,
  });

  @override
  State<_FloatingBubble> createState() => _FloatingBubbleState();
}

class _FloatingBubbleState extends State<_FloatingBubble> {
  Offset _pos = const Offset(0, 0);
  bool _init = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double bubbleSize = 48;
    const double closeSize = 18;

    if (!_init) {
      _pos = Offset(size.width - bubbleSize - 16, size.height * 0.55);
      _init = true;
    }

    return Positioned(
      left: _pos.dx,
      top: _pos.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            double nx = _pos.dx + details.delta.dx;
            double ny = _pos.dy + details.delta.dy;
            nx = nx.clamp(0.0, size.width - bubbleSize - 6).toDouble();
            ny = ny.clamp(0.0, size.height - bubbleSize - 40).toDouble();
            _pos = Offset(nx, ny);
          });
        },
        onTap: () {
          FloatingRoomBubble.hide();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RoomScreen(
                roomId: widget.roomId,
                roomName: widget.roomName,
                isHost: widget.isHost,
              ),
            ),
          );
        },
        child: SizedBox(
          width: bubbleSize + closeSize / 2,
          height: bubbleSize + closeSize / 2,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: bubbleSize,
                height: bubbleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.45),
                      blurRadius: 10,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: widget.avatarUrl.startsWith('http')
                      ? Image.network(
                          widget.avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(
                            color: const Color(0xFF2A1454),
                            child: const Icon(Icons.headphones, color: Colors.white, size: 22),
                          ),
                        )
                      : Image.asset(
                          widget.avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => Container(
                            color: const Color(0xFF2A1454),
                            child: const Icon(Icons.headphones, color: Colors.white, size: 22),
                          ),
                        ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    width: closeSize,
                    height: closeSize,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54, width: 1),
                    ),
                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
