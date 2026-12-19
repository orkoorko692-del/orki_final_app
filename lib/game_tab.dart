import 'package:flutter/material.dart';
import 'generic_wheel_game.dart';
import 'fruit_master_page.dart';
import 'leaderboard_screen.dart';

class GameTab extends StatelessWidget {
  const GameTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> games = [
      {
        'roundId': 5,
        'gameId': 'fruit_master',
        'name': 'Fruit Master',
        'image': 'assets/fruif_game_icon.png',
        'themeColor': Colors.orange,
        'items': [],
      },
    ];

    return Container(
      color: Colors.black87,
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

  Widget _buildGameCard(BuildContext context, Map<String, dynamic> game) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(
              builder: (context) => game['gameId'] == 'fruit_master'
                  ? const FruitMasterPage()
                  : GenericWheelGame(
                      roundId: game['roundId'],
                      gameId: game['gameId'],
                      title: game['name'],
                      items: game['items'],
                      themeColor: game['themeColor'],
                    ),
            )
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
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
                  game['image'] as String? ?? '',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: game['themeColor'].withOpacity(0.2),
                      padding: const EdgeInsets.all(20),
                      child: Image.asset(
                        (game['items'] as List).first['image'] as String? ?? '',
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
                game['name'] as String? ?? 'Game', 
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87), 
                textAlign: TextAlign.center
              ),
            ),
          ],
        ),
      ),
    );
  }
}
