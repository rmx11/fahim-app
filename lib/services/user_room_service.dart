// ============================================================
// Fahim App — User Room Service
// lib/services/user_room_service.dart
// ============================================================
// ينشئ غرفة تلقائياً لكل مستخدم عند التسجيل
// استدعيه بعد إنشاء الحساب:
//   await UserRoomService.createRoomForUser(user);
// أو تحقق وأنشئ لو ما موجودة:
//   await UserRoomService.ensureRoomExists(user);
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserRoomService {
  static final _db = FirebaseFirestore.instance;
  static const _collection = 'user_rooms';

  /// ينشئ غرفة للمستخدم — استدعيه بعد التسجيل مباشرة
  static Future<void> createRoomForUser(User user) async {
    final docRef = _db.collection(_collection).doc(user.uid);
    final doc = await docRef.get();

    // لو الغرفة موجودة ما يكررها
    if (doc.exists) return;

    final displayName = user.displayName ?? 'متعلم';
    final photoUrl = user.photoURL ?? '';

    await docRef.set({
      'id': user.uid,
      'ownerId': user.uid,
      'ownerName': displayName,
      'ownerPhotoUrl': photoUrl,
      'ownerLevel': 'A1',
      'name': 'غرفة $displayName',
      'topic': '',
      'participants': 0,
      'maxParticipants': 15,
      'isLive': false,
      'totalVisits': 0,
      'totalDurationMinutes': 0,
      'color': 0xFF0D9B5C,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // ignore: avoid_print
    print('✅ UserRoomService: تم إنشاء غرفة لـ $displayName');
  }

  /// يتحقق لو الغرفة موجودة — لو لا ينشئها
  /// + يصلّح البيانات القديمة تلقائياً
  static Future<void> ensureRoomExists() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await createRoomForUser(user);
    await _fixOldData(user);
  }

  /// يصلّح البيانات القديمة تلقائياً
  static Future<void> _fixOldData(User user) async {
    final docRef = _db.collection(_collection).doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>;
    final updates = <String, dynamic>{};
    final displayName = user.displayName ?? 'متعلم';
    final photoUrl = user.photoURL ?? '';

    // 1. شيل "ممارسة المحادثة" من الموضوع
    if (data['topic'] == 'ممارسة المحادثة') {
      updates['topic'] = '';
    }

    // 2. صلّح اسم الغرفة لو كان "غرفة متعلم" واسم المستخدم تغيّر
    if (data['name'] == 'غرفة متعلم' && displayName != 'متعلم') {
      updates['name'] = 'غرفة $displayName';
    }

    // 3. حدّث اسم المالك لو تغيّر
    if (data['ownerName'] != displayName && displayName != 'متعلم') {
      updates['ownerName'] = displayName;
    }

    // 4. أضف الحقول الناقصة
    if (!data.containsKey('ownerPhotoUrl')) {
      updates['ownerPhotoUrl'] = photoUrl;
    } else if (photoUrl.isNotEmpty && data['ownerPhotoUrl'] != photoUrl) {
      updates['ownerPhotoUrl'] = photoUrl;
    }

    if (!data.containsKey('ownerLevel')) {
      updates['ownerLevel'] = 'A1';
    }

    if (!data.containsKey('totalVisits')) {
      updates['totalVisits'] = 0;
    }

    if (!data.containsKey('totalDurationMinutes')) {
      updates['totalDurationMinutes'] = 0;
    }

    // طبّق التحديثات لو فيه شي يتغيّر
    if (updates.isNotEmpty) {
      await docRef.update(updates);
      // ignore: avoid_print
      print('🔧 UserRoomService: تم تصليح ${updates.length} حقل قديم');
    }
  }

  /// يحدّث اسم الغرفة
  static Future<void> updateRoomName(String newName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection(_collection).doc(user.uid).update({
      'name': newName,
    });
  }

  /// يحدّث موضوع الغرفة
  static Future<void> updateRoomTopic(String newTopic) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection(_collection).doc(user.uid).update({
      'topic': newTopic,
    });
  }

  /// يزيد عداد الزيارات عند دخول أي شخص
  static Future<void> incrementVisits(String roomId) async {
    await _db.collection(_collection).doc(roomId).update({
      'totalVisits': FieldValue.increment(1),
    });
  }

  /// يحدّث مدة المحادثة (بالدقائق)
  static Future<void> addDuration(String roomId, int minutes) async {
    await _db.collection(_collection).doc(roomId).update({
      'totalDurationMinutes': FieldValue.increment(minutes),
    });
  }

  /// Stream لكل غرف المتعلمين
  static Stream<QuerySnapshot> getAllUserRooms() {
    return _db.collection(_collection).snapshots();
  }
}
