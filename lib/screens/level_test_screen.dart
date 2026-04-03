import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../l10n/app_localizations.dart';
import '../data/lesson_data.dart';
import '../services/game_service.dart';

class LevelTestScreen extends StatefulWidget {
  final String levelId;
  const LevelTestScreen({super.key, required this.levelId});
  @override
  State<LevelTestScreen> createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen>
    with TickerProviderStateMixin {
  late List<TestQuestion> _questions;
  int _currentIndex = 0, _score = 0;
  int? _selectedOption;
  bool _answered = false, _isCorrect = false, _passed = false;
  String _state = 'intro';
  final GameService _gs = GameService();
  late AnimationController _chestController, _sparkleController;
  late Animation<double> _chestAnim;

  @override
  void initState() {
    super.initState();
    _questions = List<TestQuestion>.from(
      LessonData.testForLevel(widget.levelId),
    )..shuffle();
    _chestController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _chestAnim = CurvedAnimation(
      parent: _chestController,
      curve: Curves.easeOutBack,
    );
    _sparkleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _chestController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  int get _passingScore => (_questions.length * 0.8).ceil();
  void _startTest() => setState(() => _state = 'quiz');

  void _selectAnswer(int i) {
    if (_answered) return;
    setState(() {
      _selectedOption = i;
      _answered = true;
      _isCorrect = i == _questions[_currentIndex].correctIndex;
      if (_isCorrect) _score++;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
        _isCorrect = false;
      });
    } else
      _finishTest();
  }

  Future<void> _finishTest() async {
    _passed = _score >= _passingScore;
    if (_passed) {
      await _gs.addXP(100);
      _chestController.forward();
      _sparkleController.repeat();
    }
    setState(() => _state = 'result');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    switch (_state) {
      case 'intro':
        return _buildIntro(t);
      case 'quiz':
        return _buildQuiz(t);
      case 'result':
        return _buildResult(t);
      default:
        return const SizedBox();
    }
  }

  Widget _buildIntro(AppLocalizations t) {
    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (c, s, child) =>
                      Transform.scale(scale: s, child: child),
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.3),
                          blurRadius: 24,
                          spreadRadius: 6,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('📦', style: TextStyle(fontSize: 60)),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  t.testOf(widget.levelId),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  LessonData.levelName(widget.levelId),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFFB800).withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🦅', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 10),
                      Text(
                        t.readyForChallenge,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFFFFB800),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1F2937)),
                  ),
                  child: Column(
                    children: [
                      _infoRow(
                        '📝',
                        t.questionsLabel(_questions.length.toString()),
                      ),
                      const SizedBox(height: 10),
                      _infoRow('✅', t.needCorrect(_passingScore.toString())),
                      const SizedBox(height: 10),
                      _infoRow('⭐', t.xpOnSuccess),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _startTest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8F00),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      t.openChest,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    t.later,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontWeight: FontWeight.w600,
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

  Widget _infoRow(String e, String txt) => Row(
    children: [
      Text(e, style: const TextStyle(fontSize: 18)),
      const SizedBox(width: 10),
      Text(
        txt,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: 0.7),
        ),
      ),
    ],
  );

  Widget _buildQuiz(AppLocalizations t) {
    final q = _questions[_currentIndex];
    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1829),
        elevation: 0,
        centerTitle: true,
        title: Text(
          t.testOf(widget.levelId),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => _showExitDialog(t),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 12, right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFF8F00).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('⭐ ', style: TextStyle(fontSize: 14)),
                Text(
                  '$_score/$_passingScore',
                  style: TextStyle(
                    color: _score >= _passingScore
                        ? const Color(0xFF0D9B5C)
                        : const Color(0xFFFF8F00),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_currentIndex + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFFFF8F00),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_currentIndex + 1} / ${_questions.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Text(
                  q.question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: q.options.length,
                  itemBuilder: (_, i) {
                    final sel = _selectedOption == i;
                    final isC = i == q.correctIndex;
                    Color bg, bdr, txt;
                    IconData? icon;
                    if (!_answered) {
                      bg = const Color(0xFF111827);
                      bdr = const Color(0xFF1F2937);
                      txt = Colors.white;
                    } else if (isC) {
                      bg = const Color(0xFF0D9B5C).withValues(alpha: 0.12);
                      bdr = const Color(0xFF0D9B5C);
                      txt = const Color(0xFF0D9B5C);
                      icon = Icons.check_circle_rounded;
                    } else if (sel) {
                      bg = const Color(0xFFDC2626).withValues(alpha: 0.08);
                      bdr = const Color(0xFFDC2626);
                      txt = const Color(0xFFDC2626);
                      icon = Icons.cancel_rounded;
                    } else {
                      bg = const Color(0xFF111827);
                      bdr = const Color(0xFF1F2937).withValues(alpha: 0.5);
                      txt = Colors.white.withValues(alpha: 0.25);
                    }
                    return GestureDetector(
                      onTap: () => _selectAnswer(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          border: Border.all(color: bdr, width: 1.5),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: icon != null
                                    ? bdr.withValues(alpha: 0.15)
                                    : Colors.white.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: icon != null
                                    ? Icon(icon, color: txt, size: 18)
                                    : Text(
                                        String.fromCharCode(65 + i),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: txt.withValues(alpha: 0.5),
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
                                  fontWeight: FontWeight.w500,
                                  color: txt,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_answered)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCorrect
                          ? const Color(0xFF0D9B5C)
                          : const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _currentIndex < _questions.length - 1
                          ? t.nextQuestionArrow
                          : t.finishExam,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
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

  Widget _buildResult(AppLocalizations t) {
    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_passed) ...[
                  AnimatedBuilder(
                    animation: _chestAnim,
                    builder: (c, child) => Transform.scale(
                      scale: 0.5 + (_chestAnim.value * 0.5),
                      child: Opacity(opacity: _chestAnim.value, child: child),
                    ),
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 90)),
                          ...List.generate(8, (i) {
                            final angle = (i / 8) * 2 * math.pi;
                            return AnimatedBuilder(
                              animation: _sparkleController,
                              builder: (c, _) {
                                final p =
                                    (_sparkleController.value + i / 8) % 1.0;
                                final r = 60 + p * 40;
                                return Positioned(
                                  left: 100 + r * math.cos(angle + p * math.pi),
                                  top: 100 + r * math.sin(angle + p * math.pi),
                                  child: Opacity(
                                    opacity: 1 - p,
                                    child: const Text(
                                      '✨',
                                      style: TextStyle(fontSize: 16),
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    t.congratulations,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFFB800),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.passedTestOf(LessonData.levelName(widget.levelId)),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8F00).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFF8F00).withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$_score / ${_questions.length}',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFB800),
                          ),
                        ),
                        Text(
                          t.correctAnswersLabel,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('⭐', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 4),
                            const Text(
                              '+100 XP',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFB800),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const Text('😔', style: TextStyle(fontSize: 70)),
                  const SizedBox(height: 20),
                  Text(
                    t.didNotPass,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF1F2937)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🦅', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 8),
                        Text(
                          t.dontBeSad,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFFFFB800),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF1F2937)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$_score / ${_questions.length}',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          t.needToPass(_passingScore.toString()),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _passed
                          ? const Color(0xFF0D9B5C)
                          : const Color(0xFF1F2937),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _passed ? t.continueRocket : t.backToReview,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (!_passed) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _state = 'intro';
                        _currentIndex = 0;
                        _selectedOption = null;
                        _answered = false;
                        _score = 0;
                        _questions.shuffle();
                      });
                    },
                    child: Text(
                      t.retakeTest,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFFFFB800),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExitDialog(AppLocalizations t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t.wantToExit,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        content: Text(
          t.progressLost,
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              t.continueLesson,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D9B5C),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text(
              t.leave,
              style: const TextStyle(
                color: Color(0xFFDC2626),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
