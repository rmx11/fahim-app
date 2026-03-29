import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/lesson_data.dart';

class ProgressProvider extends ChangeNotifier {
  Map<String, bool> _levelUnlocked = {
    'A1': true,
    'A2': false,
    'B1': false,
  };

  Map<String, Set<int>> _completedLessons = {
    'A1': {},
    'A2': {},
    'B1': {},
  };

  Map<String, bool> _testPassed = {
    'A1': false,
    'A2': false,
    'B1': false,
  };

  int _totalXP = 0;
  int _streak = 0;

  bool isLevelUnlocked(String levelId) => _levelUnlocked[levelId] ?? false;
  Set<int> completedLessonsFor(String levelId) => _completedLessons[levelId] ?? {};
  bool isTestPassed(String levelId) => _testPassed[levelId] ?? false;
  int get totalXP => _totalXP;
  int get streak => _streak;

  bool isLessonCompleted(String levelId, int lessonIndex) =>
      _completedLessons[levelId]?.contains(lessonIndex) ?? false;

  bool areAllLessonsCompleted(String levelId) {
    final total = LessonData.lessonsForLevel(levelId).length;
    return (_completedLessons[levelId]?.length ?? 0) >= total;
  }

  double levelProgress(String levelId) {
    final total = LessonData.lessonsForLevel(levelId).length;
    if (total == 0) return 0;
    return (_completedLessons[levelId]?.length ?? 0) / total;
  }

  ProgressProvider() {
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    for (final level in ['A1', 'A2', 'B1']) {
      _levelUnlocked[level] = prefs.getBool('unlocked_$level') ?? (level == 'A1');
      _testPassed[level] = prefs.getBool('testPassed_$level') ?? false;
      final completedList = prefs.getStringList('completed_$level') ?? [];
      _completedLessons[level] = completedList.map(int.parse).toSet();
    }
    _totalXP = prefs.getInt('totalXP') ?? 0;
    _streak = prefs.getInt('streak') ?? 0;
    notifyListeners();
  }

  Future<void> completeLesson(String levelId, int lessonIndex, int xpEarned) async {
    _completedLessons[levelId] ??= {};
    _completedLessons[levelId]!.add(lessonIndex);
    _totalXP += xpEarned;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'completed_$levelId',
      _completedLessons[levelId]!.map((e) => e.toString()).toList(),
    );
    await prefs.setInt('totalXP', _totalXP);
    notifyListeners();
  }

  Future<void> passTest(String levelId) async {
    _testPassed[levelId] = true;
    final levels = ['A1', 'A2', 'B1'];
    final currentIndex = levels.indexOf(levelId);
    if (currentIndex < levels.length - 1) {
      final nextLevel = levels[currentIndex + 1];
      _levelUnlocked[nextLevel] = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('unlocked_$nextLevel', true);
    }
    _totalXP += 100;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('testPassed_$levelId', true);
    await prefs.setInt('totalXP', _totalXP);
    notifyListeners();
  }

  Future<void> updateStreak() async {
    _streak++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('streak', _streak);
    notifyListeners();
  }
}
