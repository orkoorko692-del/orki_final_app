path = "lib/chat_system.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

# ১) _ChatSystemState হেডারে FocusNode + initState + dispose
old_state = """class _ChatSystemState extends State<ChatSystem> {
  final TextEditingController _controller = TextEditingController();
"""

new_state = """class _ChatSystemState extends State<ChatSystem> {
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
"""

if old_state not in code:
    raise SystemExit("ERROR: _ChatSystemState হেডার পাওয়া যায়নি!")
code = code.replace(old_state, new_state, 1)

# ২) controller: _controller, এর ঠিক পরে focusNode যোগ করি
old_ctrl = "controller: _controller,"
new_ctrl = "controller: _controller,\n                focusNode: _focusNode,"
if old_ctrl not in code:
    raise SystemExit("ERROR: controller: _controller লাইন পাওয়া যায়নি!")
code = code.replace(old_ctrl, new_ctrl, 1)

# ৩) autoFocus: false, -> autofocus: widget.autoFocus,
if "autoFocus: false," not in code:
    raise SystemExit("ERROR: autoFocus: false পাওয়া যায়নি!")
code = code.replace("autoFocus: false,", "autofocus: widget.autoFocus,", 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: ChatSystem-এ FocusNode যোগ ও autoFocus কার্যকর করা হয়েছে।")
