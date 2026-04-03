import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';
import 'chat_screen.dart';

class MessagesTab extends StatefulWidget {
  const MessagesTab({super.key});
  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _blue = Color(0xFF1565C0);
  static const _red = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              const SizedBox(height: 16),
              _header(t),
              const SizedBox(height: 16),
              Expanded(child: _list(t)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations t) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.chat_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.messages,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  t.connectWithLearners,
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
          _pendingCounter(t),
        ],
      ),
    );
  }

  Widget _pendingCounter(AppLocalizations t) {
    if (_uid.isEmpty) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .where('participants', arrayContains: _uid)
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (_, snap) {
        int c = 0;
        if (snap.hasData)
          c = snap.data!.docs
              .where(
                (d) =>
                    (d.data() as Map<String, dynamic>)['requestedBy'] != _uid,
              )
              .length;
        if (c == 0) return const SizedBox.shrink();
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
              Text(
                '$c ${t.request}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _yellow,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _list(AppLocalizations t) {
    if (_uid.isEmpty) return _empty(t.loginToSeeMessages, Icons.login_rounded);
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .where('participants', arrayContains: _uid)
          .orderBy('lastMessageTime', descending: true)
          .snapshots(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator(color: _green));
        if (snap.hasError)
          return _empty(t.errorLoadingMessages, Icons.error_outline_rounded);
        if (!snap.hasData || snap.data!.docs.isEmpty)
          return _empty(t.noMessagesYet, Icons.chat_bubble_outline_rounded);

        final docs = snap.data!.docs;
        final requests = docs.where((d) {
          final m = d.data() as Map<String, dynamic>;
          return m['status'] == 'pending' && m['requestedBy'] != _uid;
        }).toList();
        final myPending = docs.where((d) {
          final m = d.data() as Map<String, dynamic>;
          return m['status'] == 'pending' && m['requestedBy'] == _uid;
        }).toList();
        final accepted = docs
            .where(
              (d) => (d.data() as Map<String, dynamic>)['status'] == 'accepted',
            )
            .toList();

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            if (requests.isNotEmpty) ...[
              _sectionTitle(
                t.messageRequests,
                Icons.mail_outline_rounded,
                _yellow,
                requests.length,
              ),
              const SizedBox(height: 8),
              ...requests.map(
                (d) => _RequestCard(
                  conversation: d.data() as Map<String, dynamic>,
                  conversationId: d.id,
                  currentUserId: _uid,
                  onAccept: () => _accept(d.id, t),
                  onReject: () => _reject(d.id, t),
                  t: t,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (myPending.isNotEmpty) ...[
              _sectionTitle(
                t.waitingForReply,
                Icons.schedule_rounded,
                Colors.white38,
                myPending.length,
              ),
              const SizedBox(height: 8),
              ...myPending.map(
                (d) => _ConversationCard(
                  conversation: d.data() as Map<String, dynamic>,
                  conversationId: d.id,
                  currentUserId: _uid,
                  isPending: true,
                  onTap: () {},
                  t: t,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (accepted.isNotEmpty) ...[
              _sectionTitle(
                t.conversations,
                Icons.chat_bubble_rounded,
                _green,
                accepted.length,
              ),
              const SizedBox(height: 8),
              ...accepted.map(
                (d) => _ConversationCard(
                  conversation: d.data() as Map<String, dynamic>,
                  conversationId: d.id,
                  currentUserId: _uid,
                  isPending: false,
                  onTap: () =>
                      _openChat(d.id, d.data() as Map<String, dynamic>),
                  t: t,
                ),
              ),
            ],
            if (accepted.isEmpty && requests.isEmpty && myPending.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: _empty(
                  t.noMessagesYet,
                  Icons.chat_bubble_outline_rounded,
                ),
              ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color, int count) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _empty(String msg, IconData icon) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.15), size: 56),
        const SizedBox(height: 16),
        Text(
          msg,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    ),
  );

  void _accept(String id, AppLocalizations t) async {
    await FirebaseFirestore.instance.collection('conversations').doc(id).update(
      {'status': 'accepted'},
    );
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.requestAccepted),
          backgroundColor: _green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  void _reject(String id, AppLocalizations t) async {
    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(id)
        .delete();
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.requestRejectedMsg),
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  void _openChat(String id, Map<String, dynamic> conv) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(conversationId: id, conversation: conv),
        ),
      );
}

class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final String conversationId, currentUserId;
  final VoidCallback onAccept, onReject;
  final AppLocalizations t;
  const _RequestCard({
    required this.conversation,
    required this.conversationId,
    required this.currentUserId,
    required this.onAccept,
    required this.onReject,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final name = conversation['senderName'] as String? ?? '';
    final msg = conversation['lastMessage'] as String? ?? '';
    final color = Color(conversation['senderColor'] as int? ?? 0xFF1565C0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFFFB800).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0] : '?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFFFB800,
                              ).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              t.request,
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFFB800),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        msg,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: onReject,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFDC2626).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          t.reject,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFDC2626),
                          ),
                        ),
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
                        color: const Color(0xFF0D9B5C),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          t.approve,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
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

class _ConversationCard extends StatelessWidget {
  final Map<String, dynamic> conversation;
  final String conversationId, currentUserId;
  final bool isPending;
  final VoidCallback onTap;
  final AppLocalizations t;
  const _ConversationCard({
    required this.conversation,
    required this.conversationId,
    required this.currentUserId,
    required this.isPending,
    required this.onTap,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final String name;
    final Color color;
    if (conversation['requestedBy'] == currentUserId) {
      name = conversation['receiverName'] as String? ?? '';
      color = Color(conversation['receiverColor'] as int? ?? 0xFF1565C0);
    } else {
      name = conversation['senderName'] as String? ?? '';
      color = Color(conversation['senderColor'] as int? ?? 0xFF1565C0);
    }
    final msg = conversation['lastMessage'] as String? ?? '';
    final unread = conversation['unreadCount'] as int? ?? 0;
    final time = _timeAgo(conversation['lastMessageTime']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPending
                  ? Colors.white.withValues(alpha: 0.06)
                  : const Color(0xFF1F2937),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Center(
                  child: Text(
                    name.isNotEmpty ? name[0] : '?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: unread > 0
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        if (isPending) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isPending ? t.waitingForReplyDots : msg,
                      style: TextStyle(
                        fontSize: 13,
                        color: isPending
                            ? Colors.white.withValues(alpha: 0.25)
                            : unread > 0
                            ? Colors.white.withValues(alpha: 0.7)
                            : Colors.white.withValues(alpha: 0.4),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (unread > 0)
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0D9B5C),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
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

  String _timeAgo(dynamic ts) {
    if (ts == null || ts is! Timestamp) return '';
    final d = DateTime.now().difference(ts.toDate());
    if (d.inMinutes < 1) return t.now;
    if (d.inMinutes < 60) return '${d.inMinutes} د';
    if (d.inHours < 24) return '${d.inHours} س';
    if (d.inDays < 7) return '${d.inDays} ي';
    return '${(d.inDays / 7).floor()} أ';
  }
}
