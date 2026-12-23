import 'dart:math';
import 'package:flutter/material.dart';

class PurpleLoader extends StatefulWidget {
  final double size;
  const PurpleLoader({super.key, this.size = 44});

  @override
  State<PurpleLoader> createState() => _PurpleLoaderState();
}

class _PurpleLoaderState extends State<PurpleLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _PurpleRingPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _PurpleRingPainter extends CustomPainter {
  final double progress;
  _PurpleRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    final bgPaint = Paint()
      ..color = const Color(0xFF4A148C).withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, bgPaint);

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = const SweepGradient(
      colors: [
        Color(0xFF4A148C),
        Color(0xFF7B1FA2),
        Color(0xFFE040FB),
        Color(0xFF4A148C),
      ],
      stops: [0.0, 0.4, 0.8, 1.0],
    );
    final fgPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2 + progress * 2 * pi, 5 * pi / 3, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant _PurpleRingPainter old) =>
      old.progress != progress;
}
