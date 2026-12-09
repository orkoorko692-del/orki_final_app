import 'package:flutter/material.dart';
import 'generic_wheel_game.dart';
import 'leaderboard_screen.dart';

class GameTab extends StatelessWidget {
  const GameTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> games = [
      {
        'roundId': 1, 'gameId': 'fruity_wheel', 'name': 'Fruity Wheel', 
        'image': 'assets/icon_fruity.png',
        'themeColor': Colors.purple,
        'items': [
          {'name': 'Orange', 'image': 'assets/fruit_orange.png', 'multiplier': 5, 'color': Colors.orange},
          {'name': 'Kiwi', 'image': 'assets/fruit_kiwi.png', 'multiplier': 5, 'color': Colors.lightGreen},
          {'name': 'Tomato', 'image': 'assets/fruit_tomato.png', 'multiplier': 5, 'color': Colors.redAccent},
          {'name': 'Avocado', 'image': 'assets/fruit_avocado.png', 'multiplier': 45, 'color': Colors.green},
          {'name': 'Watermelon', 'image': 'assets/fruit_watermelon.png', 'multiplier': 5, 'color': Colors.greenAccent},
          {'name': 'Lemon', 'image': 'assets/fruit_lemon.png', 'multiplier': 25, 'color': Colors.yellow},
          {'name': 'Dates', 'image': 'assets/fruit_dates.png', 'multiplier': 15, 'color': Colors.brown},
          {'name': 'Pomegranate', 'image': 'assets/fruit_pomegranate.png', 'multiplier': 10, 'color': Colors.red},
        ]
      },
      {
        'roundId': 2, 'gameId': 'lucky_animals', 'name': 'Lucky Animals', 'image': 'assets/icon_animals.png',
        'themeColor': Colors.blue,
        'items': [
          {'name': 'Dog', 'image': 'assets/animal_dog.png', 'multiplier': 5, 'color': Colors.brown},
          {'name': 'Cat', 'image': 'assets/animal_cat.png', 'multiplier': 5, 'color': Colors.orange},
          {'name': 'Mouse', 'image': 'assets/animal_mouse.png', 'multiplier': 5, 'color': Colors.grey},
          {'name': 'Hamster', 'image': 'assets/animal_hamster.png', 'multiplier': 45, 'color': Colors.amber},
          {'name': 'Rabbit', 'image': 'assets/animal_rabbit.png', 'multiplier': 5, 'color': Colors.white},
          {'name': 'Fox', 'image': 'assets/animal_fox.png', 'multiplier': 25, 'color': Colors.deepOrange},
          {'name': 'Bear', 'image': 'assets/animal_bear.png', 'multiplier': 15, 'color': Colors.brown},
          {'name': 'Panda', 'image': 'assets/animal_panda.png', 'multiplier': 10, 'color': Colors.black},
        ]
      },
      {
        'roundId': 3, 'gameId': 'candy_wheel', 'name': 'Candy Wheel', 'image': 'assets/icon_candy.png',
        'themeColor': Colors.pink,
        'items': [
          {'name': 'Candy', 'image': 'assets/candy_candy.png', 'multiplier': 5, 'color': Colors.pinkAccent},
          {'name': 'Lollipop', 'image': 'assets/candy_lollipop.png', 'multiplier': 5, 'color': Colors.purpleAccent},
          {'name': 'Chocolate', 'image': 'assets/candy_chocolate.png', 'multiplier': 5, 'color': Colors.brown},
          {'name': 'Cupcake', 'image': 'assets/candy_cupcake.png', 'multiplier': 45, 'color': Colors.amber},
          {'name': 'Donut', 'image': 'assets/candy_donut.png', 'multiplier': 5, 'color': Colors.pink},
          {'name': 'Cookie', 'image': 'assets/candy_cookie.png', 'multiplier': 25, 'color': Colors.orange},
          {'name': 'Cake', 'image': 'assets/candy_cake.png', 'multiplier': 15, 'color': Colors.white},
          {'name': 'Pudding', 'image': 'assets/candy_pudding.png', 'multiplier': 10, 'color': Colors.yellow},
        ]
      },
      {
        'roundId': 4, 'gameId': 'diamond_wheel', 'name': 'Diamond Wheel', 'image': 'assets/icon_diamond.png',
        'themeColor': Colors.teal,
        'items': [
          {'name': 'Ring', 'image': 'assets/diamond_ring.png', 'multiplier': 5, 'color': Colors.amberAccent},
          {'name': 'Money', 'image': 'assets/diamond_money.png', 'multiplier': 5, 'color': Colors.greenAccent},
          {'name': 'Dollar', 'image': 'assets/diamond_dollar.png', 'multiplier': 5, 'color': Colors.green},
          {'name': 'Diamond', 'image': 'assets/diamond_diamond.png', 'multiplier': 45, 'color': Colors.cyanAccent},
          {'name': 'Star', 'image': 'assets/diamond_star.png', 'multiplier': 5, 'color': Colors.amber},
          {'name': 'Coin', 'image': 'assets/diamond_coin.png', 'multiplier': 25, 'color': Colors.yellow},
          {'name': 'Crown', 'image': 'assets/diamond_crown.png', 'multiplier': 15, 'color': Colors.amber},
          {'name': 'Gem', 'image': 'assets/diamond_gem.png', 'multiplier': 10, 'color': Colors.purpleAccent},
        ]
      },
    ];

    return Container(
      color: const Color(0xFF0F0F1A),
      child: Column(
        children: [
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
                    crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.0
                  ),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    var game = games[index];
                    return _buildGameCard(context, game);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // নতুন উন্নত গেম কার্ড ডিজাইন
  Widget _buildGameCard(BuildContext context, Map<String, dynamic> game) {
    return GestureDetector(
      onTap: () {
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
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2D),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: game['themeColor'].withOpacity(0.5), width: 2),
          boxShadow: [BoxShadow(color: game['themeColor'].withOpacity(0.2), blurRadius: 10, spreadRadius: 1)],
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: Image.asset(
                  game['image'],
                  width: double.infinity,
                  fit: BoxFit.cover,
                  // যদি কভার ছবি না পাওয়া যায়, তবে ভেতরের প্রথম ছবিটা বড় করে দেখাবে
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: game['themeColor'].withOpacity(0.2),
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(
                        game['items'][0]['image'],
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => Icon(Icons.games, size: 60, color: game['themeColor']),
                      ),
                    );
                  },
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: game['themeColor'].withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
              ),
              child: Text(
                game['name'], 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white), 
                textAlign: TextAlign.center
              ),
            ),
          ],
        ),
      ),
    );
  }
}
