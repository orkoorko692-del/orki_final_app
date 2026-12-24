import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_service.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});
  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> with SingleTickerProviderStateMixin {
  late AnimationController _shine;
  int _tab = 0; // 0 = Golds, 1 = Diamonds
  int _goldBalance = 0;
  int _diamondBalance = 0;
  String? _userId;
  RealtimeChannel? _walletChannel;

  // $1 = 3,000,000 কয়েন
  final List<Map<String, dynamic>> _packs = [
    {'usd': 1, 'coins': 3000000},
    {'usd': 5, 'coins': 15000000},
    {'usd': 10, 'coins': 30000000},
    {'usd': 50, 'coins': 150000000},
    {'usd': 100, 'coins': 300000000},
  ];

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    _load();
  }

  Future<void> _load() async {
    try {
      _userId ??= await LocalService.getData('user_id');
      if (_userId == null || _userId!.isEmpty) {
        if (mounted) setState(() { _goldBalance = 0; _diamondBalance = 0; });
        return;
      }
      final data = await Supabase.instance.client
          .from('users')
          .select('coins, diamonds')
          .eq('id', _userId!)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _goldBalance = (data?['coins'] ?? 0) is int ? (data!['coins'] ?? 0) : int.tryParse((data?['coins'] ?? '0').toString()) ?? 0;
        _diamondBalance = (data?['diamonds'] ?? 0) is int ? (data!['diamonds'] ?? 0) : int.tryParse((data?['diamonds'] ?? '0').toString()) ?? 0;
      });
      _setupRealtime();
    } catch (e) {
      print('Wallet load error: $e');
    }
  }

  void _setupRealtime() {
    _walletChannel?.unsubscribe();
    if (_userId == null) return;
    _walletChannel = Supabase.instance.client
        .channel('wallet_$_userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: _userId!,
          ),
          callback: (payload) {
            final n = payload.newRecord;
            if (n != null && mounted) {
              final c = n['coins'];
              final d = n['diamonds'];
              setState(() {
                _goldBalance = c is int ? c : int.tryParse((c ?? '0').toString()) ?? _goldBalance;
                _diamondBalance = d is int ? d : int.tryParse((d ?? '0').toString()) ?? _diamondBalance;
              });
            }
          },
        )
        .subscribe();
  }

  Future<void> _refresh() async {
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Balance refreshed'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _buyPack(Map<String, dynamic> pack) async {
    _userId ??= await LocalService.getData('user_id');
    if (_userId == null || _userId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first'), backgroundColor: Colors.redAccent),
      );
      return;
    }
    try {
      final newBalance = _goldBalance + (pack['coins'] as int);
      await Supabase.instance.client
          .from('users')
          .update({'coins': newBalance})
          .eq('id', _userId!);
      if (!mounted) return;
      setState(() => _goldBalance = newBalance);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Recharged \$${pack['usd']} — added ${pack['coins']} coins'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recharge failed: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }


  Future<void> _showExchangeDialog() async {
    final c = TextEditingController();
    final res = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C3E),
        title: const Text('Exchange golds', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Diamonds: $_diamondBalance', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            Text('Golds: $_goldBalance', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 8),
            const Text('The number of diamonds must be a multiple of 10', style: TextStyle(color: Color(0xFFE040FB), fontSize: 11)),
            const SizedBox(height: 8),
            TextField(
              controller: c,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Enter diamonds to convert',
                hintStyle: TextStyle(color: Colors.white38),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              final v = int.tryParse(c.text.trim()) ?? 0;
              Navigator.pop(ctx, v);
            },
            child: const Text('Exchange', style: TextStyle(color: Color(0xFFE040FB))),
          ),
        ],
      ),
    );
    if (res == null || res <= 0) return;
    if (res % 10 != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Must be multiple of 10'), backgroundColor: Colors.redAccent),
      );
      return;
    }
    if (res > _diamondBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient diamonds'), backgroundColor: Colors.redAccent),
      );
      return;
    }
    _userId ??= await LocalService.getData('user_id');
    if (_userId == null || _userId!.isEmpty) return;
    try {
      final newDiamonds = _diamondBalance - res;
      final newGolds = _goldBalance + res;
      await Supabase.instance.client
          .from('users')
          .update({'diamonds': newDiamonds, 'coins': newGolds})
          .eq('id', _userId!);
      if (mounted) {
        setState(() {
          _diamondBalance = newDiamonds;
          _goldBalance = newGolds;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Converted $res diamonds to $res golds')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exchange failed: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3ECFF),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: _tab == 0
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF8A4FFF), Color(0xFFD4A017)],
                      )
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF6A1B9A), Color(0xFF2196F3)],
                      ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _tab = 0),
                        child: Text('Golds',
                            style: TextStyle(
                                color: _tab == 0 ? Colors.white : Colors.white60,
                                fontSize: 16,
                                fontWeight: _tab == 0 ? FontWeight.bold : FontWeight.w500)),
                      ),
                      const SizedBox(width: 24),
                      GestureDetector(
                        onTap: () => setState(() => _tab = 1),
                        child: Text('Diamonds',
                            style: TextStyle(
                                color: _tab == 1 ? Colors.white : Colors.white60,
                                fontSize: 16,
                                fontWeight: _tab == 1 ? FontWeight.bold : FontWeight.w500)),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        onPressed: _refresh,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Balance', style: TextStyle(color: Colors.white70, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(
                                '${_tab == 0 ? _goldBalance : _diamondBalance}',
                                style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _tab == 0 ? Icons.monetization_on : Icons.diamond,
                          color: Colors.white.withOpacity(0.3),
                          size: 70,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _tab == 0 ? _buildGolds() : _buildDiamonds(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGolds() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: const Color(0xFFFFF3E0),
          child: Row(
            children: const [
              Icon(Icons.campaign, color: Colors.orange, size: 18),
              SizedBox(width: 6),
              Expanded(
                child: Text('coins! 2026 New Year Surprise!! Thank you for your continued support',
                    style: TextStyle(color: Color(0xFFE65100), fontSize: 12),
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.1,
            ),
            itemCount: _packs.length,
            itemBuilder: (context, i) {
              final p = _packs[i];
              return AnimatedBuilder(
                animation: _shine,
                builder: (context, _) {
                  final t = _shine.value;
                  return GestureDetector(
                    onTap: () => _buyPack(p),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('🪙', style: TextStyle(fontSize: 28)),
                                  const SizedBox(height: 4),
                                  Text('${p['coins']}',
                                      style: const TextStyle(
                                          color: Colors.black87, fontSize: 15, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(-1 + 2 * t, 0),
                                end: Alignment(1 + 2 * t, 0),
                                colors: const [Color(0xFF8A4FFF), Color(0xFFD4A017), Color(0xFF8A4FFF)],
                              ),
                              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
                            ),
                            child: Center(
                              child: Text('\$${p['usd']}',
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFF6F91), Color(0xFF8A4FFF)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: const [
              Expanded(
                child: Text('First Recharge Gift Pack',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
              ),
              Text('🎁', style: TextStyle(fontSize: 34)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _optionTile(Icons.language, 'Website Recharge', Colors.orange),
        _optionTile(Icons.business_center, 'Recharge agent', Colors.orange),
        _optionTile(Icons.favorite, 'Recharge friend', Colors.pinkAccent),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _optionTile(IconData icon, String label, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 6),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDiamonds() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          color: Colors.white,
          child: const Text(
            'You can get diamonds by receiving gifts.Data will be updated every ten minutesWealth level and active level ≥ 5',
            style: TextStyle(color: Color(0xFF1976D2), fontSize: 12),
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _showExchangeDialog,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF6A1B9A)]),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Center(
              child: Text('Exchange golds', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
