import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_service.dart';

class RoomPermissionService {
  static final _db = FirebaseFirestore.instance;

  static bool isHost(String roomOwnerId, String userId) {
    return roomOwnerId.isNotEmpty && roomOwnerId == userId;
  }

  // ─── المشرفين ───
  static CollectionReference _moderatorsRef(String roomId) =>
      _db.collection('user_rooms').doc(roomId).collection('moderators');

  static Future<bool> isModerator(String roomId, String userId) async {
    final doc = await _moderatorsRef(roomId).doc(userId).get();
    return doc.exists;
  }

  static Stream<QuerySnapshot> moderatorsStream(String roomId) =>
      _moderatorsRef(roomId).snapshots();

  static Future<void> addModerator(String roomId, String userId, String userName) async {
    await _moderatorsRef(roomId).doc(userId).set({'name': userName, 'addedAt': FieldValue.serverTimestamp()});
  }

  static Future<void> removeModerator(String roomId, String userId) async {
    await _moderatorsRef(roomId).doc(userId).delete();
  }

  // ─── طلبات المايك ───
  static CollectionReference _micRequestsRef(String roomId) =>
      _db.collection('user_rooms').doc(roomId).collection('mic_requests');

  static Future<void> requestMic(String roomId, String userId, String userName, String photoUrl) async {
    await _micRequestsRef(roomId).doc(userId).set({'name': userName, 'photoUrl': photoUrl, 'requestedAt': FieldValue.serverTimestamp()});
  }

  static Future<void> cancelMicRequest(String roomId, String userId) async {
    await _micRequestsRef(roomId).doc(userId).delete();
  }

  static Stream<QuerySnapshot> micRequestsStream(String roomId) =>
      _micRequestsRef(roomId).orderBy('requestedAt').snapshots();

  static Future<bool> hasMicRequest(String roomId, String userId) async {
    final doc = await _micRequestsRef(roomId).doc(userId).get();
    return doc.exists;
  }

  // ─── المتحدثين المسموح لهم ───
  static CollectionReference _approvedSpeakersRef(String roomId) =>
      _db.collection('user_rooms').doc(roomId).collection('approved_speakers');

  static Future<void> approveSpeaker(String roomId, String userId, String userName) async {
    await _approvedSpeakersRef(roomId).doc(userId).set({'name': userName, 'approvedAt': FieldValue.serverTimestamp()});
    await _micRequestsRef(roomId).doc(userId).delete();
  }

  static Future<void> rejectSpeaker(String roomId, String userId) async {
    await _micRequestsRef(roomId).doc(userId).delete();
  }

  static Future<void> removeSpeaker(String roomId, String userId) async {
    await _approvedSpeakersRef(roomId).doc(userId).delete();
  }

  static Future<bool> isApprovedSpeaker(String roomId, String userId) async {
    final doc = await _approvedSpeakersRef(roomId).doc(userId).get();
    return doc.exists;
  }

  static Stream<QuerySnapshot> approvedSpeakersStream(String roomId) =>
      _approvedSpeakersRef(roomId).snapshots();

  // ─── ميوت الروم (المشرف/الهوست يسكّت شخص) ───
  static CollectionReference _mutedUsersRef(String roomId) =>
      _db.collection('user_rooms').doc(roomId).collection('muted_users');

  static Future<void> muteUser(String roomId, String userId, String userName) async {
    await _mutedUsersRef(roomId).doc(userId).set({'name': userName, 'mutedAt': FieldValue.serverTimestamp()});
  }

  static Future<void> unmuteUser(String roomId, String userId) async {
    await _mutedUsersRef(roomId).doc(userId).delete();
  }

  static Future<bool> isUserMuted(String roomId, String userId) async {
    final doc = await _mutedUsersRef(roomId).doc(userId).get();
    return doc.exists;
  }

  static Stream<QuerySnapshot> mutedUsersStream(String roomId) =>
      _mutedUsersRef(roomId).snapshots();

  // ─── الطرد من الغرفة (مع مدة) ───
  static CollectionReference _kickedUsersRef(String roomId) =>
      _db.collection('user_rooms').doc(roomId).collection('kicked_users');

  /// طرد مستخدم من الغرفة
  /// duration = null يعني طرد دائم
  static Future<void> kickUser(String roomId, String userId, String userName, {Duration? duration}) async {
    final data = <String, dynamic>{
      'name': userName,
      'kickedAt': FieldValue.serverTimestamp(),
    };
    if (duration != null) {
      data['kickExpires'] = Timestamp.fromDate(DateTime.now().add(duration));
    } else {
      data['kickExpires'] = null; // دائم
    }
    await _kickedUsersRef(roomId).doc(userId).set(data);
    // احذفه من المتحدثين والطلبات
    await _approvedSpeakersRef(roomId).doc(userId).delete();
    await _micRequestsRef(roomId).doc(userId).delete();
  }

  /// هل المستخدم مطرود من الغرفة؟
  static Future<bool> isKicked(String roomId, String userId) async {
    // الأدمن ما ينطرد أبداً
    if (AdminService.isAdmin(userId)) return false;
    try {
      final doc = await _kickedUsersRef(roomId).doc(userId).get();
      if (!doc.exists) return false;
      final expires = (doc.data() as Map<String, dynamic>?)?['kickExpires'] as Timestamp?;
      if (expires == null) return true; // طرد دائم
      if (expires.toDate().isAfter(DateTime.now())) return true; // لسا ما انتهى
      // انتهت المدة — نحذف تلقائي
      await _kickedUsersRef(roomId).doc(userId).delete();
      return false;
    } catch (_) {
      return false;
    }
  }

  // ─── الحظر الشخصي ───
  static Future<void> blockUser(String myUid, String blockedUid) async {
    await _db.collection('users').doc(myUid).collection('blocked_users').doc(blockedUid).set({
      'blockedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> unblockUser(String myUid, String blockedUid) async {
    await _db.collection('users').doc(myUid).collection('blocked_users').doc(blockedUid).delete();
  }

  static Future<bool> isBlocked(String myUid, String blockedUid) async {
    final doc = await _db.collection('users').doc(myUid).collection('blocked_users').doc(blockedUid).get();
    return doc.exists;
  }

  // ─── صلاحيات ───
  static Future<bool> canSpeak(String roomId, String roomOwnerId, String userId) async {
    if (isHost(roomOwnerId, userId)) return true;
    if (AdminService.isAdmin(userId)) return true;
    if (await isModerator(roomId, userId)) return true;
    if (await isApprovedSpeaker(roomId, userId)) return true;
    return false;
  }

  static Future<bool> canManageRequests(String roomId, String roomOwnerId, String userId) async {
    if (isHost(roomOwnerId, userId)) return true;
    if (AdminService.isAdmin(userId)) return true;
    if (await isModerator(roomId, userId)) return true;
    return false;
  }

  // ─── تنظيف ───
  static Future<void> clearRoom(String roomId) async {
    final batch = _db.batch();
    final requests = await _micRequestsRef(roomId).get();
    for (final doc in requests.docs) batch.delete(doc.reference);
    final speakers = await _approvedSpeakersRef(roomId).get();
    for (final doc in speakers.docs) batch.delete(doc.reference);
    final muted = await _mutedUsersRef(roomId).get();
    for (final doc in muted.docs) batch.delete(doc.reference);
    final kicked = await _kickedUsersRef(roomId).get();
    for (final doc in kicked.docs) batch.delete(doc.reference);
    await batch.commit();
  }
}
