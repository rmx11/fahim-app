import 'package:flutter/material.dart';

class RoomControls extends StatelessWidget {
  final bool isMuted;
  final bool handRaised;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleHand;

  const RoomControls({
    super.key,
    required this.isMuted,
    required this.handRaised,
    required this.onToggleMute,
    required this.onToggleHand,
  });

  static const _green = Color(0xFF0D9B5C);
  static const _red = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // مايك
        GestureDetector(
          onTap: onToggleMute,
          child: Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: isMuted ? _red.withValues(alpha: 0.15) : _green.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: isMuted ? _red.withValues(alpha: 0.3) : _green.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Icon(
              isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
              color: isMuted ? _red : _green,
              size: 18,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // رفع يد
        GestureDetector(
          onTap: onToggleHand,
          child: Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: handRaised ? _yellow.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.06),
              shape: BoxShape.circle,
              border: Border.all(
                color: handRaised ? _yellow.withValues(alpha: 0.3) : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Icon(
              handRaised ? Icons.back_hand_rounded : Icons.back_hand_outlined,
              color: handRaised ? _yellow : Colors.white54,
              size: 16,
            ),
          ),
        ),
      ],
    );
  }
}
