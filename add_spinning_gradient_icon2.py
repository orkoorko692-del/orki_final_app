path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

if "_SpinningGradientIcon" in code:
    raise SystemExit("ERROR: _SpinningGradientIcon ইতোমধ্যে আছে!")

new_class = """
class _SpinningGradientIcon extends StatefulWidget {
  final String assetPath;
  final double size;
  const _SpinningGradientIcon({required this.assetPath, this.size = 30});

  @override
  State<_SpinningGradientIcon> createState() => _SpinningGradientIconState();
}

class _SpinningGradientIconState extends State<_SpinningGradientIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) {
            return SweepGradient(
              colors: const [
                Color(0xFF4A148C),
                Color(0xFFE040FB),
                Color(0xFF4A148C),
              ],
              stops: const [0.0, 0.5, 1.0],
              transform: GradientRotation(_controller.value * 2 * 3.1415926),
            ).createShader(bounds);
          },
          child: Image.asset(
            widget.assetPath,
            width: widget.size,
            height: widget.size,
          ),
        );
      },
    );
  }
}
"""

# ফাইলের একদম শেষে যোগ করি (নতুন লাইনসহ)
code = code.rstrip() + "\n\n" + new_class

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: _SpinningGradientIcon ক্লাস ফাইলের শেষে যোগ হয়েছে।")
