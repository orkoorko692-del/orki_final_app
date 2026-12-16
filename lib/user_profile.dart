import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  static Future<String> getName() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('user_name') ?? 'orko';
  }

  static Future<String> getId() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('user_id') ?? '56005600';
  }

  static Future<int> getSvip() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt('user_svip') ?? 0;
  }

  static Future<void> setName(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('user_name', v);
  }

  static Future<void> setSvip(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('user_svip', v);
  }
}
