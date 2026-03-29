import 'package:shared_preferences/shared_preferences.dart';

class GameService {
  static final GameService _instance = GameService._internal();
  factory GameService() => _instance;
  GameService._internal();

  late SharedPreferences _prefs;
  int _xp = 0;
  int _streak = 0;
  int _wordsLearned = 0;
  int _lessonsCompleted = 0;
  String _lastActiveDate = '';
  List<String> _completedLessons = [];
  int _dailyLessons = 0;
  String _dailyDate = '';

  int get xp => _xp;
  int get streak => _streak;
  int get wordsLearned => _wordsLearned;
  int get lessonsCompleted => _lessonsCompleted;
  List<String> get completedLessons => _completedLessons;
  int get dailyLessons => _dailyLessons;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _xp = _prefs.getInt('xp') ?? 0;
    _streak = _prefs.getInt('streak') ?? 0;
    _wordsLearned = _prefs.getInt('wordsLearned') ?? 0;
    _lessonsCompleted = _prefs.getInt('lessonsCompleted') ?? 0;
    _lastActiveDate = _prefs.getString('lastActiveDate') ?? '';
    _completedLessons = _prefs.getStringList('completedLessons') ?? [];
    _dailyDate = _prefs.getString('dailyDate') ?? '';
    _dailyLessons = _prefs.getInt('dailyLessons') ?? 0;
    _checkStreak();
    _checkDaily();
  }

  void _checkStreak() {
    final today = _today();
    final yesterday = _yesterday();

    if (_lastActiveDate == today) {
      return;
    } else if (_lastActiveDate == yesterday) {
      // streak continues, don't reset
    } else if (_lastActiveDate.isNotEmpty) {
      // missed more than 1 day
      _streak = 0;
      _save();
    }
  }

  void _checkDaily() {
    if (_dailyDate != _today()) {
      _dailyLessons = 0;
      _dailyDate = _today();
      _save();
    }
  }

  String _today() => DateTime.now().toString().substring(0, 10);
  String _yesterday() => DateTime.now().subtract(const Duration(days: 1)).toString().substring(0, 10);

  Future<void> addXP(int amount) async {
    _xp += amount;
    await _save();
  }

  Future<void> addWordsLearned(int count) async {
    _wordsLearned += count;
    await _save();
  }

  Future<void> completeLesson(String lessonId) async {
    if (!_completedLessons.contains(lessonId)) {
      _completedLessons.add(lessonId);
      _lessonsCompleted = _completedLessons.length;
    }

    // Update streak
    final today = _today();
    if (_lastActiveDate != today) {
      if (_lastActiveDate == _yesterday() || _lastActiveDate.isEmpty) {
        _streak += 1;
      } else {
        _streak = 1; // reset and start new streak
      }
      _lastActiveDate = today;
    }

    // Update daily count
    _dailyLessons += 1;
    _dailyDate = today;

    await _save();
  }

  bool isLessonCompleted(String lessonId) {
    return _completedLessons.contains(lessonId);
  }

  // Get progress for a specific level
  double levelProgress(String level, List<String> lessonIds) {
    if (lessonIds.isEmpty) return 0;
    int completed = 0;
    for (var id in lessonIds) {
      if (_completedLessons.contains(id)) completed++;
    }
    return completed / lessonIds.length;
  }

  Future<void> _save() async {
    await _prefs.setInt('xp', _xp);
    await _prefs.setInt('streak', _streak);
    await _prefs.setInt('wordsLearned', _wordsLearned);
    await _prefs.setInt('lessonsCompleted', _lessonsCompleted);
    await _prefs.setString('lastActiveDate', _lastActiveDate);
    await _prefs.setStringList('completedLessons', _completedLessons);
    await _prefs.setInt('dailyLessons', _dailyLessons);
    await _prefs.setString('dailyDate', _dailyDate);
  }

  Future<void> reset() async {
    _xp = 0;
    _streak = 0;
    _wordsLearned = 0;
    _lessonsCompleted = 0;
    _lastActiveDate = '';
    _completedLessons = [];
    _dailyLessons = 0;
    _dailyDate = '';
    await _save();
  }
}

