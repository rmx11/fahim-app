// ============================================================
// Fahim App — Room Chat Section (شات الغرفة)
// lib/room/room_chat_section.dart
// ============================================================
// 🔧 ملف أحمد — يربط الشات بـ Firestore أو LiveKit data channel
// TODO(ahmed): ربط الرسائل ببيانات حقيقية
// ============================================================

import 'package:flutter/material.dart';

class RoomChatSection extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  final TextEditingController controller;
  final ScrollController scrollController;
  final void Function(String text) onSend;

  const RoomChatSection({
    super.key,
    required this.messages,
    required this.controller,
    required this.scrollController,
    required this.onSend,
  });

  static const _green = Color(0xFF0D9B5C);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 260),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1F2937)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 13,
                    color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(width: 6),
                Text('المحادثة',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.3))),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                physics: const BouncingScrollPhysics(),
                itemCount: messages.length,
                itemBuilder: (ctx, i) => _buildMessage(messages[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(Map<String, dynamic> msg) {
    final bool isSystem = msg['type'] == 'system';

    if (isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(msg['text'] as String,
                style: TextStyle(fontSize: 11, color: _green.withValues(alpha: 0.7)),
                textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${msg['name']}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                  color: _green.withValues(alpha: 0.8))),
          const SizedBox(width: 6),
          Expanded(
            child: Text(msg['text'] as String,
                style: TextStyle(fontSize: 12, height: 1.4,
                    color: Colors.white.withValues(alpha: 0.6))),
          ),
        ],
      ),
    );
  }
}
