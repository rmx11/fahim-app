import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/game_service.dart';

class PlacementTestScreen extends StatefulWidget {
  const PlacementTestScreen({super.key});

  @override
  State<PlacementTestScreen> createState() => _PlacementTestScreenState();
}

class _PlacementTestScreenState extends State<PlacementTestScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _isCorrect = false;
  int _score = 0;
  int _consecutiveWrong = 0;
  bool _finished = false;
  String _resultLevel = 'A1';
  final GameService _gameService = GameService();

  // 20 questions: 7 A1 + 7 A2 + 6 B1
  static const _questions = [
    // ── A1 (1-7) ──
    {'q': 'How _______ you?', 'options': ['is', 'are', 'am', 'be'], 'answer': 1},
    {'q': 'She is _______ sister.', 'options': ['I', 'me', 'my', 'mine'], 'answer': 2},
    {'q': 'There are seven _______ in a week.', 'options': ['months', 'days', 'hours', 'years'], 'answer': 1},
    {'q': 'I _______ from Saudi Arabia.', 'options': ['is', 'are', 'am', 'be'], 'answer': 2},
    {'q': 'The sky is _______.', 'options': ['red', 'green', 'blue', 'yellow'], 'answer': 2},
    {'q': 'Can I have a _______ of water?', 'options': ['cup', 'plate', 'bowl', 'glass'], 'answer': 3},
    {'q': 'Good _______! (at 8 PM)', 'options': ['morning', 'afternoon', 'evening', 'night'], 'answer': 2},

    // ── A2 (8-14) ──
    {'q': 'I _______ to the gym every Monday.', 'options': ['go', 'goes', 'going', 'gone'], 'answer': 0},
    {'q': 'She _______ watching TV when I called.', 'options': ['is', 'was', 'were', 'are'], 'answer': 1},
    {'q': 'This is the _______ movie I have ever seen.', 'options': ['good', 'better', 'best', 'more good'], 'answer': 2},
    {'q': 'I have _______ finished my homework.', 'options': ['yet', 'already', 'still', 'since'], 'answer': 1},
    {'q': 'If it rains, I _______ stay home.', 'options': ['will', 'would', 'can', 'am'], 'answer': 0},
    {'q': 'He is interested _______ learning English.', 'options': ['on', 'at', 'in', 'for'], 'answer': 2},
    {'q': 'I _______ like coffee, but now I love it.', 'options': ['don\'t', 'didn\'t', 'wasn\'t', 'haven\'t'], 'answer': 1},

    // ── B1 (15-20) ──
    {'q': 'By the time we arrived, the movie _______ started.', 'options': ['has', 'had', 'have', 'was'], 'answer': 1},
    {'q': 'I wish I _______ more time to study.', 'options': ['have', 'had', 'has', 'having'], 'answer': 1},
    {'q': 'The book _______ by millions of people.', 'options': ['has read', 'has been read', 'is reading', 'was reading'], 'answer': 1},
    {'q': 'He asked me where I _______.', 'options': ['live', 'lived', 'living', 'lives'], 'answer': 1},
    {'q': 'She would have passed if she _______ harder.', 'options': ['studies', 'studied', 'had studied', 'study'], 'answer': 2},
    {'q': 'Not only _______ he smart, but also hardworking.', 'options': ['is', 'was', 'does', 'has'], 'answer': 0},
  ];

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      _isCorrect = index == _questions[_currentIndex]['answer'];
      if (_isCorrect) {
        _score++;
        _consecutiveWrong = 0;
      } else {
        _consecutiveWrong++;
      }
    });
  }

  void _nextQuestion() {
    // Stop if 3 consecutive wrong
    if (_consecutiveWrong >= 3) {
      _finishTest();
      return;
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
        _isCorrect = false;
      });
    } else {
      _finishTest();
    }
  }

  Future<void> _finishTest() async {
    // Determine level
    if (_score >= 17) {
      _resultLevel = 'B1';
    } else if (_score >= 11) {
      _resultLevel = 'B1';
    } else if (_score >= 5) {
      _resultLevel = 'A2';
    } else {
      _resultLevel = 'A1';
    }

    // Skip levels
    if (_resultLevel == 'A2' || _resultLevel == 'B1') {
      // Mark A1 lessons as completed
      final a1Lessons = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];
      for (var id in a1Lessons) {
        await _gameService.completeLesson(id);
      }
    }
    if (_resultLevel == 'B1') {
      // Mark A2 lessons as completed
      final a2Lessons = ['11', '12', '13', '14', '15', '16', '17', '18', '19', '20'];
      for (var id in a2Lessons) {
        await _gameService.completeLesson(id);
      }
    }

    // Save that test was taken
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('placementTestTaken', true);

    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _buildResult();
    return _buildQuiz();
  }

  // ═══════════════════════════════════════════════
  //  QUIZ
  // ═══════════════════════════════════════════════
  Widget _buildQuiz() {
    final q = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    // Difficulty label
    String diffLabel;
    Color diffColor;
    if (_currentIndex < 7) {
      diffLabel = 'سهل';
      diffColor = const Color(0xFF0D9B5C);
    } else if (_currentIndex < 14) {
      diffLabel = 'متوسط';
      diffColor = const Color(0xFF1565C0);
    } else {
      diffLabel = 'صعب';
      diffColor = const Color(0xFF7B1FA2);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1829),
        elevation: 0,
        title: const Text('اختبار تحديد المستوى', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 12, right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFF0D9B5C).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Text('✅ ', style: TextStyle(fontSize: 14)),
              Text('$_score', style: const TextStyle(color: Color(0xFF0D9B5C), fontWeight: FontWeight.bold, fontSize: 16)),
            ]),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              // Progress
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor: AlwaysStoppedAnimation<Color>(diffColor),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${_currentIndex + 1} / ${_questions.length}', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.3))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: diffColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                    child: Text(diffLabel, style: TextStyle(fontSize: 11, color: diffColor, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Question
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                ),
                child: Text(
                  q['q'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4),
                ),
              ),

              const SizedBox(height: 24),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: (q['options'] as List).length,
                  itemBuilder: (context, index) {
                    final option = (q['options'] as List)[index] as String;
                    final isSelected = _selectedOption == index;
                    final isCorrectOption = index == q['answer'];

                    Color bgColor, borderColor, textColor;
                    IconData? icon;

                    if (!_answered) {
                      bgColor = const Color(0xFF111827);
                      borderColor = const Color(0xFF1F2937);
                      textColor = Colors.white;
                    } else if (isCorrectOption) {
                      bgColor = const Color(0xFF0D9B5C).withValues(alpha: 0.12);
                      borderColor = const Color(0xFF0D9B5C);
                      textColor = const Color(0xFF0D9B5C);
                      icon = Icons.check_circle_rounded;
                    } else if (isSelected) {
                      bgColor = const Color(0xFFDC2626).withValues(alpha: 0.08);
                      borderColor = const Color(0xFFDC2626);
                      textColor = const Color(0xFFDC2626);
                      icon = Icons.cancel_rounded;
                    } else {
                      bgColor = const Color(0xFF111827);
                      borderColor = const Color(0xFF1F2937).withValues(alpha: 0.5);
                      textColor = Colors.white.withValues(alpha: 0.25);
                    }

                    return GestureDetector(
                      onTap: () => _selectAnswer(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: bgColor,
                          border: Border.all(color: borderColor, width: 1.5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28, height: 28,
                              decoration: BoxDecoration(
                                color: icon != null ? borderColor.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: icon != null
                                    ? Icon(icon, color: textColor, size: 18)
                                    : Text(String.fromCharCode(65 + index), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor.withValues(alpha: 0.5))),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(option, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Continue
              if (_answered)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      _consecutiveWrong >= 3
                          ? 'عرض النتيجة'
                          : _currentIndex < _questions.length - 1
                          ? 'التالي ➜'
                          : 'عرض النتيجة',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════
  //  RESULT
  // ═══════════════════════════════════════════════
  Widget _buildResult() {
    final pct = (_score / _questions.length * 100).round();

    String levelName;
    String levelEmoji;
    Color levelColor;
    String message;

    switch (_resultLevel) {
      case 'A2':
        levelName = 'A2 — الأساسي';
        levelEmoji = '📖';
        levelColor = const Color(0xFF1565C0);
        message = 'عندك أساس! تخطيت A1 وتبدأ من A2';
        break;
      case 'B1':
        levelName = 'B1 — المتوسط';
        levelEmoji = '🚀';
        levelColor = const Color(0xFF7B1FA2);
        message = 'ممتاز! تخطيت A1 و A2 وتبدأ من B1';
        break;
      default:
        levelName = 'A1 — المبتدئ';
        levelEmoji = '🌱';
        levelColor = const Color(0xFF0D9B5C);
        message = 'ابدأ من الأول وتعلّم خطوة بخطوة!';
    }

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(levelEmoji, style: const TextStyle(fontSize: 70)),
                const SizedBox(height: 20),

                const Text('مستواك هو:', style: TextStyle(fontSize: 16, color: Color(0xFF6B7B99))),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: levelColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: levelColor.withValues(alpha: 0.25)),
                  ),
                  child: Text(levelName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: levelColor)),
                ),

                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.5))),

                const SizedBox(height: 28),

                // Score
                Row(
                  children: [
                    _statBox('📊', '$pct%', 'النسبة'),
                    const SizedBox(width: 12),
                    _statBox('✅', '$_score/${_questions.length}', 'صحيح'),
                    const SizedBox(width: 12),
                    _statBox('📍', _resultLevel, 'المستوى'),
                  ],
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, _resultLevel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: levelColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text('ابدأ من $_resultLevel 🚀', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBox(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(16)),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D9B5C))),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.4))),
        ]),
      ),
    );
  }
}
