import 'package:flutter/material.dart';
import 'web_game_screen.dart';

class GameTab extends StatelessWidget {
  const GameTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text('Ludo & Social', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 10),
          _buildGrid(context, [
            {'name': 'Ludo', 'image': 'assets/game_ludo.png', 'path': ''},
            {'name': 'Greedy', 'image': 'assets/game_greedy.png', 'path': ''},
          ]),
          const SizedBox(height: 20),
          const Text('Lucky Slots', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 10),
          _buildGrid(context, [
            {'name': 'Lucky Slot', 'image': 'assets/game_lucky.png', 'path': 'assets/game/slot/index.html'},
            {'name': 'Lucky Fruits', 'image': 'assets/game_fruits.png', 'path': 'assets/game/fruit/index.html'},
            {'name': 'Pyramid', 'image': 'assets/game_pyramid.png', 'path': 'assets/game/pyramid/index.html'},
            {'name': 'Triple 7', 'image': 'assets/game_777.png', 'path': 'assets/game/triple7/index.html'},
            {'name': 'Candy', 'image': 'assets/game_candy.png', 'path': 'assets/game/candy/index.html'},
            {'name': 'Foodie', 'image': 'assets/game_foodie.png', 'path': 'assets/game/foodie/index.html'},
          ]),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<Map<String, String>> games) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 0.8),
      itemCount: games.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            if (games[index]['path'] != '') {
              Navigator.push(context, MaterialPageRoute(builder: (context) => WebGameScreen(title: games[index]['name']!, gamePath: games[index]['path']!)));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${games[index]["name"]} গেমটি খুব শীঘ্রই আসছে!')));
            }
          },
          child: Column(
            children: [
              Expanded(child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), image: DecorationImage(image: AssetImage(games[index]['image']!), fit: BoxFit.cover)))),
              const SizedBox(height: 5),
              Text(games[index]['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black), textAlign: TextAlign.center),
            ],
          ),
        );
      },
    );
  }
}
