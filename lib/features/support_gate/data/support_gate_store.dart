import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/config/support_links.dart';

/// يحفظ أن المستخدم أتمّ شاشة دعم الحسابات حتى لا تظهر في كل مرة.
class SupportGateStore {
  SupportGateStore._();

  static const String _key = 'support_gate_done_v1';

  static Future<bool> isDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  static Future<void> markDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  /// هل يجب عرض الشاشة الآن؟
  static Future<bool> isNeeded() async {
    if (kSupportLinks.isEmpty) return false;
    return !(await isDone());
  }
}
