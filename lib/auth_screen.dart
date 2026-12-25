import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_service.dart';
import 'main_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  VideoPlayerController? _bgVideoController;

  @override
  void initState() {
    super.initState();
    _initBgVideo();
  }

  @override
  void dispose() {
    _bgVideoController?.dispose();
    super.dispose();
  }

  Future<void> _initBgVideo() async {
    try {
      final ctrl = VideoPlayerController.asset('assets/login_bg.mp4');
      await ctrl.initialize();
      await ctrl.setLooping(true);
      await ctrl.setVolume(0.0);
      await ctrl.play();
      if (mounted) {
        setState(() => _bgVideoController = ctrl);
      }
    } catch (e) {
      debugPrint('auth bg video error: $e');
    }
  }

  // সব বাটনের জন্য একই লজিক — আগের মতোই
  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final googleSignIn = GoogleSignIn(
        serverClientId: '689373936980-fgi20640t23kd37sg8scnv49cmt5din4.apps.googleusercontent.com',
      );
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;
      if (idToken == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Google idToken not found')),
          );
        }
        return;
      }
      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        await LocalService.saveData('user_id', userId);
      }
      if (context.mounted) {
        _enterApp(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google Sign-In failed: $e')),
        );
      }
    }
  }

  void _enterApp(BuildContext context) {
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
          // ভিডিও ব্যাকগ্রাউন্ড (লুপ, মিউট) + ফলব্যাক PNG
          if (_bgVideoController != null &&
              _bgVideoController!.value.isInitialized)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _bgVideoController!.value.size.width,
                height: _bgVideoController!.value.size.height,
                child: VideoPlayer(_bgVideoController!),
              ),
            )
          else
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

              Widget tapArea({required double top, required double height, VoidCallback? onTap}) {
                return Positioned(
                  left: w * 0.10,
                  right: w * 0.10,
                  top: h * top,
                  height: h * height,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap ?? () => _enterApp(context),
                  ),
                );
              }

              return Stack(
                children: [
                  // Google বাটন (ছবিতে প্রায় ৬৫% থেকে ৭২% উচ্চতায়)
                  tapArea(top: 0.655, height: 0.075, onTap: () => _signInWithGoogle(context)),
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
