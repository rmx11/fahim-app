// ============================================================
// Fahim App — Visitors Screen (زوار البروفايل)
// lib/screens/visitors_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'user_profile_screen.dart';

class VisitorsScreen extends StatelessWidget {
  const VisitorsScreen({super.key});

  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _purple = Color(0xFF7B1FA2);

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              // هيدر
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _card,
                  border: Border(
                    bottom: BorderSide(color: _border.withValues(alpha: 0.5)),
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white54,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.visibility_rounded,
                      color: _purple,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'زوار البروفايل',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // القائمة
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(uid)
                      .collection('visitors')
                      .orderBy('visitedAt', descending: true)
                      .snapshots(),
                  builder: (ctx, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: _green),
                      );
                    }

                    if (!snap.hasData || snap.data!.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_off_rounded,
                              size: 48,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'لا يوجد زوار بعد',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final visitors = snap.data!.docs;

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      itemCount: visitors.length,
                      itemBuilder: (ctx, i) {
                        final data = visitors[i].data() as Map<String, dynamic>;
                        return _buildVisitorCard(context, data);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisitorCard(BuildContext context, Map<String, dynamic> visitor) {
    final name = visitor['visitorName'] as String? ?? 'مستخدم';
    final photoUrl = visitor['visitorPhotoUrl'] as String? ?? '';
    final visitorId = visitor['visitorId'] as String? ?? '';
    final timeAgo = _getTimeAgo(visitor['visitedAt']);

    final List<Color> colors = [
      const Color(0xFF0D9B5C),
      const Color(0xFF1565C0),
      const Color(0xFF7B1FA2),
      const Color(0xFFFF6B00),
      const Color(0xFFE91E63),
    ];
    final color = colors[name.hashCode % colors.length];

    return GestureDetector(
      onTap: () {
        if (visitorId.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserProfileScreen(
                userId: visitorId,
                userName: name,
                userColor: color,
              ),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            // صورة الزائر
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.3)),
                image: photoUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(photoUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: photoUrl.isEmpty
                  ? Center(
                      child: Text(
                        name[0],
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            // الاسم
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'زار بروفايلك',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ),
            // الوقت
            Text(
              timeAgo,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTimeAgo(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) return '';
    final diff = DateTime.now().difference(timestamp.toDate());
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'من ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'من ${diff.inHours} س';
    if (diff.inDays < 7) return 'من ${diff.inDays} ي';
    return 'من ${(diff.inDays / 7).floor()} أسبوع';
  }
}
