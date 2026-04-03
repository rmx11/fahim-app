import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../l10n/app_localizations.dart';
import '../data/grammar_questions.dart';
import '../data/lesson_data.dart';
import '../services/game_service.dart';
import 'exam_result_screen.dart';

class GrammarTestScreen extends StatefulWidget {
  const GrammarTestScreen({super.key});
  @override
  State<GrammarTestScreen> createState() => _GrammarTestScreenState();
}

class _GrammarTestScreenState extends State<GrammarTestScreen>
    with TickerProviderStateMixin {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _yellow = Color(0xFFFFB800);
  static const _blue = Color(0xFF1565C0);
  static const _purple = Color(0xFF7B1FA2);
  static const _red = Color(0xFFDC2626);

  late List<LessonContent> _questions;
  int _currentIndex = 0, _score = 0;
  int? _selectedOption;
  bool _answered = false, _started = false;
  int _timeLeft = 1200;
  Timer? _timer;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );
  }

  void _generateQuestions() {
    final all = List<LessonContent>.from(GrammarQuestions.data);
    all.shuffle(Random());
    _questions = all.take(30).toList();
  }

  void _startTest() {
    setState(() => _started = true);
    _slideController.forward();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0)
        setState(() => _timeLeft--);
      else {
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

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      _slideController.reset();
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
      });
      _slideController.forward();
    } else
      _finish();
  }

  void _finish() {
    _timer?.cancel();
    GameService().addXP(_score * 8);
    final t = AppLocalizations.of(context)!;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExamResultScreen(
          title: t.grammarTest,
          score: _score,
          total: _questions.length,
          timeSpent: 1200 - _timeLeft,
          examType: 'grammar',
        ),
      ),
    );
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  String _typeLabel(String type, AppLocalizations t) {
    switch (type) {
      case 'fill':
        return t.fillBlank;
      case 'error':
        return t.findError;
      case 'correct':
        return t.correctSentence;
      default:
        return t.grammar;
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'fill':
        return _blue;
      case 'error':
        return _red;
      case 'correct':
        return _green;
      default:
        return _purple;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'fill':
        return Icons.edit_rounded;
      case 'error':
        return Icons.bug_report_rounded;
      case 'correct':
        return Icons.check_circle_outline;
      default:
        return Icons.school_rounded;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return _buildStartScreen();
    final t = AppLocalizations.of(context)!;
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
            Icon(
              Icons.timer_outlined,
              size: 20,
              color: _timeLeft < 120 ? _red : _purple,
            ),
            const SizedBox(width: 6),
            Text(
              _fmt(_timeLeft),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _timeLeft < 120 ? _red : Colors.white,
              ),
            ),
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
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: _border,
                  valueColor: const AlwaysStoppedAnimation(_purple),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t.questionOf(
                  (_currentIndex + 1).toString(),
                  _questions.length.toString(),
                ),
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: _card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: _border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _typeColor(
                                        q.type,
                                      ).withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _typeIcon(q.type),
                                          size: 14,
                                          color: _typeColor(q.type),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _typeLabel(q.type, t),
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: _typeColor(q.type),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '$_score ✓',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _green.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                q.question,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  height: 1.7,
                                ),
                                textDirection: TextDirection.ltr,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...List.generate(q.options.length, (i) {
                          final isCorrect = i == q.correctIndex;
                          final isSelected = _selectedOption == i;
                          Color bg = _card, bdr = _border, txt = Colors.white;
                          IconData? trailingIcon;
                          Color iconC = Colors.transparent;
                          if (_answered) {
                            if (isCorrect) {
                              bg = _green.withValues(alpha: 0.15);
                              bdr = _green;
                              trailingIcon = Icons.check_circle_rounded;
                              iconC = _green;
                            } else if (isSelected && !isCorrect) {
                              bg = _red.withValues(alpha: 0.15);
                              bdr = _red;
                              trailingIcon = Icons.cancel_rounded;
                              iconC = _red;
                            } else
                              txt = Colors.white.withValues(alpha: 0.3);
                          } else if (isSelected)
                            bdr = _purple;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _selectOption(i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: bdr, width: 1.5),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: _answered && isCorrect
                                            ? _green.withValues(alpha: 0.2)
                                            : Colors.white.withValues(
                                                alpha: 0.05,
                                              ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        String.fromCharCode(65 + i),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: _answered && isCorrect
                                              ? _green
                                              : Colors.white.withValues(
                                                  alpha: 0.5,
                                                ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        q.options[i],
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: txt,
                                        ),
                                        textDirection: TextDirection.ltr,
                                      ),
                                    ),
                                    if (trailingIcon != null)
                                      Icon(
                                        trailingIcon,
                                        color: iconC,
                                        size: 22,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        if (_answered && q.explanation != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _purple.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _purple.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  color: _yellow,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    q.explanation!,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white.withValues(
                                        alpha: 0.7,
                                      ),
                                      height: 1.5,
                                    ),
                                    textDirection: TextDirection.ltr,
                                  ),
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
              if (_answered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentIndex < _questions.length - 1
                            ? t.nextQuestion
                            : t.showResult,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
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
    final t = AppLocalizations.of(context)!;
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_purple, Color(0xFF9C27B0)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _purple.withValues(alpha: 0.4),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.spellcheck_rounded,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  t.grammarTest,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${t.thirtyQuestions} • ${t.twentyMinutes}\n${t.allLevels}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withValues(alpha: 0.5),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      _typeBadgeRow(
                        Icons.edit_rounded,
                        t.fillBlank,
                        'Fill in the blank',
                        _blue,
                      ),
                      const SizedBox(height: 10),
                      _typeBadgeRow(
                        Icons.bug_report_rounded,
                        t.findError,
                        'Find the error',
                        _red,
                      ),
                      const SizedBox(height: 10),
                      _typeBadgeRow(
                        Icons.check_circle_outline,
                        t.correctSentence,
                        'Correct sentence',
                        _green,
                      ),
                      Divider(color: _border, height: 24),
                      _typeBadgeRow(
                        Icons.trending_up,
                        t.levels,
                        'A1 → B2',
                        _purple,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _startTest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      t.startTestEmoji,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeBadgeRow(IconData icon, String label, String sub, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showExitDialog() {
    final t = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: _card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            t.exitExam,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          content: Text(
            t.loseProgress,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                t.continueBtn,
                style: const TextStyle(color: _purple),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: Text(t.leave, style: const TextStyle(color: _red)),
            ),
          ],
        ),
      ),
    );
  }
}
