import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'auth_screen.dart';
import 'main_screen.dart';
import 'local_service.dart'; // আপনার লগইন বা শুরু করার স্ক্রিন

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lk.LiveKitClient.initialize();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      statusBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  
  // সুপাবেস কানেকশন
  await Supabase.initialize(
    url: 'https://prvldlldkemnzsucxfoj.supabase.co',
    anonKey: 'sb_publishable_eJzjYT9JvZwBpvyIt3VcWg_HOpAYbNW', // এখানে আপনার পাবলিশেবল কী বসানো আছে
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orki App',
      debugShowCheckedModeBanner: false,
      // পুরো অ্যাপের লাইট মোড এখানে সেট করা হলো
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF5F5F5), // হালকা ধূসর ব্যাকগ্রাউন্ড
        primaryColor: Colors.amber,
        appBarTheme: const AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle(
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarDividerColor: Colors.transparent,
            statusBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.dark,
            statusBarIconBrightness: Brightness.dark,
          ),
        ), // আপনার প্রিমিয়াম কালার
      ),
      home: FutureBuilder<String?>(
        future: LocalService.getData('user_id'),
        builder: (context, snapshot) {
          // Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFF0A0A1A),
              body: Center(
                child: CircularProgressIndicator(color: Colors.purpleAccent),
              ),
            );
          }
          // user_id আছে → সরাসরি MainScreen
          if (snapshot.hasData && snapshot.data != null && snapshot.data!.isNotEmpty) {
            return const MainScreen();
          }
          // user_id নেই → AuthScreen (Login পেজ)
          return const AuthScreen();
        },
      ),
    );
  }
}
