class Lesson {
  final String id;
  final String emoji;
  final String titleAr;
  final String titleEn;
  final String level;
  final int totalQuestions;
  final bool isLocked;
  final double progress;

  const Lesson({
    required this.id,
    required this.emoji,
    required this.titleAr,
    required this.titleEn,
    required this.level,
    required this.totalQuestions,
    this.isLocked = false,
    this.progress = 0.0,
  });
}
