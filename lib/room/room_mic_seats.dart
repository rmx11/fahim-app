import 'package:flutter/material.dart';

enum SeatAction { requestMic, stepDown, viewProfile, sitDown }

class RoomMicSeats extends StatelessWidget {
  final List<Map<String, dynamic>> seats;
  final String currentUserName;
  final void Function(Map<String, dynamic> seat, SeatAction action) onSeatAction;

  const RoomMicSeats({
    super.key,
    required this.seats,
    required this.currentUserName,
    required this.onSeatAction,
  });

  static const List<Color> _seatColors = [
    Color(0xFF0D9B5C),
    Color(0xFF1565C0),
    Color(0xFFFF6B00),
    Color(0xFF7B1FA2),
    Color(0xFFE91E63),
    Color(0xFF00897B),
    Color(0xFFFFB800),
    Color(0xFF1565C0),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF1F2937)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.mic_rounded, size: 15,
                    color: const Color(0xFF0D9B5C).withValues(alpha: 0.7)),
                const SizedBox(width: 6),
                Text('على المايك',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.4))),
                const Spacer(),
                Text(
                    '${seats.where((s) => s['hasUser'] == false).length} متاح',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.2))),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                  4, (i) => _buildSeat(context, seats[i], i)),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                  4, (i) => _buildSeat(context, seats[i + 4], i + 4)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeat(
      BuildContext context, Map<String, dynamic> seat, int index) {
    final bool hasUser = seat['hasUser'] as bool;
    final bool isSpeaking = seat['isSpeaking'] as bool;
    final bool isHost = seat['isHost'] as bool;
    final String name = seat['name'] as String;
    final String photoUrl = seat['photoUrl'] as String? ?? '';
    final int id = seat['id'] as int;
    final Color color = hasUser
        ? _seatColors[index % _seatColors.length]
        : const Color(0xFF1F2937);
    final bool isMe = hasUser && name == currentUserName;

    return GestureDetector(
      onTap: () {
        if (isMe) {
          onSeatAction(seat, SeatAction.stepDown);
        } else if (hasUser) {
          onSeatAction(seat, SeatAction.viewProfile);
        } else {
          onSeatAction(seat, SeatAction.requestMic);
        }
      },
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                if (isSpeaking)
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 16,
                            spreadRadius: 3),
                      ],
                    ),
                  ),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: hasUser
                        ? color.withValues(alpha: 0.15)
                        : const Color(0xFF0F1520),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isMe
                          ? const Color(0xFFFFB800)
                          : isSpeaking
                          ? color
                          : hasUser
                          ? color.withValues(alpha: 0.4)
                          : Colors.white.withValues(alpha: 0.06),
                      width: isMe ? 2.5 : isSpeaking ? 2.5 : 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: hasUser
                        ? (photoUrl.isNotEmpty
                        ? Image.network(
                      photoUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          name.isNotEmpty ? name[0] : '?',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: color),
                        ),
                      ),
                    )
                        : Center(
                      child: Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: color),
                      ),
                    ))
                        : Center(
                      child: Icon(Icons.headphones_rounded,
                          size: 22,
                          color: Colors.white.withValues(alpha: 0.12)),
                    ),
                  ),
                ),
                if (isHost)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB800),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF111827), width: 2),
                      ),
                      child: const Icon(Icons.star_rounded,
                          size: 11, color: Colors.white),
                    ),
                  ),
                if (isSpeaking)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D9B5C),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF111827), width: 2),
                      ),
                      child: const Icon(Icons.volume_up_rounded,
                          size: 10, color: Colors.white),
                    ),
                  ),
                if (isMe)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB800),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: const Color(0xFF111827), width: 1.5),
                      ),
                      child: const Text('أنا',
                          style: TextStyle(
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              hasUser ? name : '$id',
              style: TextStyle(
                fontSize: 11,
                fontWeight: hasUser ? FontWeight.w600 : FontWeight.w400,
                color: isMe
                    ? const Color(0xFFFFB800)
                    : hasUser
                    ? Colors.white.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.15),
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
