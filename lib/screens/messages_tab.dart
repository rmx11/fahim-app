// ============================================================
// Fahim App — Messages Tab (الرسائل)
// lib/screens/messages_tab.dart
// ============================================================
// نظام رسائل زي Instagram:
//   - طلبات الرسائل فوق (رسالة وحدة للين القبول)
//   - المحادثات المقبولة تحت
// ============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_screen.dart';

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  static const _bg     = Color(0xFF080E1A);
  static const _card   = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green  = Color(0xFF0D9B5C);
  static const _blue   = Color(0xFF1565C0);
  static const _red    = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);

  final String _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildHeader(),
              const SizedBox(height: 16),
              Expanded(child: _buildMessagesList()),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // Header
  // ─────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.chat_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الرسائل',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('تواصل مع المتعلمين',
                    style: TextStyle(fontSize: 12, color: Colors.white54)),
              ],
            ),
          ),
          // عداد الطلبات المعلقة
          _buildPendingCounter(),
        ],
      ),
    );
  }

  Widget _buildPendingCounter() {
    if (_currentUserId.isEmpty) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .where('participants', arrayContains: _currentUserId)
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (ctx, snap) {
        // نحسب بس الطلبات اللي جاية لي (مو اللي أنا رسلتها)
        int count = 0;
        if (snap.hasData) {
          count = snap.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['requestedBy'] != _currentUserId;
          }).length;
        }
        if (count == 0) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _yellow.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _yellow.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mail_rounded, size: 14, color: _yellow),
              const SizedBox(width: 5),
              Text('$count طلب',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _yellow)),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────
  // قائمة الرسائل
  // ─────────────────────────────────────────
  Widget _buildMessagesList() {
    if (_currentUserId.isEmpty) {
      return _buildEmptyState('سجل دخولك عشان تشوف رسائلك', Icons.login_rounded);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .where('participants', arrayContains: _currentUserId)
          .orderBy('lastMessageTime', descending: true)
          .snapshots(),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _green));
        }

        if (snapshot.hasError) {
          return _buildEmptyState('خطأ في تحميل الرسائل', Icons.error_outline_rounded);
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState('لا توجد رسائل بعد\nادخل غرفة وتعرف على متعلمين!', Icons.chat_bubble_outline_rounded);
        }

        final allDocs = snapshot.data!.docs;

        // فصل الطلبات عن المحادثات المقبولة
        final requests = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['status'] == 'pending' && data['requestedBy'] != _currentUserId;
        }).toList();

        final myPendingRequests = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['status'] == 'pending' && data['requestedBy'] == _currentUserId;
        }).toList();

        final accepted = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['status'] == 'accepted';
        }).toList();

        return RefreshIndicator(
          color: _green,
          backgroundColor: _card,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              // ── طلبات الرسائل الواردة ──
              if (requests.isNotEmpty) ...[
                _buildSectionTitle('طلبات الرسائل', Icons.mail_outline_rounded, _yellow, requests.length),
                const SizedBox(height: 8),
                ...requests.map((doc) => _RequestCard(
                  conversation: doc.data() as Map<String, dynamic>,
                  conversationId: doc.id,
                  currentUserId: _currentUserId,
                  onAccept: () => _acceptRequest(doc.id),
                  onReject: () => _rejectRequest(doc.id),
                )),
                const SizedBox(height: 16),
              ],

              // ── طلبات مرسلة (في الانتظار) ──
              if (myPendingRequests.isNotEmpty) ...[
                _buildSectionTitle('في انتظار الرد', Icons.schedule_rounded, Colors.white38, myPendingRequests.length),
                const SizedBox(height: 8),
                ...myPendingRequests.map((doc) => _ConversationCard(
                  conversation: doc.data() as Map<String, dynamic>,
                  conversationId: doc.id,
                  currentUserId: _currentUserId,
                  isPending: true,
                  onTap: () {},
                )),
                const SizedBox(height: 16),
              ],

              // ── المحادثات المقبولة ──
              if (accepted.isNotEmpty) ...[
                _buildSectionTitle('المحادثات', Icons.chat_bubble_rounded, _green, accepted.length),
                const SizedBox(height: 8),
                ...accepted.map((doc) => _ConversationCard(
                  conversation: doc.data() as Map<String, dynamic>,
                  conversationId: doc.id,
                  currentUserId: _currentUserId,
                  isPending: false,
                  onTap: () => _openChat(doc.id, doc.data() as Map<String, dynamic>),
                )),
              ],

              // لو ما فيه محادثات مقبولة
              if (accepted.isEmpty && requests.isEmpty && myPendingRequests.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: _buildEmptyState('لا توجد رسائل بعد\nادخل غرفة وتعرف على متعلمين!', Icons.chat_bubble_outline_rounded),
                ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────
  // عنوان القسم
  // ─────────────────────────────────────────
  Widget _buildSectionTitle(String title, IconData icon, Color color, int count) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Text(title,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text('$count',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // حالة فارغة
  // ─────────────────────────────────────────
  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.15), size: 56),
          const SizedBox(height: 16),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.35), fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // قبول / رفض الطلب
  // ─────────────────────────────────────────
  void _acceptRequest(String conversationId) async {
    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(conversationId)
        .update({'status': 'accepted'});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تم قبول الطلب ✓'),
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  void _rejectRequest(String conversationId) async {
    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(conversationId)
        .delete();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تم رفض الطلب'),
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  // ─────────────────────────────────────────
  // فتح المحادثة
  // ─────────────────────────────────────────
  void _openChat(String conversationId, Map<String, dynamic> conversation) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatScreen(
        conversationId: conversationId,
        conversation: conversation,
      ),
    ));
  }
}

