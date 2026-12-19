import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  // Demo mode flag — set to false before going online
  static const bool isDemoMode = true;

  static Future<String> getName() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('user_name') ?? 'অর্ক';
  }

  static Future<String> getId() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('user_id') ?? '99999999';
  }

  static Future<int> getSvip() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt('user_svip') ?? 10;
  }

  static Future<int> getBalance() async {
    final p = await SharedPreferences.getInstance();
    return p.getInt('user_balance') ?? 999999999999;
  }

  static Future<void> setName(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('user_name', v);
  }

  static Future<void> setId(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('user_id', v);
  }

  static Future<void> setSvip(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('user_svip', v);
  }

  static Future<void> setBalance(int v) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('user_balance', v);
  }

  /// Seeds demo account values once (only if isDemoMode is true)
  static Future<void> seedDemoAccount() async {
    if (!isDemoMode) return;
    final p = await SharedPreferences.getInstance();
    if (p.getString('user_name') == null) {
      await p.setString('user_name', 'অর্ক');
    }
    if (p.getString('user_id') == null) {
      await p.setString('user_id', '99999999');
    }
    if (!p.containsKey('user_svip')) {
      await p.setInt('user_svip', 10);
    }
    if (!p.containsKey('user_balance')) {
      await p.setInt('user_balance', 999999999999);
    }
  }
}
