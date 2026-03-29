import '../models/lesson.dart';
import '../models/word.dart';
import 'a1_questions.dart';
import 'a2_questions.dart';
import 'b1_questions.dart';
export '../models/lesson.dart';

class LessonContent {
  final String type;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final String? audioFile;
  final bool? trueFalseAnswer;
  final String? correctText;

  const LessonContent({
    required this.type,
    required this.question,
    this.options = const [],
    this.correctIndex = 0,
    this.explanation,
    this.audioFile,
    this.trueFalseAnswer,
    this.correctText,
  });
}

class TestQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  const TestQuestion({required this.question, required this.options, required this.correctIndex});
}

class LessonData {
  static const lessonEmojis = ['⭐', '⭐', '🌟', '🌟', '✨', '💫', '🔥', '👑', '💎', '🏆'];

  static List<Lesson> get lessons => [
    const Lesson(id: '1',  emoji: '⭐', titleAr: 'الدرس 1',  titleEn: 'Lesson 1',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '2',  emoji: '⭐', titleAr: 'الدرس 2',  titleEn: 'Lesson 2',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '3',  emoji: '🌟', titleAr: 'الدرس 3',  titleEn: 'Lesson 3',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '4',  emoji: '🌟', titleAr: 'الدرس 4',  titleEn: 'Lesson 4',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '5',  emoji: '✨', titleAr: 'الدرس 5',  titleEn: 'Lesson 5',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '6',  emoji: '💫', titleAr: 'الدرس 6',  titleEn: 'Lesson 6',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '7',  emoji: '🔥', titleAr: 'الدرس 7',  titleEn: 'Lesson 7',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '8',  emoji: '👑', titleAr: 'الدرس 8',  titleEn: 'Lesson 8',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '9',  emoji: '💎', titleAr: 'الدرس 9',  titleEn: 'Lesson 9',  level: 'A1', totalQuestions: 15),
    const Lesson(id: '10', emoji: '🏆', titleAr: 'الدرس 10', titleEn: 'Lesson 10', level: 'A1', totalQuestions: 15),
    const Lesson(id: '11', emoji: '⭐', titleAr: 'الدرس 1',  titleEn: 'Lesson 1',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '12', emoji: '⭐', titleAr: 'الدرس 2',  titleEn: 'Lesson 2',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '13', emoji: '🌟', titleAr: 'الدرس 3',  titleEn: 'Lesson 3',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '14', emoji: '🌟', titleAr: 'الدرس 4',  titleEn: 'Lesson 4',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '15', emoji: '✨', titleAr: 'الدرس 5',  titleEn: 'Lesson 5',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '16', emoji: '💫', titleAr: 'الدرس 6',  titleEn: 'Lesson 6',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '17', emoji: '🔥', titleAr: 'الدرس 7',  titleEn: 'Lesson 7',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '18', emoji: '👑', titleAr: 'الدرس 8',  titleEn: 'Lesson 8',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '19', emoji: '💎', titleAr: 'الدرس 9',  titleEn: 'Lesson 9',  level: 'A2', totalQuestions: 15),
    const Lesson(id: '20', emoji: '🏆', titleAr: 'الدرس 10', titleEn: 'Lesson 10', level: 'A2', totalQuestions: 15),
    const Lesson(id: '21', emoji: '⭐', titleAr: 'الدرس 1',  titleEn: 'Lesson 1',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '22', emoji: '⭐', titleAr: 'الدرس 2',  titleEn: 'Lesson 2',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '23', emoji: '🌟', titleAr: 'الدرس 3',  titleEn: 'Lesson 3',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '24', emoji: '🌟', titleAr: 'الدرس 4',  titleEn: 'Lesson 4',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '25', emoji: '✨', titleAr: 'الدرس 5',  titleEn: 'Lesson 5',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '26', emoji: '💫', titleAr: 'الدرس 6',  titleEn: 'Lesson 6',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '27', emoji: '🔥', titleAr: 'الدرس 7',  titleEn: 'Lesson 7',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '28', emoji: '👑', titleAr: 'الدرس 8',  titleEn: 'Lesson 8',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '29', emoji: '💎', titleAr: 'الدرس 9',  titleEn: 'Lesson 9',  level: 'B1', totalQuestions: 15),
    const Lesson(id: '30', emoji: '🏆', titleAr: 'الدرس 10', titleEn: 'Lesson 10', level: 'B1', totalQuestions: 15),
  ];

  static Map<String, List<Word>> get lessonWords => _lessonWords;
  static final Map<String, List<Word>> _lessonWords = {};

  static String levelName(String levelId) {
    switch (levelId) {
      case 'A1': return 'المبتدئ';
      case 'A2': return 'الأساسي';
      case 'B1': return 'المتوسط';
      default: return levelId;
    }
  }

  static List<Lesson> lessonsForLevel(String levelId) => lessons.where((l) => l.level == levelId).toList();

  static List<LessonContent> contentForLesson(String lessonId) {
    // Check A1
    if (A1Questions.data.containsKey(lessonId)) return A1Questions.data[lessonId]!;
    // Check A2
    if (A2Questions.data.containsKey(lessonId)) return A2Questions.data[lessonId]!;
    // Check B1
    if (B1Questions.data.containsKey(lessonId)) return B1Questions.data[lessonId]!;
    return [];
  }

  static List<TestQuestion> testForLevel(String levelId) {
    switch (levelId) {
      case 'A1': return A1Questions.test;
      default: return [];
    }
  }
}
