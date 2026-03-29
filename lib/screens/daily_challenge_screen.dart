// ============================================================
// Fahim App — Daily Challenge Screen (10 أسئلة من الـ 450)
// Location: lib/screens/daily_challenge_screen.dart
// يسحب الأسئلة من LessonContent (A1 + A2 + B1)
// ============================================================

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../data/lesson_data.dart';
import '../services/game_service.dart';
import 'exam_result_screen.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen>
    with TickerProviderStateMixin {
  // ── ألوان المشروع ──
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _orange = Color(0xFFFF6B00);
  static const _yellow = Color(0xFFFFB800);
  static const _red = Color(0xFFDC2626);
  static const _blue = Color(0xFF1565C0);

  late List<LessonContent> _questions;
  int _currentIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _started = false;

  int _timeLeft = 480; // 8 دقائق
  Timer? _timer;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _generateDailyQuestions();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
  }

  /// يسحب 10 أسئلة من الـ 450 (كل الدروس) باستخدام التاريخ كـ seed
  void _generateDailyQuestions() {
    final allQuestions = <LessonContent>[];

    // يجمع كل الأسئلة من الدروس 1-30
    for (int i = 1; i <= 30; i++) {
      final content = LessonData.contentForLesson('$i');
      // نأخذ فقط الأسئلة اللي عندها options (مو typeAnswer)
      for (final q in content) {
        if (q.options.isNotEmpty && q.type != 'typeAnswer') {
          allQuestions.add(q);
        }
      }
    }

    // استخدم التاريخ كـ seed عشان الأسئلة ثابتة لنفس اليوم
    final today = DateTime.now();
    final seed = today.year * 10000 + today.month * 100 + today.day;
    final random = Random(seed);
    allQuestions.shuffle(random);
    _questions = allQuestions.take(10).toList();
  }

  void _startChallenge() {
    setState(() => _started = true);
    _slideController.forward();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        t.cancel();
        _finishExam();
      }
    });
  }

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _slideController.reset();
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      _slideController.forward();
    } else {
      _finishExam();
    }
  }

  void _finishExam() {
    _timer?.cancel();
    // أضف XP
    GameService().addXP(_score * 10);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExamResultScreen(
          title: 'تحدي اليوم',
          score: _score,
          total: _questions.length,
          timeSpent: 480 - _timeLeft,
          examType: 'daily',
        ),
      ),
    );
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _timer?.cancel();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return _buildStartScreen();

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
            Icon(Icons.timer_outlined, size: 20,
                color: _timeLeft < 60 ? _red : _orange),
            const SizedBox(width: 6),
            Text(_fmt(_timeLeft),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _timeLeft < 60 ? _red : Colors.white,
                )),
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
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: _border,
                  valueColor: const AlwaysStoppedAnimation(_orange),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'السؤال ${_currentIndex + 1} من ${_questions.length}',
                style: TextStyle(
                    fontSize: 13, color: Colors.white.withValues(alpha: 0.35)),
              ),
              const SizedBox(height: 20),

              // Question + Options
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Question box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _border),
                          ),
                          child: Text(
                            q.question,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              height: 1.6,
                            ),
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Options
                        ...List.generate(q.options.length, (i) {
                          final isCorrect = i == q.correctIndex;
                          final isSelected = _selectedOption == i;

                          Color bg = _card;
                          Color bdr = _border;
                          Color txt = Colors.white;

                          if (_answered) {
                            if (isCorrect) {
                              bg = _green.withValues(alpha: 0.15);
                              bdr = _green;
                            } else if (isSelected && !isCorrect) {
                              bg = _red.withValues(alpha: 0.15);
                              bdr = _red;
                            } else {
                              txt = Colors.white.withValues(alpha: 0.3);
                            }
                          } else if (isSelected) {
                            bdr = _orange;
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _selectOption(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 16),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: bdr, width: 1.5),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(q.options[i],
                                          style: TextStyle(
                                              fontSize: 15, color: txt),
                                          textDirection: TextDirection.ltr),
                                    ),
                                    if (_answered && isCorrect)
                                      const Icon(Icons.check_circle,
                                          color: _green, size: 22),
                                    if (_answered && isSelected && !isCorrect)
                                      const Icon(Icons.cancel,
                                          color: _red, size: 22),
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
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: _blue.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.lightbulb_outline,
                                    color: _yellow, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(q.explanation!,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white.withValues(alpha: 0.7),
                                        height: 1.5,
                                      ),
                                      textDirection: TextDirection.ltr),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),

              // Next button
              if (_answered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentIndex < _questions.length - 1
                            ? 'السؤال التالي'
                            : 'إنهاء الاختبار',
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

  Widget _buildStartScreen() {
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
                        colors: [_orange, _yellow]),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: _orange.withValues(alpha: 0.4), blurRadius: 30),
                    ],
                  ),
                  child: const Icon(Icons.local_fire_department_rounded,
                      color: Colors.white, size: 56),
                ),
                const SizedBox(height: 32),
                const Text('تحدي اليوم',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                const SizedBox(height: 12),
                Text(
                  '10 أسئلة • 8 دقائق\nاختبر معلوماتك وحقق أعلى نتيجة!',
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
                    onPressed: _startChallenge,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _orange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text('ابدأ التحدي 🔥',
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
          content: Text('سيتم فقدان تقدمك الحالي.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('متابعة', style: TextStyle(color: _orange)),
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
