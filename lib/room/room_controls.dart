// ============================================================
// Fahim App — Room Controls (أزرار التحكم)
// lib/room/room_controls.dart
// ============================================================
// ملف عبدالله — التصميم والألوان
// ============================================================

import 'package:flutter/material.dart';

class RoomControls extends StatelessWidget {
  final bool isMuted;
  final bool handRaised;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleHand;
  final VoidCallback onLeave;

  const RoomControls({
    super.key,
    required this.isMuted,
    required this.handRaised,
    required this.onToggleMute,
    required this.onToggleHand,
    required this.onLeave,
  });

  static const _green  = Color(0xFF0D9B5C);
  static const _red    = Color(0xFFDC2626);
  static const _yellow = Color(0xFFFFB800);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // رفع يد
        _buildButton(
          icon: handRaised ? Icons.back_hand_rounded : Icons.back_hand_outlined,
          label: handRaised ? 'نزّل' : 'ارفع يد',
          color: handRaised ? _yellow : Colors.white54,
          bgColor: handRaised ? _yellow.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.06),
          borderColor: handRaised ? _yellow.withValues(alpha: 0.3) : Colors.transparent,
          onTap: onToggleHand,
        ),
        const SizedBox(width: 20),
        // مايك — الزر الرئيسي (أكبر)
        _buildButton(
          icon: isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
          label: isMuted ? 'مكتوم' : 'مفتوح',
          color: isMuted ? _red : _green,
          bgColor: isMuted ? _red.withValues(alpha: 0.15) : _green.withValues(alpha: 0.15),
          borderColor: isMuted ? _red.withValues(alpha: 0.3) : _green.withValues(alpha: 0.3),
          isLarge: true,
          onTap: onToggleMute,
        ),
        const SizedBox(width: 20),
        // خروج
        _buildButton(
          icon: Icons.call_end_rounded,
          label: 'خروج',
          color: _red,
          bgColor: _red.withValues(alpha: 0.15),
          borderColor: _red.withValues(alpha: 0.3),
          onTap: onLeave,
        ),
      ],
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
    bool isLarge = false,
  }) {
    final double size = isLarge ? 60.0 : 50.0;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size, height: size,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: isLarge
                  ? [BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 12)]
                  : null,
            ),
            child: Icon(icon, color: color, size: isLarge ? 28 : 22),
          ),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                  color: color.withValues(alpha: 0.8))),
        ],
      ),
    );
  }
}
