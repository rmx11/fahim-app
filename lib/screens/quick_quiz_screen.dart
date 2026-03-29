// ============================================================
// Fahim App — Quick Quiz Screen (5 أسئلة عشوائية)
// Location: lib/screens/quick_quiz_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../data/lesson_data.dart';
import '../services/game_service.dart';
import 'exam_result_screen.dart';

class QuickQuizScreen extends StatefulWidget {
  const QuickQuizScreen({super.key});

  @override
  State<QuickQuizScreen> createState() => _QuickQuizScreenState();
}

class _QuickQuizScreenState extends State<QuickQuizScreen> {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _red = Color(0xFFDC2626);

  late List<LessonContent> _questions;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _started = false;

  int _timeLeft = 180; // 3 دقائق
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    final all = <LessonContent>[];
    for (int i = 1; i <= 30; i++) {
      final content = LessonData.contentForLesson('$i');
      for (final q in content) {
        if (q.options.isNotEmpty && q.type != 'typeAnswer') {
          all.add(q);
        }
      }
    }
    all.shuffle(Random());
    _questions = all.take(5).toList();
  }

  void _startQuiz() {
    setState(() => _started = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        t.cancel();
        _finish();
      }
    });
  }

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) _score++;
    });
  }

  void _next() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
    } else {
      _finish();
    }
  }

  void _finish() {
    _timer?.cancel();
    GameService().addXP(_score * 5);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExamResultScreen(
          title: 'اختبار سريع',
          score: _score,
          total: _questions.length,
          timeSpent: 180 - _timeLeft,
          examType: 'quick',
        ),
      ),
    );
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return _buildStart();

    final q = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: _showExitDialog,
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, size: 20,
                color: _timeLeft < 30 ? _red : _green),
            const SizedBox(width: 4),
            Text(_fmt(_timeLeft),
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _timeLeft < 30 ? _red : Colors.white)),
          ],
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Step indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  Color c;
                  if (i < _currentIndex) {
                    c = _green;
                  } else if (i == _currentIndex) {
                    c = _green.withValues(alpha: 0.6);
                  } else {
                    c = _border;
                  }
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _currentIndex ? 36 : 24,
                    height: 6,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Question card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: _card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _border),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: _green.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_currentIndex + 1} / ${_questions.length}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _green),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(q.question,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.ltr),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Options
                      ...List.generate(q.options.length, (i) {
                        final isCorrect = i == q.correctIndex;
                        final isSelected = _selectedOption == i;
                        Color bg = _card;
                        Color bdr = _border;
                        IconData? trailing;
                        Color iconC = Colors.transparent;

                        if (_answered) {
                          if (isCorrect) {
                            bg = _green.withValues(alpha: 0.12);
                            bdr = _green;
                            trailing = Icons.check_circle_rounded;
                            iconC = _green;
                          } else if (isSelected) {
                            bg = _red.withValues(alpha: 0.12);
                            bdr = _red;
                            trailing = Icons.cancel_rounded;
                            iconC = _red;
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _selectOption(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 14),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: bdr, width: 1.5),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(q.options[i],
                                        style: const TextStyle(
                                            fontSize: 15, color: Colors.white),
                                        textDirection: TextDirection.ltr),
                                  ),
                                  if (trailing != null)
                                    Icon(trailing, color: iconC, size: 22),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // Explanation
                      if (_answered && q.explanation != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: _green.withValues(alpha: 0.15)),
                          ),
                          child: Text(q.explanation!,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.7),
                                height: 1.5,
                              ),
                              textDirection: TextDirection.ltr),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              if (_answered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        _currentIndex < _questions.length - 1
                            ? 'التالي ←'
                            : 'عرض النتيجة',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStart() {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white70),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [_green, Color(0xFF34D399)]),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: _green.withValues(alpha: 0.4), blurRadius: 30),
                    ],
                  ),
                  child: const Icon(Icons.bolt_rounded,
                      color: Colors.white, size: 56),
                ),
                const SizedBox(height: 32),
                const Text('اختبار سريع',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                const SizedBox(height: 12),
                Text(
                  '5 أسئلة عشوائية • 3 دقائق\nمثالي للمراجعة السريعة!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withValues(alpha: 0.5),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _startQuiz,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text('ابدأ ⚡',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('الخروج من الاختبار؟',
              style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
          content: Text('سيتم فقدان تقدمك.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('متابعة', style: TextStyle(color: _green)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text('خروج', style: TextStyle(color: _red)),
            ),
          ],
        ),
      ),
    );
  }
}
