import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class FruitMasterPage extends StatefulWidget {
  const FruitMasterPage({super.key});

  @override
  State<FruitMasterPage> createState() => _FruitMasterPageState();
}

class _FruitMasterPageState extends State<FruitMasterPage>
    with SingleTickerProviderStateMixin {
  // Fruits in order from top (12 o'clock) clockwise:
  // 0: Pineapple (top), 1: Watermelon, 2: Grapes, 3: Strawberry,
  // 4: Kiwi (bottom), 5: Papaya, 6: Banana, 7: Mango
  final List<double> _weights = [
    12, // pineapple
    10, // watermelon
    5,  // grapes
    20, // strawberry
    5,  // kiwi
    50, // papaya
    5,  // banana
    10, // mango
  ];

  int _secondsLeft = 30;
  Timer? _timer;
  late AnimationController _spinController;
  double _wheelTurns = 0; // final rotation in turns
  bool _spinning = false;
  int? _winnerIndex;
  final List<int> _recentResults = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = 30;
    _winnerIndex = null;
    _wheelTurns = 0;
    _spinController.reset();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        }
        if (_secondsLeft <= 0) {
          _timer?.cancel();
          _startSpin();
        }
      });
    });
  }

  int _pickWeightedResult() {
    final total = _weights.reduce((a, b) => a + b);
    double r = _random.nextDouble() * total;
    for (int i = 0; i < _weights.length; i++) {
      r -= _weights[i];
      if (r <= 0) return i;
    }
    return 0;
  }

  void _startSpin() {
    final winner = _pickWeightedResult();
    final fruitCount = _weights.length;
    // fruit i sits at angle = i * (360/fruitCount) from top, clockwise.
    // We need wheel to stop so that winner is at top (0 deg).
    // Wheel rotation in turns (clockwise): finalTurns such that
    // winner angle + finalTurns*360 ≡ 0 (mod 360)
    final fruitAngle = winner * (360 / fruitCount);
    // negative to rotate clockwise so that fruitAngle moves to top
    double neededTurns = (360 - fruitAngle) / 360.0;
    // add many full spins
    final fullSpins = 6 + _random.nextInt(3);
    final targetTurns = fullSpins + neededTurns;

    _wheelTurns = targetTurns;
    setState(() {
      _spinning = true;
      _winnerIndex = winner;
    });
    _spinController.forward(from: 0).whenComplete(() {
      if (mounted) {
        setState(() {
          _spinning = false;
          _recentResults.insert(0, winner);
          if (_recentResults.length > 8) {
            _recentResults.removeLast();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Main background
          Image.asset('assets/fruit_master.png', fit: BoxFit.fill),

          // Spinning wheel
          Align(
            alignment: const Alignment(0.0, -0.40),
            child: FractionallySizedBox(
              widthFactor: 0.88,
              child: AnimatedBuilder(
                animation: _spinController,
                builder: (context, child) {
                  final curved = Curves.easeOutCubic
                      .transform(_spinController.value);
                  final turns = _wheelTurns * curved;
                  return Transform.rotate(
                    angle: turns * 2 * pi,
                    alignment: const Alignment(0.0, -0.113),
                    child: child,
                  );
                },
                child: Image.asset('assets/fruit_wheel.png', fit: BoxFit.contain),
              ),
            ),
          ),

          // Toucan timer bird (bigger) + countdown inside its blue box
          Align(
            alignment: const Alignment(0.0, -0.30),
            child: FractionallySizedBox(
              widthFactor: 0.40,
              child: AspectRatio(
                aspectRatio: 704 / 1439,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Image.asset('assets/fruit_timer_bird.png',
                          fit: BoxFit.contain),
                    ),
                    // Blue box sits around 60-70% height from top
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Align(
                        alignment: const Alignment(0.0, 0.26),
                        child: Text(
                          _spinning
                              ? 'SPIN'
                              : '${_secondsLeft.toString().padLeft(2, '0')}s',
                          style: const TextStyle(
                            color: Color(0xFFFFD700),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Recent Results row (newest at left, older shifted right)
          Align(
            alignment: const Alignment(0.0, 0.545),
            child: Padding(
              padding: const EdgeInsets.only(left: 150, right: 12),
              child: Row(
                children: List.generate(8, (i) {
                  final hasResult = i < _recentResults.length;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: hasResult
                            ? ClipOval(
                                child: Image.asset(
                                  'assets/fruit_icons/fruit_${_recentResults[i]}.png',
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Winner banner after spin
          if (_winnerIndex != null && !_spinning)
            Align(
              alignment: const Alignment(0.0, -0.72),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFD700), width: 2),
                ),
                child: Text(
                  'Winner: ${_fruitNames[_winnerIndex!]}',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          // Back button
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  icon:
                      const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const List<String> _fruitNames = [
    'Pineapple',
    'Watermelon',
    'Grapes',
    'Strawberry',
    'Kiwi',
    'Papaya',
    'Banana',
    'Mango',
  ];
}
