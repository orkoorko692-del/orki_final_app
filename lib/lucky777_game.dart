import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Symbol {
  final String emoji;
  final String name;
  final double payout;
  final int weight;
  const _Symbol(this.emoji, this.name, this.payout, this.weight);
}

class Lucky777Game extends StatefulWidget {
  final int coins;
  const Lucky777Game({super.key, this.coins = 100000});
  @override
  State<Lucky777Game> createState() => _Lucky777GameState();
}

class _Lucky777GameState extends State<Lucky777Game> {
  static const List<_Symbol> _symbols = [
    _Symbol('7️⃣', 'Seven', 70.0, 1),
    _Symbol('👑', 'Crown', 200.0, 2),
    _Symbol('🍉', 'Watermelon', 60.0, 4),
    _Symbol('🍇', 'Grapes', 20.0, 8),
    _Symbol('🫐', 'Plum', 10.0, 10),
    _Symbol('🍒', 'Cherry', 6.0, 14),
    _Symbol('🍊', 'Orange', 3.0, 18),
    _Symbol('🍋', 'Lemon', 1.0, 22),
    _Symbol('🍓', 'Strawberry', 0.6, 26),
  ];

  final List<List<int>> _grid = [
    [8, 5, 7],
    [6, 3, 2],
    [4, 1, 0],
  ];

  static const List<List<List<int>>> _paylines = [
    [[0,0],[0,1],[0,2]],
    [[1,0],[1,1],[1,2]],
    [[2,0],[2,1],[2,2]],
    [[0,0],[1,1],[2,2]],
    [[2,0],[1,1],[0,2]],
  ];

  final Random _rand = Random();
  bool _spinning = false;
  bool _autoSpin = false;
  int _bet = 2500;
  int _balance = 90149;
  int _todayWin = 0;
  int _lastWin = 0;
  int _jackpotPool = 841380769;
  int _freeSpins = 0;
  List<List<int>> _winningCells = [];

  static const List<int> _betSteps = [
    100, 500, 1000, 2500, 5000, 10000, 25000, 50000, 100000, 500000
  ];

  @override
  void initState() {
    super.initState();
    _balance = widget.coins;
  }

  int _pickSymbol() {
    final total = _symbols.fold<int>(0, (s, e) => s + e.weight);
    int r = _rand.nextInt(total);
    for (int i = 0; i < _symbols.length; i++) {
      r -= _symbols[i].weight;
      if (r < 0) return i;
    }
    return _symbols.length - 1;
  }

  void _changeBet(int dir) {
    if (_spinning) return;
    final idx = _betSteps.indexOf(_bet);
    if (idx == -1) {
      setState(() => _bet = 2500);
      return;
    }
    final nIdx = (idx + dir).clamp(0, _betSteps.length - 1);
    setState(() => _bet = _betSteps[nIdx]);
  }

