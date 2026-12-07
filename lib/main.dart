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
          child: Stack(
            children: [
              // Feedback Button
              Positioned(
                top: 10,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 16, color: Colors.white),
                      SizedBox(width: 5),
                      Text('Feedback', style: TextStyle(color: Colors.white, fontSize: 14)),
                    ],
                  ),
                ),
              ),
              
              // Main Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    // Logo Placeholder (Here you can put your 3D logo image later)
                    const Text(
                      'Orki',
                      style: TextStyle(fontSize: 65, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Voice Party',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: Colors.amber),
                    ),
                    const Spacer(),
                    
                    // Google Button
                    _buildLoginButton(
                      icon: Icons.g_mobiledata,
                      text: 'Sign in with Google',
                      color: Colors.white,
                      textColor: Colors.black87,
                      glowColor: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    
                    // Phone Button
                    _buildLoginButton(
                      icon: Icons.phone_iphone,
                      text: 'Sign in with Phone',
                      color: const Color(0xFF7B2CBF),
                      textColor: Colors.white,
                      glowColor: const Color(0xFF7B2CBF),
                    ),
                    const SizedBox(height: 20),
                    
                    // Facebook Button
                    _buildLoginButton(
                      icon: Icons.facebook,
                      text: 'Sign in with Facebook',
                      color: const Color(0xFF1877F2),
                      textColor: Colors.white,
                      glowColor: const Color(0xFF1877F2),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Terms and Privacy
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.radio_button_unchecked, color: Colors.purple, size: 18),
                        const SizedBox(width: 8),
                        Text('Agree to ', style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                        Text('Terms of Service', style: TextStyle(color: Colors.purple[300], fontSize: 13, decoration: TextDecoration.underline)),
                        Text(' and ', style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                        Text('Privacy Policy', style: TextStyle(color: Colors.purple[300], fontSize: 13, decoration: TextDecoration.underline)),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton({
    required IconData icon,
    required String text,
    required Color color,
    required Color textColor,
    required Color glowColor,
  }) {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: glowColor.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Row(
          children: [
            Icon(icon, color: textColor, size: 32),
            Expanded(
              child: Center(
                child: Text(
                  text,
                  style: TextStyle(color: textColor, fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.7), size: 18),
          ],
        ),
      ),
    );
  }
}
