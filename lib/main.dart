import 'package:flutter/material.dart';

void main() {
  runApp(const OrkiApp());
}

class OrkiApp extends StatelessWidget {
  const OrkiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Orki Voice Party',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F091A),
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A1352), Color(0xFF0F091A)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                const Text(
                  'Orki',
                  style: TextStyle(fontSize: 55, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Voice Party',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.amber),
                ),
                const Spacer(),
                _buildLoginButton(
                  icon: Icons.g_mobiledata,
                  text: 'Sign in with Google',
                  color: Colors.white,
                  textColor: Colors.black87,
                ),
                const SizedBox(height: 15),
                _buildLoginButton(
                  icon: Icons.phone_android,
                  text: 'Sign in with Phone',
                  color: const Color(0xFF7B2CBF),
                  textColor: Colors.white,
                ),
                const SizedBox(height: 15),
                _buildLoginButton(
                  icon: Icons.facebook,
                  text: 'Sign in with Facebook',
                  color: const Color(0xFF1877F2),
                  textColor: Colors.white,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton({required IconData icon, required String text, required Color color, required Color textColor}) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 28),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
