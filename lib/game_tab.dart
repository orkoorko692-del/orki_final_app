import 'package:flutter/material.dart';
import 'generic_wheel_game.dart';
import 'leaderboard_screen.dart';

class GameTab extends StatelessWidget {
  const GameTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ৪টি রিয়েল-টাইম গেমের কনফিগারেশন
    final List<Map<String, dynamic>> games = [
      {
        'roundId': 1, 'gameId': 'fruity_wheel', 'name': 'Fruity Wheel', 'image': 'assets/game_lucky.png',
        'themeColor': Colors.purple,
        'items': [
          {'name': 'Orange', 'emoji': '🍊', 'multiplier': 5, 'color': Colors.orange},
          {'name': 'Kiwi', 'emoji': '🥝', 'multiplier': 5, 'color': Colors.lightGreen},
          {'name': 'Tomato', 'emoji': '🍅', 'multiplier': 5, 'color': Colors.redAccent},
          {'name': 'Avocado', 'emoji': '🥑', 'multiplier': 45, 'color': Colors.green},
          {'name': 'Watermelon', 'emoji': '🍉', 'multiplier': 5, 'color': Colors.greenAccent},
          {'name': 'Lemon', 'emoji': '🍋', 'multiplier': 25, 'color': Colors.yellow},
          {'name': 'Grapes', 'emoji': '🍇', 'multiplier': 15, 'color': Colors.purpleAccent},
          {'name': 'Strawberry', 'emoji': '🍓', 'multiplier': 10, 'color': Colors.pinkAccent},
        ]
      },
      {
        'roundId': 2, 'gameId': 'lucky_animals', 'name': 'Lucky Animals', 'image': 'assets/game_pyramid.png',
        'themeColor': Colors.blue,
        'items': [
          {'name': 'Dog', 'emoji': '🐶', 'multiplier': 5, 'color': Colors.brown},
          {'name': 'Cat', 'emoji': '🐱', 'multiplier': 5, 'color': Colors.orange},
          {'name': 'Mouse', 'emoji': '🐭', 'multiplier': 5, 'color': Colors.grey},
          {'name': 'Hamster', 'emoji': '🐹', 'multiplier': 45, 'color': Colors.amber},
          {'name': 'Rabbit', 'emoji': '🐰', 'multiplier': 5, 'color': Colors.white},
          {'name': 'Fox', 'emoji': '🦊', 'multiplier': 25, 'color': Colors.deepOrange},
          {'name': 'Bear', 'emoji': '🐻', 'multiplier': 15, 'color': Colors.brown},
          {'name': 'Panda', 'emoji': '🐼', 'multiplier': 10, 'color': Colors.black},
        ]
      },
      {
        'roundId': 3, 'gameId': 'candy_wheel', 'name': 'Candy Wheel', 'image': 'assets/game_candy.png',
        'themeColor': Colors.pink,
        'items': [
          {'name': 'Candy', 'emoji': '🍬', 'multiplier': 5, 'color': Colors.pinkAccent},
          {'name': 'Lollipop', 'emoji': '🍭', 'multiplier': 5, 'color': Colors.purpleAccent},
          {'name': 'Chocolate', 'emoji': '🍫', 'multiplier': 5, 'color': Colors.brown},
          {'name': 'Cupcake', 'emoji': '🧁', 'multiplier': 45, 'color': Colors.amber},
          {'name': 'Donut', 'emoji': '🍩', 'multiplier': 5, 'color': Colors.pink},
          {'name': 'Cookie', 'emoji': '🍪', 'multiplier': 25, 'color': Colors.orange},
          {'name': 'Cake', 'emoji': '🍰', 'multiplier': 15, 'color': Colors.white},
          {'name': 'Pudding', 'emoji': '🍮', 'multiplier': 10, 'color': Colors.yellow},
        ]
      },
      {
        'roundId': 4, 'gameId': 'diamond_wheel', 'name': 'Diamond Wheel', 'image': 'assets/game_777.png',
        'themeColor': Colors.teal,
        'items': [
          {'name': 'Diamond', 'emoji': '💎', 'multiplier': 45, 'color': Colors.cyanAccent},
          {'name': 'Ring', 'emoji': '💍', 'multiplier': 5, 'color': Colors.amberAccent},
          {'name': 'Crown', 'emoji': '👑', 'multiplier': 15, 'color': Colors.amber},
          {'name': 'Money', 'emoji': '💰', 'multiplier': 5, 'color': Colors.greenAccent},
          {'name': 'Dollar', 'emoji': '💵', 'multiplier': 5, 'color': Colors.green},
          {'name': 'Coin', 'emoji': '🪙', 'multiplier': 25, 'color': Colors.yellow},
          {'name': 'Gem', 'emoji': '🔮', 'multiplier': 10, 'color': Colors.purpleAccent},
          {'name': 'Star', 'emoji': '🌟', 'multiplier': 5, 'color': Colors.amber},
        ]
      },
    ];

    return Container(
      color: const Color(0xFF0F0F1A),
      child: Column(
        children: [
          // টপ ২০ উইনার্স বাটন
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.amber, Colors.orange]),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10)],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.leaderboard, color: Colors.black),
                    SizedBox(width: 10),
                    Text('Top 20 Winners', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
          
          // গেমের গ্রিড (শুধু ৪টি গেম)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              children: [
                const Text('Real-Time Games', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                const SizedBox(height: 15),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.1
                  ),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    var game = games[index];
                    return GestureDetector(
                      onTap: () {
                        // গেমে ক্লিক করলে রিয়েল-টাইম ইঞ্জিন ওপেন হবে
                        Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (context) => GenericWheelGame(
                            roundId: game['roundId'],
                            gameId: game['gameId'],
                            title: game['name'],
                            items: game['items'],
                            themeColor: game['themeColor'],
                          ))
                        );
                      },
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15), 
                                image: DecorationImage(image: AssetImage(game['image']), fit: BoxFit.cover),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(game['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white), textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
