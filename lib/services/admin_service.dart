import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  static final _db = FirebaseFirestore.instance;

  // قائمة الأدمنز — أضف أي UID جديد هنا
  static const List<String> adminUids = [
    'uupnLsSShrNuxht12gDGrw1apkh1',
  ];

  /// هل المستخدم أدمن؟
  static bool isAdmin(String uid) {
    return adminUids.contains(uid);
  }

  /// هل المستخدم الحالي أدمن؟
  static bool get currentIsAdmin {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    return isAdmin(user.uid);
  }

  // ─── حظر من التطبيق كامل ───

  /// حظر مستخدم من التطبيق
  /// duration = null يعني حظر دائم
  static Future<void> banUser(String uid, String name, {Duration? duration}) async {
    final data = <String, dynamic>{
      'name': name,
      'bannedAt': FieldValue.serverTimestamp(),
      'bannedBy': FirebaseAuth.instance.currentUser?.uid ?? '',
    };
    if (duration != null) {
      data['banExpires'] = Timestamp.fromDate(DateTime.now().add(duration));
    } else {
      data['banExpires'] = null; // دائم
    }
    await _db.collection('banned_users').doc(uid).set(data);
  }

  /// إلغاء حظر مستخدم
  static Future<void> unbanUser(String uid) async {
    await _db.collection('banned_users').doc(uid).delete();
  }

  /// هل المستخدم محظور من التطبيق؟
  static Future<bool> isUserBanned(String uid) async {
    // الأدمن ما ينحظر أبداً
    if (isAdmin(uid)) return false;
    try {
      final doc = await _db.collection('banned_users').doc(uid).get();
      if (!doc.exists) return false;
      final expires = doc.data()?['banExpires'] as Timestamp?;
      if (expires == null) return true; // حظر دائم
      if (expires.toDate().isAfter(DateTime.now())) return true; // لسا ما انتهى
      // انتهت المدة — نحذف تلقائي
      await _db.collection('banned_users').doc(uid).delete();
      return false;
    } catch (_) {
      return false;
    }
  }

  /// مدد الحظر المتاحة
  static const Map<String, Duration?> banDurations = {
    'يوم واحد': Duration(days: 1),
    'سنة كاملة': Duration(days: 365),
    'دائم': null,
  };
}
