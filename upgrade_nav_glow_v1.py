path = "lib/main_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old = """class _ShinyGradientIcon extends StatelessWidget {
  final IconData icon;
  const _ShinyGradientIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: ["""

new = """class _ShinyGradientIcon extends StatelessWidget {
  final IconData icon;
  const _ShinyGradientIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // ২০২৬ প্রিমিয়াম: সিলেক্টেড আইকনের পেছনে নরম গ্লো/পিল
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFE040FB).withOpacity(0.28),
                const Color(0xFF4A148C).withOpacity(0.10),
                Colors.transparent,
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
        ),"""

if old not in code:
    raise SystemExit("ERROR: _ShinyGradientIcon ক্লাসের হেডার পাওয়া যায়নি!")

code = code.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: সিলেক্টেড আইকনের পেছনে নরম গ্লো যোগ করা হয়েছে।")
