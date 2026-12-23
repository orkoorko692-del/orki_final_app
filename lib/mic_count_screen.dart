import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MicCountScreen extends StatefulWidget {
  final String? roomId;
  final int initialCount;
  const MicCountScreen({Key? key, this.roomId, this.initialCount = 15}) : super(key: key);

  @override
  State<MicCountScreen> createState() => _MicCountScreenState();
}

class _MicCountScreenState extends State<MicCountScreen> {
  static const List<int> _options = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15, 16, 17, 18, 20];
  late int _selected;
  bool _useRecommendedTheme = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = _options.contains(widget.initialCount) ? widget.initialCount : 15;
  }

  Future<void> _confirm() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client
            .from('rooms')
            .update({'mic_count': _selected})
            .eq('id', widget.roomId!);
      }
      if (mounted) Navigator.pop(context, _selected);
    } catch (e) {
      print('Save mic count error: $e');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update')),
        );
      }
    }
  }

  Widget _buildNumberButton(int n) {
    final bool selected = n == _selected;
    return GestureDetector(
      onTap: () => setState(() => _selected = n),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2438),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFFE040FB) : Colors.transparent,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$n',
          style: TextStyle(
            color: selected ? const Color(0xFFE040FB) : Colors.white70,
            fontSize: 15,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    final int count = _selected;
    final int perRow = 5;
    final int fullRows = count ~/ perRow;
    final int lastRowCount = count % perRow;

    List<Widget> rows = [];
    for (int r = 0; r < fullRows; r++) {
      rows.add(_buildRow(List.generate(perRow, (i) => r * perRow + i)));
    }
    if (lastRowCount > 0) {
      rows.add(_buildRow(List.generate(lastRowCount, (i) => fullRows * perRow + i)));
    }

    return Container(
      height: 340,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0033), Color(0xFF4A148C), Color(0xFF7B1FA2), Color(0xFF2A0845)],
        ),
        boxShadow: [
          BoxShadow(color: const Color(0xFFE040FB).withOpacity(0.25), blurRadius: 16, spreadRadius: 1),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: -60, right: -40,
              child: Container(
                width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFFE040FB).withOpacity(0.30), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -70, left: -50,
              child: Container(
                width: 220, height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [const Color(0xFF7B1FA2).withOpacity(0.35), Colors.transparent],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 56),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: rows,
                ),
              ),
            ),
            Positioned(
              bottom: 14, left: 0, right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.5)),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<int> indices) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: indices.map((i) {
          final int idx = (i % 20) + 1;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white38, width: 1.5),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 5),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/demo_user$idx.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF7B1FA2),
                        child: const Icon(Icons.person, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text('${i + 1}', style: const TextStyle(color: Colors.white70, fontSize: 9)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
        title: const Text('Number of Mic',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Container(width: 3, height: 16, color: const Color(0xFFE040FB)),
                const SizedBox(width: 8),
                const Text('Number of Mic', style: TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 5,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.0,
              children: _options.map(_buildNumberButton).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Container(width: 3, height: 16, color: const Color(0xFFE040FB)),
                const SizedBox(width: 8),
                const Text('Decoration', style: TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          Expanded(child: Center(child: _buildPreview())),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Checkbox(
                  value: _useRecommendedTheme,
                  activeColor: const Color(0xFFE040FB),
                  onChanged: (v) => setState(() => _useRecommendedTheme = v ?? true),
                ),
                const Text('Use recommended theme', style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: GestureDetector(
                onTap: _saving ? null : _confirm,
                child: Container(
                  height: 48,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: _saving
                      ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Confirm', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
