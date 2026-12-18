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
      backgroundColor: const Color(0xFF1A0F2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Fruit Master', style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Color(0xFFFFD700)),
      ),
      body: const Center(
        child: Text(
          'Fruit Master - Coming Soon',
          style: TextStyle(color: Colors.white70, fontSize: 18),
        ),
      ),
    );
  }
}