// ─────────────────────────────────────────
// بطاقة طلب الرسالة
// ─────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final String conversationId;
  final String currentUserId;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _RequestCard({
    required this.conversation,
    required this.conversationId,
    required this.currentUserId,
    required this.onAccept,
    required this.onReject,
  });

  static const _card   = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green  = Color(0xFF0D9B5C);
  static const _red    = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);

  @override
  Widget build(BuildContext context) {
    final senderName = conversation['senderName'] as String? ?? 'مستخدم';
    final lastMessage = conversation['lastMessage'] as String? ?? '';
    final senderColor = Color(conversation['senderColor'] as int? ?? 0xFF1565C0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _yellow.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // صورة المرسل
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(
                    color: senderColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: senderColor.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      senderName.isNotEmpty ? senderName[0] : '?',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: senderColor),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // الاسم + الرسالة
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(senderName,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _yellow.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('طلب',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _yellow)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(lastMessage,
                          style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // أزرار القبول والرفض
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onReject,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _red.withValues(alpha: 0.2)),
                      ),
                      child: const Center(
                        child: Text('رفض',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _red)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: onAccept,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _green,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text('قبول',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// بطاقة المحادثة
// ─────────────────────────────────────────
class _ConversationCard extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final String conversationId;
  final String currentUserId;
  final bool isPending;
  final VoidCallback onTap;

  const _ConversationCard({
    required this.conversation,
    required this.conversationId,
    required this.currentUserId,
    required this.isPending,
    required this.onTap,
  });

  static const _card   = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green  = Color(0xFF0D9B5C);

  @override
  Widget build(BuildContext context) {
    // تحديد اسم الطرف الآخر
    final String otherName;
    final Color otherColor;

    if (conversation['requestedBy'] == currentUserId) {
      otherName = conversation['receiverName'] as String? ?? 'مستخدم';
      otherColor = Color(conversation['receiverColor'] as int? ?? 0xFF1565C0);
    } else {
      otherName = conversation['senderName'] as String? ?? 'مستخدم';
      otherColor = Color(conversation['senderColor'] as int? ?? 0xFF1565C0);
    }

    final lastMessage = conversation['lastMessage'] as String? ?? '';
    final unreadCount = conversation['unreadCount'] as int? ?? 0;
    final timeAgo = _getTimeAgo(conversation['lastMessageTime']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isPending ? Colors.white.withValues(alpha: 0.06) : _border),
          ),
          child: Row(
            children: [
              // صورة الطرف الآخر
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: otherColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: otherColor.withValues(alpha: 0.3)),
                ),
                child: Center(
                  child: Text(
                    otherName.isNotEmpty ? otherName[0] : '?',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: otherColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // الاسم + آخر رسالة
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(otherName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: unreadCount > 0 ? FontWeight.w800 : FontWeight.w600,
                              color: Colors.white,
                            )),
                        if (isPending) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.schedule_rounded, size: 13,
                              color: Colors.white.withValues(alpha: 0.3)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isPending ? 'في انتظار الرد...' : lastMessage,
                      style: TextStyle(
                        fontSize: 13,
                        color: isPending
                            ? Colors.white.withValues(alpha: 0.25)
                            : unreadCount > 0
                            ? Colors.white.withValues(alpha: 0.7)
                            : Colors.white.withValues(alpha: 0.4),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // الوقت + عدد الغير مقروءة
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(timeAgo,
                      style: TextStyle(fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.25))),
                  const SizedBox(height: 6),
                  if (unreadCount > 0)
                    Container(
                      width: 22, height: 22,
                      decoration: const BoxDecoration(
                        color: _green,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text('$unreadCount',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) return '';
    final diff = DateTime.now().difference(timestamp.toDate());
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return '${diff.inMinutes} د';
    if (diff.inHours < 24) return '${diff.inHours} س';
    if (diff.inDays < 7) return '${diff.inDays} ي';
    return '${(diff.inDays / 7).floor()} أ';
  }
}
