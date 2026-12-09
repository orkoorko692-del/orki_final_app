import 'package:flutter/material.dart';
import 'main_screen.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({Key? key}) : super(key: key);

  // সরাসরি ভেতরে ঢোকার ফাংশন
  void _enterApp(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.black,
          image: DecorationImage(
            image: AssetImage('assets/login_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildButton(
                text: 'Sign in with Google',
                icon: Icons.g_mobiledata,
                bgColor: Colors.white,
                textColor: Colors.black,
                iconColor: Colors.black,
                onTap: () => _enterApp(context),
              ),
              const SizedBox(height: 15),
              _buildButton(
                text: 'Sign in with Phone',
                icon: Icons.phone_iphone,
                bgColor: const Color(0xFF8A2BE2),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => _enterApp(context),
              ),
              const SizedBox(height: 15),
              _buildButton(
                text: 'Sign in with Facebook',
                icon: Icons.facebook,
                bgColor: const Color(0xFF1877F2),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => _enterApp(context),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              const SizedBox(width: 20),
              Icon(icon, color: iconColor, size: 28),
              Expanded(
                child: Center(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: textColor, size: 16),
              const SizedBox(width: 20),
            ],
          ),
        ),
      ),
    );
  }
}
