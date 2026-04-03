import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson.dart';
import '../data/lesson_data.dart';
import '../services/game_service.dart';
import 'lesson_play_screen.dart';
import 'lesson_screen.dart';

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;
  const LessonDetailScreen({super.key, required this.lesson});

  static const _tips = [
    'ركّز واسمع كويس! 🎧',
    'خذ وقتك ولا تستعجل 🧠',
    'كل سؤال يقربك من الهدف! 🎯',
    'أنت تقدر! واصل 💪',
    'فكّر قبل ما تختار ✨',
    'الممارسة تصنع الإتقان 🔥',
    'ثق بنفسك! 🦅',
    'كل غلطة درس جديد 📖',
    'ركّز على الاستماع أول 👂',
    'أنت أقرب مما تتخيل 🚀',
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final quizContent = LessonData.contentForLesson(lesson.id);
    final words = LessonData.lessonWords[lesson.id] ?? [];
    final hasQuiz = quizContent.isNotEmpty;
    final isCompleted = GameService().isLessonCompleted(lesson.id);
    final tip =
        _tips[int.tryParse(lesson.id) != null
            ? (int.parse(lesson.id) - 1) % _tips.length
            : 0];

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1829),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCompleted
                        ? const Color(0xFF0D9B5C).withValues(alpha: 0.4)
                        : const Color(0xFF1F2937),
                    width: 2,
                  ),
                  boxShadow: [
                    if (isCompleted)
                      BoxShadow(
                        color: const Color(0xFF0D9B5C).withValues(alpha: 0.15),
                        blurRadius: 20,
                      ),
                  ],
                ),
                child: Center(
                  child: Text(
                    lesson.emoji,
                    style: const TextStyle(fontSize: 52),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D9B5C).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    t.completedCheck,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF0D9B5C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB800).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFFFB800).withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  children: [
                    const Text('🦅', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tip,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFFFFB800),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: (!hasQuiz && words.isEmpty)
                      ? null
                      : () {
                          if (hasQuiz) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LessonScreen(
                                  levelId: lesson.level,
                                  lessonIndex: int.tryParse(lesson.id) ?? 0,
                                  lesson: lesson,
                                ),
                              ),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LessonPlayScreen(lesson: lesson),
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D9B5C),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF1F2937),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isCompleted ? t.retakeLesson : t.startLessonEmoji,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
