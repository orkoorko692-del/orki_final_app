import 'dart:math' as math;
import 'package:flutter/material.dart';

class RoleFrameStyle {
  final String label;
  final Color primary;
  final Color secondary;
  final Color glow;
  const RoleFrameStyle({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.glow,
  });
}

const Map<String, RoleFrameStyle> kRoleFrameStyles = {
  'admin': RoleFrameStyle(
    label: 'ADMIN',
    primary: Color(0xFFFFD54F),
    secondary: Color(0xFF1976D2),
    glow: Color(0xFFFFC107),
  ),
  'super_admin': RoleFrameStyle(
    label: 'Super Admin',
    primary: Color(0xFFFFE082),
    secondary: Color(0xFFFFFFFF),
    glow: Color(0xFFFFD54F),
  ),
  'super_admin_red': RoleFrameStyle(
    label: 'Super Admin',
    primary: Color(0xFFFF5252),
    secondary: Color(0xFFFFD54F),
    glow: Color(0xFFFF1744),
  ),
  'official': RoleFrameStyle(
    label: 'Official',
    primary: Color(0xFF66BB6A),
    secondary: Color(0xFFFFD54F),
    glow: Color(0xFF00E676),
  ),
  'agency': RoleFrameStyle(
    label: 'Agency',
    primary: Color(0xFF42A5F5),
    secondary: Color(0xFFFFFFFF),
    glow: Color(0xFF2196F3),
  ),
  'bd_admin': RoleFrameStyle(
    label: 'BD Admin',
    primary: Color(0xFFFF7043),
    secondary: Color(0xFFFFD54F),
    glow: Color(0xFFFF5722),
  ),
  'manager': RoleFrameStyle(
    label: 'Manager',
    primary: Color(0xFFFFCA28),
    secondary: Color(0xFFFF5252),
    glow: Color(0xFFFFC107),
  ),
  'host': RoleFrameStyle(
    label: 'HOST',
    primary: Color(0xFF66BB6A),
    secondary: Color(0xFFFFEE58),
    glow: Color(0xFF00E676),
  ),
  'seller': RoleFrameStyle(
    label: 'Seller',
    primary: Color(0xFFAB47BC),
    secondary: Color(0xFFFFD54F),
    glow: Color(0xFFE040FB),
  ),
  'cs': RoleFrameStyle(
    label: 'CS',
    primary: Color(0xFFFF5252),
    secondary: Color(0xFFFFFFFF),
    glow: Color(0xFFFF1744),
  ),
};

class RoleFrameAvatar extends StatefulWidget {
  final String roleKey;
  final String? imageUrl;
  final double size;
  final bool showLabel;
  const RoleFrameAvatar({
    super.key,
    required this.roleKey,
    this.imageUrl,
    this.size = 96,
    this.showLabel = true,
  });

  @override
  State<RoleFrameAvatar> createState() => _RoleFrameAvatarState();
}

class _RoleFrameAvatarState extends State<RoleFrameAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = kRoleFrameStyles[widget.roleKey] ?? kRoleFrameStyles['host']!;
    final sz = widget.size;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: sz,
          height: sz,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) {
                  final t = _ctrl.value;
                  final pulse = 0.85 + 0.15 * math.sin(t * 2 * math.pi);
                  return CustomPaint(
                    size: Size(sz, sz),
                    painter: _RoleFramePainter(
                      style: style,
                      pulse: pulse,
                      rotation: t,
                    ),
                  );
                },
              ),
              ClipOval(
                child: SizedBox(
                  width: sz * 0.62,
                  height: sz * 0.62,
                  child: widget.imageUrl != null &&
                          widget.imageUrl!.startsWith('http')
                      ? Image.network(
                          widget.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _avatarFallback(style),
                        )
                      : _avatarFallback(style),
                ),
              ),
            ],
          ),
        ),
        if (widget.showLabel) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(colors: [style.primary, style.secondary]),
              boxShadow: [
                BoxShadow(color: style.glow.withOpacity(0.55), blurRadius: 6),
              ],
            ),
            child: Text(
              style.label,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _avatarFallback(RoleFrameStyle style) {
    return Container(
      color: style.secondary.withOpacity(0.85),
      alignment: Alignment.center,
      child: Icon(Icons.person, color: style.primary, size: widget.size * 0.35),
    );
  }
}

class _RoleFramePainter extends CustomPainter {
  final RoleFrameStyle style;
  final double pulse;
  final double rotation;
  _RoleFramePainter({
    required this.style,
    required this.pulse,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.50;
    final midR = size.width * 0.42;
    final innerR = size.width * 0.33;

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10 * pulse
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 * pulse)
      ..color = style.glow.withOpacity(0.55);
    canvas.drawCircle(center, outerR, glowPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..shader = SweepGradient(
        colors: [style.primary, style.secondary, style.primary],
        transform: GradientRotation(rotation * 2 * math.pi),
      ).createShader(Rect.fromCircle(center: center, radius: outerR));
    canvas.drawCircle(center, midR, ringPaint);

    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = style.primary.withOpacity(0.9);
    canvas.drawCircle(center, innerR, innerPaint);

    _drawStar(canvas, Offset(center.dx, center.dy - outerR), 7, style.primary, pulse);
    _drawStar(canvas, Offset(center.dx, center.dy + outerR), 7, style.secondary, pulse);
    _drawStar(canvas, Offset(center.dx - outerR, center.dy), 5, style.secondary, pulse);
    _drawStar(canvas, Offset(center.dx + outerR, center.dy), 5, style.primary, pulse);

    for (int i = 0; i < 4; i++) {
      final angle = rotation * 2 * math.pi + i * math.pi / 2;
      final dx = center.dx + outerR * 0.92 * math.cos(angle);
      final dy = center.dy + outerR * 0.92 * math.sin(angle);
      final dotPaint = Paint()..color = style.glow.withOpacity(0.8);
      canvas.drawCircle(Offset(dx, dy), 2.2, dotPaint);
    }
  }

  void _drawStar(Canvas canvas, Offset c, double r, Color color, double pulse) {
    final paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * pulse);
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final rr = i.isEven ? r * pulse : r * 0.45 * pulse;
      final angle = i * math.pi / 4;
      final x = c.dx + rr * math.cos(angle);
      final y = c.dy + rr * math.sin(angle);
      if (i == 0) path.moveTo(x, y); else path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RoleFramePainter old) =>
      old.pulse != pulse || old.rotation != rotation;
}
