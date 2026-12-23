import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'local_service.dart'; // আপনার লগইন বা শুরু করার স্ক্রিন

Future<void> _seedDemoUser() async {
  try {
    if (await LocalService.getData('user_id') == null) {
      await LocalService.saveData('user_id', '00000000-0000-0000-0000-000000000001');
      await LocalService.saveData('user_name', 'Demo User');
      await LocalService.saveData('user_email', 'demo@orki.app');
    }
  } catch (e) {
    print('Seed error: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
  await _seedDemoUser();
  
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
      home: const AuthScreen(), // অ্যাপ ওপেন হলেই লগইন পেজ আসবে
    );
  }
}
