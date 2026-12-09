import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class FruitLotteryGame extends StatefulWidget {
  const FruitLotteryGame({Key? key}) : super(key: key);

  @override
  State<FruitLotteryGame> createState() => _FruitLotteryGameState();
}

class _FruitLotteryGameState extends State<FruitLotteryGame> {
  int _balance = 10000000; // ডেমো ব্যালেন্স
  int _profit = 0;
  int _timer = 30;
  Timer? _countdownTimer;
  bool _isDrawing = false;
  int? _winningIndex;
  int _currentRound = 1;
  final _supabase = Supabase.instance.client;

  // ৮টি আসল ফলের ডেটা (মাঝখানের টাইমার বাদে)
  final List<Map<String, dynamic>> _fruits = [
    {'name': 'Orange', 'emoji': '🍊', 'multiplier': 5, 'color': Colors.orange},
    {'name': 'Kiwi', 'emoji': '🥝', 'multiplier': 5, 'color': Colors.lightGreen},
    {'name': 'Tomato', 'emoji': '🍅', 'multiplier': 5, 'color': Colors.redAccent},
    {'name': 'Avocado', 'emoji': '🥑', 'multiplier': 45, 'color': Colors.green},
    {'name': 'Watermelon', 'emoji': '🍉', 'multiplier': 5, 'color': Colors.greenAccent}, // Index 5
    {'name': 'Lemon', 'emoji': '🍋', 'multiplier': 25, 'color': Colors.yellow},
    {'name': 'Grapes', 'emoji': '🍇', 'multiplier': 15, 'color': Colors.purpleAccent},
    {'name': 'Strawberry', 'emoji': '🍓', 'multiplier': 10, 'color': Colors.pinkAccent},
  ];

  Map<int, int> _bets = {};
  int _selectedChip = 10000;

  @override
  void initState() {
    super.initState();
    _listenToServer();
    _startLocalTimer();
  }

  void _listenToServer() {
    _supabase.from('current_round').stream(primaryKey: ['id']).eq('id', 1).listen((data) {
      if (data.isNotEmpty) {
        final roundData = data.first;
        setState(() {
          _currentRound = roundData['round_number'] ?? 1;
          if (roundData['is_spinning'] == true) {
            _isDrawing = true;
            _winningIndex = roundData['winning_index'];
            _calculateWinnings();
          } else {
            _isDrawing = false;
            _winningIndex = null;
            _resetRound();
          }
        });
      }
    });
  }

  void _startLocalTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timer > 0) {
        setState(() => _timer--);
      } else if (_timer == 0 && !_isDrawing) {
        _supabase.rpc('calculate_round_winner');
        _countdownTimer?.cancel();
      }
    });
  }

  void _resetRound() {
    _bets.clear();
    setState(() {
      _timer = 30;
      _profit = 0;
      _startLocalTimer();
    });
  }

  void _calculateWinnings() {
    if (_winningIndex == null) return;
    int totalWin = 0;

    if (_winningIndex != 4) {
      int fruitIndex = _winningIndex! > 4 ? _winningIndex! - 1 : _winningIndex!;
      int multiplier = _fruits[fruitIndex]['multiplier'];

      if (_bets.containsKey(_winningIndex)) {
        int betAmount = _bets[_winningIndex]!;
        totalWin = betAmount * multiplier;
      }
    }

    setState(() {
      if (totalWin > 0) {
        _balance += totalWin;
        _profit = totalWin;
      } else {
        _profit = 0;
      }
    });
  }

  void _placeBet(int index) {
    if (_isDrawing || _winningIndex != null || _timer <= 0) return;
    if (index == 4) return; // মাঝখানে বাজি ধরা যাবে না

    if (_bets.length >= 6 && !_bets.containsKey(index)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('সর্বোচ্চ ৬টি ঘরে বাজি ধরতে পারবেন!')));
      return;
    }

    if (_balance < _selectedChip) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('পর্যাপ্ত ব্যালেন্স নেই!')));
      return;
    }

    setState(() {
      _balance -= _selectedChip;
      _bets[index] = (_bets[index] ?? 0) + _selectedChip;
    });

    _supabase.from('game_bets').insert({
      'user_id': 'user_demo',
      'round_number': _currentRound,
      'fruit_index': index,
      'amount': _selectedChip,
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0B2E), // ডার্ক পার্পল ব্যাকগ্রাউন্ড
      appBar: AppBar(
        title: const Text('Fruits', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: const Color(0xFF2D1457),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // টপ হেডার (ব্যালেন্স ও প্রফিট)
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF3A1C6E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Text('Balance: ', style: TextStyle(color: Colors.white70)),
                    Text('🪙 $_balance', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                Row(
                  children: [
                    const Text('Profit: ', style: TextStyle(color: Colors.white70)),
                    Text('🪙 $_profit', style: TextStyle(color: _profit > 0 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ],
            ),
          ),

          // মেইন গ্রিড
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D1457),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.amber.withOpacity(0.5), width: 2),
                  boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 10, spreadRadius: 2)],
                ),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    return _buildCell(index);
                  },
                ),
              ),
            ),
          ),

          // চিপস সিলেকশন
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: const BoxDecoration(
              color: Color(0xFF2D1457),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildChip(10000, '10K', Colors.orange),
                _buildChip(100000, '100K', Colors.green),
                _buildChip(1000000, '1M', Colors.blue),
                _buildChip(10000000, '10M', Colors.purple),
                _buildChip(100000000, '100M', Colors.red),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCell(int index) {
    if (index == 4) {
      // মাঝখানের টাইমার
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF4A148C),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber, width: 2),
          boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Drawing Time', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.redAccent, width: 2),
              ),
              child: Text('$_timer', style: const TextStyle(color: Colors.redAccent, fontSize: 35, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
            ),
          ],
        ),
      );
    }

    int fruitIndex = index > 4 ? index - 1 : index;
    var fruit = _fruits[fruitIndex];
    bool isWinner = _winningIndex == index;
    bool hasBet = _bets.containsKey(index);

    return GestureDetector(
      onTap: () => _placeBet(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isWinner ? Colors.amber : fruit['color'].withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasBet ? Colors.greenAccent : (isWinner ? Colors.white : fruit['color'].withOpacity(0.5)),
            width: hasBet ? 3 : 1.5,
          ),
          boxShadow: isWinner ? [BoxShadow(color: Colors.amber.withOpacity(0.8), blurRadius: 20, spreadRadius: 5)] : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(fruit['emoji'], style: const TextStyle(fontSize: 35)),
            const SizedBox(height: 2),
            Text('${fruit['multiplier']} Times', style: TextStyle(
              color: isWinner ? Colors.black : Colors.white, 
              fontWeight: FontWeight.bold, fontSize: 11
            )),
            if (hasBet)
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(5)),
                child: Text('Bet: ${_bets[index]}', style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(int amount, String label, Color color) {
    bool isSelected = _selectedChip == amount;
    return GestureDetector(
      onTap: () {
        if (!_isDrawing && _timer > 0) {
          setState(() => _selectedChip = amount);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color : const Color(0xFF1A0B2E),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 10, spreadRadius: 2)] : [],
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : color, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
