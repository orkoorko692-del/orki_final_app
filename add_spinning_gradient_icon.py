path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# নিশ্চিত করি বর্তমান activeIcon-এ Image.asset আছে
if "activeIcon: Image.asset('assets/nav_home.png'" not in code:
    raise SystemExit("ERROR: nav_home activeIcon পাওয়া যায়নি — ফাইল ভিন্ন?")

# নতুন ক্লাস যোগ করি (ফাইলের শেষ '}' এর আগে)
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
                Color(0xFF4A148C), // গাঢ় পারপেল
                Color(0xFFE040FB), // উজ্জ্বল বেগুনি
                Color(0xFF4A148C), // আবার গাঢ় পারপেল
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

last_brace = code.rfind("}")
if last_brace == -1:
    raise SystemExit("ERROR: শেষ '}' পাওয়া যায়নি!")

code = code[:last_brace] + new_class + "\n" + code[last_brace:]

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: _SpinningGradientIcon ক্লাস যোগ হয়েছে।")
