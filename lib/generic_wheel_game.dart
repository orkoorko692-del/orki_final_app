import 'package:flutter/material.dart';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class GenericWheelGame extends StatefulWidget {
  final int roundId;
  final String gameId;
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
  bool _isSpinning = false;
  int? _serverWinningIndex;
  int? _hoveredIndex; 
  int _currentRound = 1;
  
  Timer? _countdownTimer;
  Timer? _handTimer;
  Timer? _spinTimer;

  final _supabase = Supabase.instance.client;
  RealtimeChannel? _channel;

  Map<int, int> _bets = {};
  int _selectedChip = 10000;

  @override
  void initState() {
    super.initState();
    _setupRealtimeSync();
    _startHandAnimation();
  }

  void _startHandAnimation() {
    _handTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (_timer > 0 && !_isSpinning) {
        setState(() {
          _hoveredIndex = ((_hoveredIndex ?? 0) + 1) % 9;
          if (_hoveredIndex == 4) _hoveredIndex = 5;
        });
      }
    });
  }

  void _setupRealtimeSync() {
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
              _serverWinningIndex = roundData['winning_index'];
              _startSpinningAnimation();
            }
          });
        }
      },
    ).subscribe();
    _startNewRound();
  }

  void _startNewRound() {
    _handTimer?.cancel();
    _spinTimer?.cancel();
    setState(() {
      _bets.clear();
      _isSpinning = false;
      _serverWinningIndex = null;
      _hoveredIndex = 0;
      _profit = 0;
      _timer = 30;
    });
    _startHandAnimation();

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timer > 0) {
        setState(() => _timer--);
      } else if (_timer == 0 && !_isSpinning) {
        _handTimer?.cancel();
        _supabase.rpc('calculate_round_winner', params: {
          'target_round_id': widget.roundId,
          'target_game_id': widget.gameId
        });
        _countdownTimer?.cancel();
      }
    });
  }

  void _startSpinningAnimation() {
    _handTimer?.cancel();
    setState(() { _isSpinning = true; });
    int spinCount = 0;
    _spinTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _hoveredIndex = ((_hoveredIndex ?? 0) + 1) % 9;
        if (_hoveredIndex == 4) _hoveredIndex = 5;
      });
      spinCount++;
      if (spinCount >= 50) {
        _spinTimer?.cancel();
        setState(() {
          _isSpinning = false;
          _hoveredIndex = _serverWinningIndex;
        });
        _calculateWinningsAndShowPopup();
      }
    });
  }

  void _calculateWinningsAndShowPopup() {
    if (_serverWinningIndex == null) return;
    int totalWin = 0;
    if (_serverWinningIndex != 4) {
      int fruitIndex = _serverWinningIndex! > 4 ? _serverWinningIndex! - 1 : _serverWinningIndex!;
      int multiplier = widget.items[fruitIndex]['multiplier'] as int? ?? 0;
      if (_bets.containsKey(_serverWinningIndex)) {
        int betAmount = _bets[_serverWinningIndex]!;
        totalWin = betAmount * multiplier;
      }
    }
    setState(() {
      if (totalWin > 0) {
        _balance += totalWin;
        _profit = totalWin;
      }
    });
    _showResultPopup(totalWin);
  }

  void _showResultPopup(int totalWin) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.65,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2D1457), Color(0xFF1A0B2E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            border: Border.all(color: Colors.amber, width: 3),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                decoration: const BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Text('Round $_currentRound of Today', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 30, spreadRadius: 10)],
                ),
                child: _buildItemDisplay(widget.items[_serverWinningIndex! > 4 ? _serverWinningIndex! - 1 : _serverWinningIndex!], 90),
              ),
              const SizedBox(height: 20),
              Text(
                totalWin > 0 ? '🎉 You Won $_profit Coins!' : 'You didn\'t win this round',
                style: TextStyle(color: totalWin > 0 ? Colors.greenAccent : Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              const Text('Biggest Winners of This Round', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildWinnerAvatar('SHANTO', '50000000', Colors.grey, 2),
                  _buildWinnerAvatar('MEXPOG', '75000000', Colors.amber, 1),
                  _buildWinnerAvatar('Ahamul', '40000000', Colors.brown, 3),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _startNewRound();
                    _supabase.from('current_round').update({'is_spinning': false, 'winning_index': null, 'round_number': _currentRound + 1}).eq('id', widget.roundId);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.amber,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('PLAY NEXT ROUND', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildWinnerAvatar(String name, String amount, Color crownColor, int rank) {
    double size = rank == 1 ? 90 : 70;
    return Column(
      children: [
        Icon(Icons.emoji_events, color: crownColor, size: rank == 1 ? 50 : 40),
        CircleAvatar(
          radius: size / 2,
          backgroundColor: Colors.grey[800],
          child: const Icon(Icons.person, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        Text('🪙 $amount', style: const TextStyle(color: Colors.amber, fontSize: 12)),
      ],
    );
  }

  void _placeBet(int index) {
    if (_isSpinning || _serverWinningIndex != null || _timer <= 0) return;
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
    _handTimer?.cancel();
    _spinTimer?.cancel();
    _channel?.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: const Color(0xFF2D1457),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF3A1C6E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.amber, width: 2),
              boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.2), blurRadius: 10)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Balance: 🪙 $_balance', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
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
                  color: const Color(0xFF2D1457),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.amber, width: 3),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 15)],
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
            padding: const EdgeInsets.symmetric(vertical: 20),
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

  Widget _buildItemDisplay(Map<String, dynamic> item, double size) {
    final String? imagePath = item['image'] as String?;
    if (imagePath != null && imagePath.isNotEmpty) {
      return Image.asset(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Text(item['emoji'] ?? '❓', style: TextStyle(fontSize: size));
        },
      );
    }
    return Text(item['emoji'] ?? '❓', style: TextStyle(fontSize: size));
  }

  Widget _buildCell(int index) {
    if (index == 4) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A0B2E),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.amber, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Drawing Time', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.redAccent, width: 2),
                boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.5), blurRadius: 10)],
              ),
              child: Text('$_timer', style: const TextStyle(color: Colors.redAccent, fontSize: 40, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
            ),
          ],
        ),
      );
    }

    int itemIndex = index > 4 ? index - 1 : index;
    var item = widget.items[itemIndex];
    bool hasBet = _bets.containsKey(index);
    bool isHovered = _hoveredIndex == index;

    return GestureDetector(
      onTap: () => _placeBet(index),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [(item['color'] as Color? ?? Colors.grey).withOpacity(0.6), (item['color'] as Color? ?? Colors.grey).withOpacity(0.2)],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasBet ? Colors.greenAccent : Colors.amber.withOpacity(0.8),
                width: hasBet ? 4 : 2,
              ),
              boxShadow: hasBet ? [BoxShadow(color: Colors.greenAccent.withOpacity(0.4), blurRadius: 10)] : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: _buildItemDisplay(item, 45),
                ),
                Text('${item['multiplier'] ?? 0} Times', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                if (hasBet)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.8), borderRadius: BorderRadius.circular(5)),
                    child: Text('Bet: ${_bets[index]}', style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
          if (isHovered)
            Positioned(
              bottom: 10,
              right: 10,
              child: Icon(
                Icons.touch_app, 
                color: Colors.white, 
                size: 35,
                shadows: [Shadow(color: Colors.amber, blurRadius: 15), Shadow(color: Colors.black, blurRadius: 10)],
              ),
            )
        ],
      ),
    );
  }

  Widget _buildChip(int amount, String label, Color color) {
    bool isSelected = _selectedChip == amount;
    return GestureDetector(
      onTap: () {
        if (!_isSpinning && _timer > 0) {
          setState(() => _selectedChip = amount);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isSelected ? color : const Color(0xFF1A0B2E),
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
          boxShadow: isSelected ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 15, spreadRadius: 2)] : [],
        ),
        child: Center(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
            ),
            padding: const EdgeInsets.all(5),
            child: Center(
              child: Text(label, style: TextStyle(color: isSelected ? Colors.white : color, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }
}
