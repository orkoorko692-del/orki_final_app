import 'package:flutter/material.dart';

class CountryPickerPage extends StatelessWidget {
  final String Function(String) flagFor;
  final List<String> common;
  final List<String> all;
  const CountryPickerPage({Key? key, required this.flagFor, required this.common, required this.all}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B1FA2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Country', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _sectionHeader('Common'),
          ...common.map((c) => _countryTile(context, c)),
          _sectionHeader('All'),
          ...all.map((c) => _countryTile(context, c)),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF2F2F2),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(title, style: const TextStyle(color: Colors.black45, fontSize: 13)),
    );
  }

  Widget _countryTile(BuildContext context, String country) {
    return InkWell(
      onTap: () => Navigator.pop(context, country),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 0.5)),
        ),
        child: Row(
          children: [
            Text(flagFor(country), style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 14),
            Text(country, style: const TextStyle(color: Colors.black87, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
