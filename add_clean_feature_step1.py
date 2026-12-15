path = "lib/room_screen.dart"

with open(path, "r", encoding="utf-8") as f:
    code = f.read()

old_state = """class _RoomScreenState extends State<RoomScreen> {
  final List<String> _roomMessages = [];"""

new_state = """class _RoomScreenState extends State<RoomScreen> {
  final List<String> _roomMessages = [];
  // রোল সিস্টেম: owner / manager / admin / member
  String _currentUserRole = 'owner';

  bool _canCleanMessages() {
    return _currentUserRole == 'owner' || _currentUserRole == 'manager';
  }

  void _cleanRoomMessages(BuildContext context) {
    if (_canCleanMessages()) {
      setState(() {
        _roomMessages.clear();
      });
      Navigator.pop(context);
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('শুধু Owner ও Manager মেসেজ ক্লিন করতে পারবে'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }"""

if old_state not in code:
    raise SystemExit("ERROR: _RoomScreenState হেডার পাওয়া যায়নি!")
code = code.replace(old_state, new_state, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(code)

print("SUCCESS: _currentUserRole, _canCleanMessages, _cleanRoomMessages যোগ হয়েছে।")
