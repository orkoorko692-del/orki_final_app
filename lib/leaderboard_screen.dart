import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _topUsers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTopUsers();
  }

  void _fetchTopUsers() async {
    try {
      final data = await _supabase
          .from('users')
          .select('name, total_won, avatar_url')
          .order('total_won', ascending: false)
          .limit(20);
      
      setState(() {
        _topUsers = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text('Top 20 Winners', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E1E2D),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: _topUsers.length,
              itemBuilder: (context, index) {
                final user = _topUsers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: index == 0 ? Colors.amber.withOpacity(0.2) : const Color(0xFF1E1E2D),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: index == 0 ? Colors.amber : Colors.transparent),
                  ),
                  child: Row(
                    children: [
                      Text('${index + 1}', style: TextStyle(color: index == 0 ? Colors.amber : Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 15),
                      CircleAvatar(
                        backgroundColor: Colors.grey,
                        backgroundImage: user['avatar_url'] != null ? NetworkImage(user['avatar_url']) : null,
                        child: user['avatar_url'] == null ? const Icon(Icons.person, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Text(user['name'] ?? 'Unknown', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                      Text('🪙 ${user['total_won'] ?? 0}', style: const TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
