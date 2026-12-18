import 'package:flutter/material.dart';

class FruitMasterPage extends StatelessWidget {
  const FruitMasterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0F2E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/fruit_master.png',
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.fill,
            errorBuilder: (c, e, s) => const Center(
              child: Text(
                'IMAGE LOAD FAILED',
                style: TextStyle(color: Colors.red, fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.topLeft,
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
