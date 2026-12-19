import 'package:flutter/material.dart';
import 'main_screen.dart';
import 'user_profile.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({Key? key}) : super(key: key);

  // সব বাটনের জন্য একই লজিক — আগের মতোই
  void _enterApp(BuildContext context) async {
    await UserProfile.seedDemoAccount();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // পুরো স্ক্রিন জুড়ে নতুন ছবি
          Image.asset(
            'assets/orki_login.png',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          // ছবির বাটনগুলোর ওপর transparent ট্যাপ এরিয়া
          // (ছবির অনুপাত অনুযায়ী শতাংশে বসানো — সব স্ক্রিনে মিলবে)
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;

              Widget tapArea({required double top, required double height}) {
                return Positioned(
                  left: w * 0.10,
                  right: w * 0.10,
                  top: h * top,
                  height: h * height,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _enterApp(context),
                  ),
                );
              }

              return Stack(
                children: [
                  // Google বাটন (ছবিতে প্রায় ৬৫% থেকে ৭২% উচ্চতায়)
                  tapArea(top: 0.655, height: 0.075),
                  // Phone বাটন (প্রায় ৭৩% থেকে ৮০%)
                  tapArea(top: 0.735, height: 0.075),
                  // Facebook বাটন (প্রায় ৮১% থেকে ৮৮%)
                  tapArea(top: 0.815, height: 0.075),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
