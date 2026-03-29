import 'package:flutter/material.dart';
import '../models/lesson.dart';

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onTap;
  final bool isCompleted;

  const LessonCard({
    super.key,
    required this.lesson,
    required this.onTap,
    this.isCompleted = false,
  });

  Color _levelColor() {
    switch (lesson.level) {
      case 'A1':
        return const Color(0xFF1B6B4A);
      case 'A2':
        return const Color(0xFF1565C0);
      case 'B1':
        return const Color(0xFF7B1FA2);
      default:
        return const Color(0xFF1B6B4A);
    }
  }

  Color _levelBgColor() {
    switch (lesson.level) {
      case 'A1':
        return const Color(0xFFE8F5EE);
      case 'A2':
        return const Color(0xFFE3F2FD);
      case 'B1':
        return const Color(0xFFF3E5F5);
      default:
        return const Color(0xFFE8F5EE);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _levelColor();
    final bgColor = _levelBgColor();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: lesson.isLocked ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: lesson.isLocked ? const Color(0xFFF0F0F0) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: lesson.isLocked
                    ? Colors.grey[300]!
                    : isCompleted
                    ? color
                    : color.withValues(alpha: 0.2),
                width: isCompleted ? 2 : 1,
              ),
              boxShadow: lesson.isLocked
                  ? []
                  : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: lesson.isLocked
                        ? Colors.grey[200]
                        : isCompleted
                        ? color
                        : bgColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: lesson.isLocked
                        ? Icon(Icons.lock, color: Colors.grey[400], size: 24)
                        : isCompleted
                        ? const Icon(Icons.check, color: Colors.white, size: 28)
                        : Text(lesson.emoji, style: const TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.titleAr,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: lesson.isLocked ? Colors.grey[500] : const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        lesson.titleEn,
                        style: TextStyle(
                          fontSize: 13,
                          color: lesson.isLocked ? Colors.grey[400] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: lesson.isLocked
                        ? Colors.grey[200]
                        : isCompleted
                        ? color
                        : bgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isCompleted ? '\u2705' : lesson.level,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: lesson.isLocked
                          ? Colors.grey[400]
                          : isCompleted
                          ? Colors.white
                          : color,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, color: lesson.isLocked ? Colors.grey[300] : Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
