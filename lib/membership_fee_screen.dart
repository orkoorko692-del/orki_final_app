import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MembershipFeeScreen extends StatefulWidget {
  final String? roomId;
  final int initialFee;
  const MembershipFeeScreen({Key? key, this.roomId, this.initialFee = 0}) : super(key: key);

  @override
  State<MembershipFeeScreen> createState() => _MembershipFeeScreenState();
}

class _MembershipFeeScreenState extends State<MembershipFeeScreen> {
  late TextEditingController _feeController;
  List<Map<String, dynamic>> _members = [];
  bool _loadingMembers = true;
  bool _saving = false;
  static const int _maxFee = 5000000;

  @override
  void initState() {
    super.initState();
    _feeController = TextEditingController(text: widget.initialFee.toString());
    _loadMembers();
  }

  @override
  void dispose() {
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    try {
      if (widget.roomId == null || widget.roomId!.isEmpty) {
        if (mounted) setState(() => _loadingMembers = false);
        return;
      }
      final rows = await Supabase.instance.client
          .from('room_members')
          .select('user_id, role, joined_at')
          .eq('room_id', widget.roomId!)
          .order('joined_at', ascending: false)
          .limit(100);
      final List<Map<String, dynamic>> list = [];
      for (final r in (rows as List)) {
        final uid = r['user_id']?.toString() ?? '';
        String name = 'User';
        String avatar = '';
        if (uid.isNotEmpty) {
          try {
            final u = await Supabase.instance.client
                .from('users')
                .select('name, avatar_url')
                .eq('id', uid)
                .maybeSingle();
            if (u != null) {
              name = (u['name'] ?? 'User').toString();
              avatar = (u['avatar_url'] ?? '').toString();
            }
          } catch (_) {}
        }
        list.add({
          'user_id': uid,
          'name': name,
          'avatar_url': avatar,
          'role': (r['role'] ?? 'member').toString(),
        });
      }
      if (mounted) {
        setState(() {
          _members = list;
          _loadingMembers = false;
        });
      }
    } catch (e) {
      print('Load members error: $e');
      if (mounted) setState(() => _loadingMembers = false);
    }
  }

  Future<void> _confirm() async {
    if (_saving) return;
    final int fee = int.tryParse(_feeController.text.trim()) ?? 0;
    if (fee < 0 || fee > _maxFee) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fee must be between 0 and 5,000,000')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      if (widget.roomId != null && widget.roomId!.isNotEmpty) {
        await Supabase.instance.client
            .from('rooms')
            .update({'membership_fee': fee})
            .eq('id', widget.roomId!);
      }
      if (mounted) Navigator.pop(context, fee);
    } catch (e) {
      print('Save membership fee error: $e');
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update')),
        );
      }
    }
  }

  Widget _roleBadge(String role) {
    Color c = const Color(0xFF7B1FA2);
    if (role == 'owner') c = const Color(0xFFE040FB);
    else if (role == 'manager') c = const Color(0xFF9C27B0);
    else if (role == 'admin') c = const Color(0xFF6A1B9A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withOpacity(0.25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withOpacity(0.6), width: 0.8),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMemberTile(Map<String, dynamic> m) {
    final avatar = (m['avatar_url'] ?? '').toString();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: const Color(0xFF4A148C),
            backgroundImage: avatar.startsWith('http') ? NetworkImage(avatar) : null,
            child: !avatar.startsWith('http')
                ? const Icon(Icons.person, color: Colors.white, size: 22)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((m['name'] ?? 'User').toString(),
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('ID: ${m['user_id']}',
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          _roleBadge((m['role'] ?? 'member').toString()),
        ],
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
        title: const Text('Membership Fee',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Row(
              children: [
                Container(width: 3, height: 16, color: const Color(0xFFE040FB)),
                const SizedBox(width: 8),
                const Text('Membership Fee', style: TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              'The golds required for the user to become the room member. The room owner will get 50% of the golds.',
              style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A2438),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF7B1FA2).withOpacity(0.5)),
              ),
              child: TextField(
                controller: _feeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: const InputDecoration(
                  hintText: '0',
                  hintStyle: TextStyle(color: Colors.white38),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Max: 5,000,000', style: TextStyle(color: Colors.white38, fontSize: 11)),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(
              children: [
                Container(width: 3, height: 16, color: const Color(0xFFE040FB)),
                const SizedBox(width: 8),
                const Text('Recently', style: TextStyle(color: Colors.white, fontSize: 15)),
              ],
            ),
          ),
          Expanded(
            child: _loadingMembers
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFE040FB)))
                : _members.isEmpty
                    ? const Center(
                        child: Text('No members yet', style: TextStyle(color: Colors.white38, fontSize: 14)),
                      )
                    : ListView.builder(
                        itemCount: _members.length,
                        itemBuilder: (_, i) => _buildMemberTile(_members[i]),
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
