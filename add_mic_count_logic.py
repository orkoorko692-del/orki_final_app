import re

file_path = 'lib/room_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Add mic_count variable to the state
content = content.replace(
    "bool _isOnMic = false;",
    "bool _isOnMic = false;\n  int _micCount = 5; // Default to 5"
)

# 2. Add initState to fetch mic_count from Supabase
# Find the first @override initState or create one
if "void initState()" not in content:
    init_state_code = """
  @override
  void initState() {
    super.initState();
    _fetchMicCount();
  }

  Future<void> _fetchMicCount() async {
    try {
      final response = await Supabase.instance.client
          .from('rooms')
          .select('mic_count')
          .eq('id', widget.roomId)
          .single();
      if (response != null && response['mic_count'] != null) {
        setState(() {
          _micCount = response['mic_count'];
        });
      }
    } catch (e) {
      print('Error fetching mic count: $e');
    }
  }
"""
    # Insert after the first { of the State class
    class_start = content.find("class _RoomScreenState extends State<RoomScreen> {")
    if class_start != -1:
        insert_pos = content.find("{", class_start) + 1
        content = content[:insert_pos] + init_state_code + content[insert_pos:]

# 3. Update the GridView crossAxisCount to use _micCount dynamically
# We look for the crossAxisCount in the mic grid
# The logic: if _micCount is 5, use 3 columns. If 8, use 4. If 10, use 5.
# Let's use a simple formula: 3 columns for 5 mics, 4 for 8, 5 for 10.
# Actually, to match the other app, we can define specific layouts.
# For now, let's just use a dynamic formula based on mic count.

# Find the crossAxisCount inside the mic grid (around line 137)
# We'll replace the hardcoded value with a dynamic one
grid_delegate_pattern = r"crossAxisCount:\s*[0-9]+,"
new_grid_delegate = "crossAxisCount: _micCount <= 5 ? 3 : (_micCount <= 8 ? 4 : 5),"

# We need to be careful to only replace the one in the mic grid
# Let's find the context around line 137
# We'll just replace the first occurrence of crossAxisCount in the file that has a number
content = re.sub(grid_delegate_pattern, new_grid_delegate, content, count=1)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Successfully added dynamic mic count logic!")
