import 'package:flutter/material.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class GenericWheelGame extends StatefulWidget {
  final int roundId; // ডেটাবেসে ১, ২, ৩, ৪
  final String gameId; // 'fruity_wheel', 'lucky_animals' ইত্যাদি
  final String title;
  final List<Map<String, dynamic>> items;
  final Color themeColor;

  const GenericWheelGame({
    Key? key,
    required this.roundId,
    required this.gameId,
    required this.title,
    required this.items,
    required this.themeColor,
  }) : super(key: key);

  @override
  State<GenericWheelGame> createState() => _GenericWheelGameState();
}

class _GenericWheelGameState extends State<GenericWheelGame> {
  int _balance = 10000000; 
  int _profit = 0;
  int _timer = 30;
  Timer? _countdownTimer;
  bool _isDrawing = false;
  int? _winningIndex;
  int _currentRound = 1;
  final _supabase = Supabase.instance.client;
  RealtimeChannel? _channel;

  List<int> _history = []; 
  Map<int, int> _bets = {};
  int _selectedChip = 10000;

  @override
  void initState() {
    super.initState();
    _setupRealtimeSync();
  }

  void _setupRealtimeSync() {
    // এই নির্দিষ্ট গেমের রাউন্ড শোনা
    _channel = _supabase.channel('public:current_round:${widget.roundId}');
    
    _channel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'current_round',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'id',
        value: widget.roundId,
      ),
      callback: (payload) {
        final roundData = payload.newRecord;
        if (roundData.isNotEmpty) {
          setState(() {
            _currentRound = roundData['round_number'] ?? 1;
            if (roundData['is_spinning'] == true) {
              _isDrawing = true;
              _winningIndex = roundData['winning_index'];
              _calculateWinnings();
            } else {
              if (_winningIndex != null) {
                _history.insert(0, _winningIndex!);
                if (_history.length > 10) _history.removeLast();
              }
              _resetRound();
            }
          });
        }
      },
    ).subscribe();

    _startLocalTimer();
  }

  void _startLocalTimer() {
    _countdownTimer?.cancel();
    setState(() { _timer = 30; });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timer > 0) {
        setState(() => _timer--);
      } else if (_timer == 0 && !_isDrawing) {
        _supabase.rpc('calculate_round_winner', params: {
          'target_round_id': widget.roundId,
          'target_game_id': widget.gameId
        });
        _countdownTimer?.cancel();
      }
    });
  }

  void _resetRound() {
    setState(() {
      _bets.clear();
      _isDrawing = false;
      _winningIndex = null;
      _profit = 0;
    });
    _startLocalTimer();
  }

  void _calculateWinnings() {
    if (_winningIndex == null) return;
    int totalWin = 0;

    if (_winningIndex != 4) {
      int fruitIndex = _winningIndex! > 4 ? _winningIndex! - 1 : _winningIndex!;
      int multiplier = widget.items[fruitIndex]['multiplier'];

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
    if (index == 4) return; 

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
      'game_id': widget.gameId,
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _channel?.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // গেমের থিম কালার অনুযায়ী ব্যাকগ্রাউন্ড ডার্ক করা
    Color bgColor = widget.themeColor.withOpacity(0.15);

    return Scaffold(
      backgroundColor: const Color(0xFF1A0B2E),
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: widget.themeColor.withOpacity(0.5),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: widget.themeColor.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('🪙 $_balance', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Profit: 🪙 $_profit', style: TextStyle(color: _profit > 0 ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: widget.themeColor.withOpacity(0.8), width: 2),
                ),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) => _buildCell(index),
                ),
              ),
            ),
          ),
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            color: widget.themeColor.withOpacity(0.3),
            child: Row(
              children: [
                const Text('History:', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(width: 10),
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _history.length,
                    itemBuilder: (context, index) {
                      int histIndex = _history[index];
                      int itemIdx = histIndex > 4 ? histIndex - 1 : histIndex;
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(widget.items[itemIdx]['emoji'], style: const TextStyle(fontSize: 20)),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: widget.themeColor.withOpacity(0.4),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
      return Container(
        decoration: BoxDecoration(
          color: widget.themeColor.withOpacity(0.8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Drawing Time', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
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

    int itemIndex = index > 4 ? index - 1 : index;
    var item = widget.items[itemIndex];
    bool isWinner = _winningIndex == index;
    bool hasBet = _bets.containsKey(index);

    return GestureDetector(
      onTap: () => _placeBet(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isWinner ? Colors.amber : item['color'].withOpacity(0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasBet ? Colors.greenAccent : (isWinner ? Colors.white : item['color'].withOpacity(0.5)),
            width: hasBet ? 3 : 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item['emoji'], style: const TextStyle(fontSize: 35)),
            const SizedBox(height: 2),
            Text('${item['multiplier']} Times', style: TextStyle(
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
        ),
        child: Text(label, style: TextStyle(color: isSelected ? Colors.white : color, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
