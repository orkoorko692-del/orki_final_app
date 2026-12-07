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
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.6),
                    Colors.black.withOpacity(0.95),
                  ],
                  stops: const [0.5, 0.7, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 50,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1B4B).withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.deepPurpleAccent, width: 1),
              ),
              child: const Row(
                children: [
                  Icon(Icons.chat_bubble_outline, size: 16, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Feedback', style: TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                    color: const Color(0xFF6A0DAD),
                    textColor: Colors.white,
                  ),
                  const SizedBox(height: 15),
                  _buildLoginButton(
                    icon: Icons.facebook,
                    text: 'Sign in with Facebook',
                    color: const Color(0xFF0078FF),
                    textColor: Colors.white,
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.purpleAccent,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.people, size: 12, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      Container(width: 30, height: 1, color: Colors.purpleAccent),
                      const SizedBox(width: 10),
                      const Icon(Icons.radio_button_unchecked, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text('Agree to ', style: TextStyle(color: Colors.grey[300], fontSize: 12)),
                      Text('Terms of Service', style: TextStyle(color: Colors.purpleAccent, fontSize: 12)),
                      Text(' and ', style: TextStyle(color: Colors.grey[300], fontSize: 12)),
                      Text('Privacy Policy', style: TextStyle(color: Colors.purpleAccent, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton({
    required IconData icon,
    required String text,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Row(
          children: [
            Icon(icon, color: textColor, size: 30),
            Expanded(
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.7), size: 16),
          ],
        ),
      ),
    );
  }
}
