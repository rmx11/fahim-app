// ============================================================
// Fahim App — Message Service
// lib/services/message_service.dart
// ============================================================
// يدير الرسائل وطلبات الرسائل
//
// هيكل Firestore:
//   conversations/{conversationId}
//     - participants: [uid1, uid2]
//     - status: 'pending' | 'accepted'
//     - requestedBy: uid
//     - senderName: String
//     - senderColor: int
//     - receiverName: String
//     - receiverColor: int
//     - lastMessage: String
//     - lastMessageTime: Timestamp
//     - unreadCount: int
//     - createdAt: Timestamp
//
//   conversations/{conversationId}/messages/{messageId}
//     - senderId: uid
//     - text: String
//     - type: 'text' | 'voice' | 'image' | 'sticker'
//     - timestamp: Timestamp
//     - isRead: bool
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MessageService {
  static final _db = FirebaseFirestore.instance;
  static const _collection = 'conversations';

  /// يرسل طلب رسالة لمستخدم آخر
  /// يرجع conversationId لو نجح، أو null لو فشل
  static Future<String?> sendMessageRequest({
    required String receiverId,
    required String receiverName,
    required int receiverColor,
    required String messageText,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    // تحقق لو فيه محادثة موجودة بينهم
    final existing = await _findExistingConversation(user.uid, receiverId);
    if (existing != null) return existing;

    // أنشئ محادثة جديدة
    final conversationId = '${user.uid}_$receiverId';
    final senderName = user.displayName ?? 'متعلم';

    await _db.collection(_collection).doc(conversationId).set({
      'participants': [user.uid, receiverId],
      'status': 'pending',
      'requestedBy': user.uid,
      'senderName': senderName,
      'senderColor': 0xFF0D9B5C,
      'receiverName': receiverName,
      'receiverColor': receiverColor,
      'lastMessage': messageText,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCount': 1,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // أضف الرسالة الأولى
    await _db
        .collection(_collection)
        .doc(conversationId)
        .collection('messages')
        .add({
      'senderId': user.uid,
      'text': messageText,
      'type': 'text',
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    return conversationId;
  }

  /// يرسل رسالة في محادثة مقبولة
  static Future<void> sendMessage({
    required String conversationId,
    required String text,
    String type = 'text',
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // أضف الرسالة
    await _db
        .collection(_collection)
        .doc(conversationId)
        .collection('messages')
        .add({
      'senderId': user.uid,
      'text': text,
      'type': type,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    // حدّث آخر رسالة
    await _db.collection(_collection).doc(conversationId).update({
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCount': FieldValue.increment(1),
    });
  }

  /// يقبل طلب الرسالة
  static Future<void> acceptRequest(String conversationId) async {
    await _db.collection(_collection).doc(conversationId).update({
      'status': 'accepted',
    });
  }

  /// يرفض طلب الرسالة (يحذف المحادثة)
  static Future<void> rejectRequest(String conversationId) async {
    // احذف الرسائل أولاً
    final messages = await _db
        .collection(_collection)
        .doc(conversationId)
        .collection('messages')
        .get();

    for (final msg in messages.docs) {
      await msg.reference.delete();
    }

    // احذف المحادثة
    await _db.collection(_collection).doc(conversationId).delete();
  }

  /// يصفّر عداد الغير مقروءة
  static Future<void> markAsRead(String conversationId) async {
    await _db.collection(_collection).doc(conversationId).update({
      'unreadCount': 0,
    });
  }

  /// يبحث عن محادثة موجودة بين مستخدمين
  static Future<String?> _findExistingConversation(String uid1, String uid2) async {
    // تحقق بالترتيبين
    final id1 = '${uid1}_$uid2';
    final id2 = '${uid2}_$uid1';

    final doc1 = await _db.collection(_collection).doc(id1).get();
    if (doc1.exists) return id1;

    final doc2 = await _db.collection(_collection).doc(id2).get();
    if (doc2.exists) return id2;

    return null;
  }

  /// Stream لرسائل محادثة معينة
  static Stream<QuerySnapshot> getMessages(String conversationId) {
    return _db
        .collection(_collection)
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  /// Stream لكل محادثات المستخدم الحالي
  static Stream<QuerySnapshot> getMyConversations() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection(_collection)
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageTime', descending: true)
        .snapshots();
  }
}
