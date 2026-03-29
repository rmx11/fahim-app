// ============================================================
// Fahim App — User Service
// lib/services/user_service.dart
// ============================================================
// يدير بيانات المستخدمين في Firestore (collection: users)
//
// هيكل Firestore:
//   users/{uid}
//     - name: String
//     - photoUrl: String
//     - bio: String
//     - level: String (A1, A2, B1)
//     - isOnline: bool
//     - lastSeen: Timestamp
//     - createdAt: Timestamp
// ============================================================

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class UserService {
  static final _db = FirebaseFirestore.instance;
  static const _collection = 'users';

  /// ينشئ أو يحدّث بيانات المستخدم عند التسجيل/الدخول
  static Future<void> ensureUserExists() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = _db.collection(_collection).doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'name': user.displayName ?? 'متعلم',
        'photoUrl': user.photoURL ?? '',
        'bio': '',
        'level': 'A1',
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      // حدّث حالة الاتصال
      await docRef.update({
        'isOnline': true,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }
  }

  /// يحدّث الاسم (ما يغير اسم الغرفة — يتغير من داخل الغرفة بس)
  static Future<void> updateName(String newName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // حدّث Firebase Auth
    await user.updateDisplayName(newName);

    // حدّث Firestore
    await _db.collection(_collection).doc(user.uid).update({
      'name': newName,
    });

    // حدّث اسم المالك بالغرفة (بس الاسم، مو اسم الغرفة)
    await _db.collection('user_rooms').doc(user.uid).update({
      'ownerName': newName,
    });
  }

  /// يرفع صورة بروفايل ويحدّث البيانات
  static Future<String?> updatePhoto(ImageSource source) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (picked == null) return null;

    // رفع الصورة لـ Firebase Storage
    final file = File(picked.path);
    final ref = FirebaseStorage.instance
        .ref('profile_photos/${user.uid}.jpg');

    await ref.putFile(file);
    final url = await ref.getDownloadURL();

    // حدّث Firebase Auth
    await user.updatePhotoURL(url);

    // حدّث Firestore
    await _db.collection(_collection).doc(user.uid).update({
      'photoUrl': url,
    });

    // حدّث صورة الغرفة
    await _db.collection('user_rooms').doc(user.uid).update({
      'ownerPhotoUrl': url,
    });

    return url;
  }

  /// يحدّث النبذة
  static Future<void> updateBio(String bio) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection(_collection).doc(user.uid).update({
      'bio': bio,
    });
  }

  /// يحدّث المستوى
  static Future<void> updateLevel(String level) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection(_collection).doc(user.uid).update({
      'level': level,
    });

    await _db.collection('user_rooms').doc(user.uid).update({
      'ownerLevel': level,
    });
  }

  /// يحدّث حالة الاتصال
  static Future<void> setOnline(bool online) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db.collection(_collection).doc(user.uid).update({
      'isOnline': online,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  /// يجيب بيانات مستخدم معين
  static Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await _db.collection(_collection).doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  /// Stream لبيانات المستخدم الحالي
  static Stream<DocumentSnapshot> getCurrentUserStream() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db.collection(_collection).doc(uid).snapshots();
  }
}
