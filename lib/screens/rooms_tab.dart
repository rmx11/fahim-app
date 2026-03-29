// ============================================================
// Fahim App — Rooms Tab (الغرف الصوتية)
// lib/screens/rooms_tab.dart
// ============================================================

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../room/room_inner_screen.dart';

class RoomsTab extends StatefulWidget {
  const RoomsTab({super.key});

  @override
  State<RoomsTab> createState() => _RoomsTabState();
}

class _RoomsTabState extends State<RoomsTab> {
  static const _bg    = Color(0xFF080E1A);
  static const _card  = Color(0xFF111827);
  static const _green = Color(0xFF0D9B5C);

  // ألوان الكروت — كل غرفة تاخذ لون عشوائي من هذي
  static const List<List<Color>> _gradients = [
    [Color(0xFF0D9B5C), Color(0xFF064E2E)],   // أخضر
    [Color(0xFF1565C0), Color(0xFF0A3260)],   // أزرق
    [Color(0xFF7B1FA2), Color(0xFF3E0F51)],   // بنفسجي
    [Color(0xFFFF6B00), Color(0xFF803600)],   // برتقالي
    [Color(0xFFE91E63), Color(0xFF750F32)],   // وردي
    [Color(0xFF00897B), Color(0xFF00453E)],   // تيل
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _buildRoomsList(),
      ),
    );
  }

  Widget _buildRoomsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('user_rooms').snapshots(),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _green));
        }

        if (snapshot.hasError) {
          return _buildEmptyState('خطأ في تحميل الغرف', Icons.wifi_off_rounded);
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState('لا توجد غرف بعد\nسجل دخولك وغرفتك تتنشأ تلقائياً', Icons.mic_off_rounded);
        }

        final docs = snapshot.data!.docs.toList();
        docs.sort((a, b) {
          final aData = a.data() as Map<String, dynamic>;
          final bData = b.data() as Map<String, dynamic>;
          final aParts = aData['participants'] as int? ?? 0;
          final bParts = bData['participants'] as int? ?? 0;
          if (aParts != bParts) return bParts.compareTo(aParts);
          final aVisits = aData['totalVisits'] as int? ?? 0;
          final bVisits = bData['totalVisits'] as int? ?? 0;
          if (aVisits != bVisits) return bVisits.compareTo(aVisits);
          final aDur = aData['totalDurationMinutes'] as int? ?? 0;
          final bDur = bData['totalDurationMinutes'] as int? ?? 0;
          return bDur.compareTo(aDur);
        });

        return RefreshIndicator(
          color: _green,
          backgroundColor: _card,
          onRefresh: () async => await Future.delayed(const Duration(milliseconds: 500)),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: docs.length,
            itemBuilder: (ctx, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return _RoomCard(
                room: data,
                gradientColors: _gradients[i % _gradients.length],
                onTap: () => _joinRoom(data),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 14),
          Text(msg, textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.5, color: Colors.white.withValues(alpha: 0.3))),
        ],
      ),
    );
  }

  void _joinRoom(Map<String, dynamic> room) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => RoomInnerScreen(room: room),
    ));
  }
}

// ─────────────────────────────────────────
// بطاقة الغرفة — ملونة وحيوية
// ─────────────────────────────────────────
class _RoomCard extends StatelessWidget {
  final Map<String, dynamic> room;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _RoomCard({
    required this.room,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String ownerName = room['ownerName'] as String? ?? 'متعلم';
    final String roomName = room['name'] as String? ?? 'غرفة $ownerName';
    final String photoUrl = room['ownerPhotoUrl'] as String? ?? '';
    final String level = room['ownerLevel'] as String? ?? '';
    final int participants = room['participants'] as int? ?? 0;
    final bool isActive = participants > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradientColors[0].withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              // ── الصف الأول: المحتوى + الصورة ──
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // النصوص
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // اسم الغرفة
                        Text(roomName,
                            style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white,
                            )),
                        const SizedBox(height: 6),
                        // اسم صاحب الحساب
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.person_rounded, size: 12, color: Colors.white70),
                                  const SizedBox(width: 4),
                                  Text(ownerName,
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                                ],
                              ),
                            ),
                            if (level.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(level,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // صورة صاحب الغرفة
                  Stack(
                    children: [
                      Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                          image: photoUrl.isNotEmpty
                              ? DecorationImage(image: NetworkImage(photoUrl), fit: BoxFit.cover)
                              : null,
                        ),
                        child: photoUrl.isEmpty
                            ? Center(
                          child: Text(
                            ownerName.isNotEmpty ? ownerName[0] : '?',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        )
                            : null,
                      ),
                      // مؤشر متصل
                      if (isActive)
                        Positioned(
                          top: -1, right: -1,
                          child: Container(
                            width: 14, height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D9B5C),
                              shape: BoxShape.circle,
                              border: Border.all(color: gradientColors[0], width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // ── الصف الثاني: المشاركين + مؤشر الصوت ──
              Row(
                children: [
                  // صور المشاركين
                  if (isActive) ...[
                    _buildParticipantAvatars(participants),
                    const SizedBox(width: 10),
                    Text('$participants متصل',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.8))),
                  ] else
                    Text('لا يوجد متصلين حالياً',
                        style: TextStyle(fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.5))),
                  const Spacer(),
                  // مؤشر الصوت أو سهم الدخول
                  if (isActive)
                    _buildSoundWaves()
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('دخول',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParticipantAvatars(int count) {
    final showCount = count > 3 ? 3 : count;
    return SizedBox(
      width: 18.0 + (showCount - 1) * 12.0,
      height: 22,
      child: Stack(
        children: List.generate(showCount, (i) {
          return Positioned(
            right: i * 12.0,
            child: Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(color: gradientColors[0], width: 2),
              ),
              child: Icon(Icons.person_rounded, size: 11,
                  color: Colors.white.withValues(alpha: 0.8)),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSoundWaves() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final heights = [8.0, 14.0, 10.0, 16.0, 6.0];
        return Container(
          width: 3, height: heights[i],
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}
