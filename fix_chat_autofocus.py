path = "lib/chat_system.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# ১) _ChatSystemState-এ FocusNode যোগ ও initState-এ ফোকাস রিকোয়েস্ট
old_state = """class _ChatSystemState extends State<ChatSystem> {
  final TextEditingController _controller = TextEditingController();
"""

new_state = """class _ChatSystemState extends State<ChatSystem> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // ডায়ালগ খোলার পরপরই কিবোর্ড আনার জন্য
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
"""

if old_state not in code:
    raise SystemExit("ERROR: _ChatSystemState হেডার পাওয়া যায়নি!")
code = code.replace(old_state, new_state, 1)

# ২) TextField-এ autoFocus: false -> widget.autoFocus এবং focusNode যোগ
old_field = """              child: TextField(
                controller: _controller,
                autoFocus: false,"""

new_field = """              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: widget.autoFocus,"""

if old_field not in code:
    raise SystemExit("ERROR: TextField ব্লক পাওয়া যায়নি!")
code = code.replace(old_field, new_field, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: ChatSystem-এ FocusNode যোগ ও autoFocus কার্যকর করা হয়েছে।")
