import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../l10n/app_localizations.dart';
import '../room/room_inner_screen.dart';

class RoomsTab extends StatefulWidget {
  const RoomsTab({super.key});
  @override
  State<RoomsTab> createState() => _RoomsTabState();
}

class _RoomsTabState extends State<RoomsTab> {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _green = Color(0xFF0D9B5C);
  static const List<List<Color>> _gradients = [
    [Color(0xFF0D9B5C), Color(0xFF064E2E)],
    [Color(0xFF1565C0), Color(0xFF0A3260)],
    [Color(0xFF7B1FA2), Color(0xFF3E0F51)],
    [Color(0xFFFF6B00), Color(0xFF803600)],
    [Color(0xFFE91E63), Color(0xFF750F32)],
    [Color(0xFF00897B), Color(0xFF00453E)],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Directionality(textDirection: TextDirection.rtl, child: _list()),
    );
  }

  Widget _list() {
    final t = AppLocalizations.of(context)!;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('user_rooms').snapshots(),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator(color: _green));
        if (snap.hasError)
          return _empty(t.errorLoadingRooms, Icons.wifi_off_rounded);
        if (!snap.hasData || snap.data!.docs.isEmpty)
          return _empty(t.noRoomsYet, Icons.mic_off_rounded);
        final docs = snap.data!.docs.toList();
        docs.sort((a, b) {
          final ad = a.data() as Map<String, dynamic>;
          final bd = b.data() as Map<String, dynamic>;
          final ap = ad['participants'] as int? ?? 0;
          final bp = bd['participants'] as int? ?? 0;
          if (ap != bp) return bp.compareTo(ap);
          final av = ad['totalVisits'] as int? ?? 0;
          final bv = bd['totalVisits'] as int? ?? 0;
          if (av != bv) return bv.compareTo(av);
          return (bd['totalDurationMinutes'] as int? ?? 0).compareTo(
            ad['totalDurationMinutes'] as int? ?? 0,
          );
        });
        return RefreshIndicator(
          color: _green,
          backgroundColor: _card,
          onRefresh: () async =>
              await Future.delayed(const Duration(milliseconds: 500)),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              return _RoomCard(
                room: d,
                gradientColors: _gradients[i % _gradients.length],
                onTap: () => _join(d),
                t: t,
              );
            },
          ),
        );
      },
    );
  }

  Widget _empty(String msg, IconData icon) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 52, color: Colors.white.withValues(alpha: 0.1)),
        const SizedBox(height: 14),
        Text(
          msg,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Colors.white.withValues(alpha: 0.3),
          ),
        ),
      ],
    ),
  );

  void _join(Map<String, dynamic> room) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => RoomInnerScreen(room: room)));
}

class _RoomCard extends StatelessWidget {
  final Map<String, dynamic> room;
  final List<Color> gradientColors;
  final VoidCallback onTap;
  final AppLocalizations t;
  const _RoomCard({
    required this.room,
    required this.gradientColors,
    required this.onTap,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final name = room['ownerName'] as String? ?? t.learner;
    final rName = room['name'] as String? ?? t.roomOf(name);
    final photo = room['ownerPhotoUrl'] as String? ?? '';
    final level = room['ownerLevel'] as String? ?? '';
    final parts = room['participants'] as int? ?? 0;
    final active = parts > 0;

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
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.person_rounded,
                                    size: 12,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (level.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  level,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Stack(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                            width: 2,
                          ),
                          image: photo.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(photo),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: photo.isEmpty
                            ? Center(
                                child: Text(
                                  name.isNotEmpty ? name[0] : '?',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      if (active)
                        Positioned(
                          top: -1,
                          right: -1,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0D9B5C),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: gradientColors[0],
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (active) ...[
                    _avatars(parts),
                    const SizedBox(width: 10),
                    Text(
                      t.connectedCount(parts.toString()),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ] else
                    Text(
                      t.noOnlineNow,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  const Spacer(),
                  if (active)
                    _waves()
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        t.enter,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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

  Widget _avatars(int c) {
    final s = c > 3 ? 3 : c;
    return SizedBox(
      width: 18.0 + (s - 1) * 12.0,
      height: 22,
      child: Stack(
        children: List.generate(
          s,
          (i) => Positioned(
            right: i * 12.0,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                shape: BoxShape.circle,
                border: Border.all(color: gradientColors[0], width: 2),
              ),
              child: Icon(
                Icons.person_rounded,
                size: 11,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _waves() => Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) {
      final h = [8.0, 14.0, 10.0, 16.0, 6.0];
      return Container(
        width: 3,
        height: h[i],
        margin: const EdgeInsets.symmetric(horizontal: 1.5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }),
  );
}