  Future<void> _spin() async {
    if (_spinning) return;
    if (_freeSpins == 0 && _balance < _bet) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough coins')),
      );
      setState(() => _autoSpin = false);
      return;
    }
    setState(() {
      _spinning = true;
      _lastWin = 0;
      _winningCells = [];
      if (_freeSpins == 0) _balance -= _bet;
    });

    for (int step = 0; step < 25; step++) {
      if (!mounted) return;
      setState(() {
        for (int r = 0; r < 3; r++) {
          for (int c = 0; c < 3; c++) {
            _grid[r][c] = _pickSymbol();
          }
        }
      });
      await Future.delayed(const Duration(milliseconds: 70 + step * 6));
    }

    final finalGrid = List.generate(3, (_) => List.generate(3, (_) => _pickSymbol()));
    if (mounted) {
      setState(() {
        for (int r = 0; r < 3; r++) {
          for (int c = 0; c < 3; c++) {
            _grid[r][c] = finalGrid[r][c];
          }
        }
      });
    }

    double totalWin = 0;
    List<List<int>> wins = [];
    for (final line in _paylines) {
      final a = _symbols[_grid[line[0][0]][line[0][1]]];
      final b = _symbols[_grid[line[1][0]][line[1][1]]];
      final c = _symbols[_grid[line[2][0]][line[2][1]]];
      if (a.name == b.name && b.name == c.name) {
        if (a.name == 'Seven') {
          totalWin += _jackpotPool * 0.7;
        } else {
          totalWin += _bet * a.payout;
        }
        wins.addAll(line);
      }
    }

    int sevens = 0, crowns = 0;
    for (final row in _grid) {
      for (final s in row) {
        if (_symbols[s].name == 'Seven') sevens++;
        if (_symbols[s].name == 'Crown') crowns++;
      }
    }
    int gainedFreeSpins = 0;
    if (sevens >= 3) gainedFreeSpins = 5;
    else if (crowns >= 3) gainedFreeSpins = 3;

    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final winInt = totalWin.round();
    setState(() {
      _winningCells = wins;
      _lastWin = winInt;
      if (winInt > 0) {
        _balance += winInt;
        _todayWin += winInt;
      }
      if (gainedFreeSpins > 0) _freeSpins += gainedFreeSpins;
      if (_freeSpins > 0 && winInt == 0) _freeSpins--;
      _spinning = false;
    });

    if (winInt >= _bet * 5 && mounted) {
      await _showSuperWin(winInt);
    }

    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid != null) {
        await Supabase.instance.client
            .from('users')
            .update({'coins': _balance}).eq('id', uid);
      }
    } catch (_) {}

    if (_autoSpin && mounted) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (_autoSpin) _spin();
    }
  }

  Future<void> _showSuperWin(int amount) async {
    await showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              colors: [Color(0xFFFF6F00), Color(0xFF8E24AA), Colors.transparent],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('SUPER WIN',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Colors.amber,
                    shadows: [Shadow(color: Colors.orange, blurRadius: 12)],
                  )),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber, width: 2),
                ),
                child: Text('💲 $amount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    )),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.shade700,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('COLLECT',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRules() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF8B0000),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('RULES',
                  style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Classic Slots 5 lines',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 12),
              const Text('Wins 70% of the Jackpot pool!',
                  style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ..._symbols.where((s) => s.name != 'Seven').map((s) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Text('${s.emoji}${s.emoji}${s.emoji}',
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 12),
                        Text('×${s.payout}',
                            style: const TextStyle(color: Colors.white, fontSize: 14)),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CLOSE', style: TextStyle(color: Colors.amber)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0B1F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1433),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Lucky 777',
            style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.amber, size: 22),
            onPressed: _showRules,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF2A1508),
              border: Border.all(color: Colors.amber, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber, size: 22),
                const SizedBox(width: 8),
                const Text('JACKPOT',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    )),
                const Spacer(),
                Text('💲 $_jackpotPool',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    )),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFE8C48A), Color(0xFFB8860B), Color(0xFF8B5A00)],
                ),
                border: Border.all(color: Colors.amber.shade900, width: 2),
              ),
              child: Column(
                children: [
                  for (int r = 0; r < 3; r++)
                    Expanded(
                      child: Row(
                        children: [
                          for (int c = 0; c < 3; c++)
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.92),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: _isWinningCell(r, c)
                                        ? Colors.amber
                                        : Colors.transparent,
                                    width: _isWinningCell(r, c) ? 3 : 0,
                                  ),
                                  boxShadow: _isWinningCell(r, c)
                                      ? [
                                          BoxShadow(
                                            color: Colors.amber.withOpacity(0.8),
                                            blurRadius: 12,
                                            spreadRadius: 1,
                                          )
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _symbols[_grid[r][c]].emoji,
                                  style: const TextStyle(fontSize: 42),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _statBox('Bet Gear', '$_bet', const Color(0xFF1B5E20)),
                const SizedBox(width: 6),
                _statBox("ToDay's Win", '$_todayWin', const Color(0xFF3E2723)),
                const SizedBox(width: 6),
                _statBox('Win', '$_lastWin', const Color(0xFFB71C1C)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Row(
              children: [
                _controlBtn('BET\n−', () => _changeBet(-1)),
                const SizedBox(width: 6),
                _controlBtn('BET\n+', () => _changeBet(1)),
                const SizedBox(width: 6),
                _controlBtn(
                  'AUTO',
                  () {
                    setState(() => _autoSpin = !_autoSpin);
                    if (_autoSpin && !_spinning) _spin();
                  },
                  active: _autoSpin,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: _spinning ? null : _spin,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: _spinning
                              ? [Colors.grey, Colors.grey.shade700]
                              : [const Color(0xFF1B5E20), const Color(0xFF43A047), const Color(0xFF66BB6A)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (_spinning ? Colors.grey : Colors.green).withOpacity(0.6),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: _freeSpins > 0
                          ? Text(
                              'Free\n×$_freeSpins',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  height: 1.1),
                            )
                          : Text(
                              _spinning ? '...' : 'SPIN',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isWinningCell(int r, int c) {
    return _winningCells.any((cell) => cell[0] == r && cell[1] == c);
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.withOpacity(0.5), width: 1),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600)),
            Text(value,
                style: const TextStyle(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _controlBtn(String label, VoidCallback onTap, {bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: active ? const Color(0xFFE040FB) : const Color(0xFF37474F),
          border: Border.all(color: Colors.amber.withOpacity(0.5), width: 1),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 4),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, height: 1.1),
        ),
      ),
    );
  }
}
