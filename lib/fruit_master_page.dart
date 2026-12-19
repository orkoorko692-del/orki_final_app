import 'package:flutter/material.dart';

class FruitMasterPage extends StatefulWidget {
  const FruitMasterPage({super.key});

  @override
  State<FruitMasterPage> createState() => _FruitMasterPageState();
}

class _FruitMasterPageState extends State<FruitMasterPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Main background
          Image.asset(
            'assets/fruit_master.png',
            fit: BoxFit.fill,
          ),

          // Wheel positioned at center-upper area (your red mark)
          Align(
            alignment: const Alignment(0.0, -0.32),
            child: FractionallySizedBox(
              widthFactor: 0.98,
              child: Image.asset(
                'assets/fruit_wheel.png',
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Toucan timer bird at the wheel center
          Align(
            alignment: const Alignment(0.0, -0.32),
            child: FractionallySizedBox(
              widthFactor: 0.28,
              child: Image.asset(
                'assets/fruit_timer_bird.png',
                fit: BoxFit.contain,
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
                  icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
