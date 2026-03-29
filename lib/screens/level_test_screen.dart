import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../data/lesson_data.dart';
import '../services/game_service.dart';

class LevelTestScreen extends StatefulWidget {
  final String levelId;
  const LevelTestScreen({super.key, required this.levelId});

  @override
  State<LevelTestScreen> createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> with TickerProviderStateMixin {
  late List<TestQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _isCorrect = false;
  int _score = 0;
  String _state = 'intro';
  bool _passed = false;
  final GameService _gameService = GameService();

  late AnimationController _chestController;
  late Animation<double> _chestOpenAnimation;
  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _questions = List<TestQuestion>.from(LessonData.testForLevel(widget.levelId))..shuffle();

    _chestController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);
    _chestOpenAnimation = CurvedAnimation(parent: _chestController, curve: Curves.easeOutBack);
    _sparkleController = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);
  }

  @override
  void dispose() {
    _chestController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  int get _passingScore => (_questions.length * 0.8).ceil();

  void _startTest() => setState(() => _state = 'quiz');

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      _isCorrect = index == _questions[_currentIndex].correctIndex;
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
    } else {
      _finishTest();
    }
  }

  Future<void> _finishTest() async {
    _passed = _score >= _passingScore;
    if (_passed) {
      await _gameService.addXP(100);
      _chestController.forward();
      _sparkleController.repeat();
    }
    setState(() => _state = 'result');
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case 'intro': return _buildIntro(context);
      case 'quiz': return _buildQuiz(context);
      case 'result': return _buildResult(context);
      default: return const SizedBox();
    }
  }

  // ═══════════════════════════════════════════════
  //  INTRO
  // ═══════════════════════════════════════════════
  Widget _buildIntro(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Treasure chest
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)]),
                      boxShadow: [BoxShadow(color: Colors.amber.withValues(alpha: 0.3), blurRadius: 24, spreadRadius: 6)],
                    ),
                    child: const Center(child: Text('📦', style: TextStyle(fontSize: 60))),
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  'اختبار ${widget.levelId}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  LessonData.levelName(widget.levelId),
                  style: TextStyle(fontSize: 16, color: Colors.white.withValues(alpha: 0.4), fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 24),

                // Falcon
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFB800).withValues(alpha: 0.15)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🦅', style: TextStyle(fontSize: 28)),
                      SizedBox(width: 10),
                      Text('جاهز للتحدي؟ أنا واثق فيك! 🔥', style: TextStyle(fontSize: 14, color: Color(0xFFFFB800), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1F2937)),
                  ),
                  child: Column(
                    children: [
                      _infoRow('📝', '${_questions.length} أسئلة'),
                      const SizedBox(height: 10),
                      _infoRow('✅', 'تحتاج $_passingScore إجابات صحيحة'),
                      const SizedBox(height: 10),
                      _infoRow('⭐', '+100 XP عند النجاح'),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Start
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _startTest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8F00),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      elevation: 0,
                    ),
                    child: const Text('افتح الصندوق! 🗝️', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),

                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('لاحقاً', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.7))),
      ],
    );
  }

  // ═══════════════════════════════════════════════
  //  QUIZ
  // ═══════════════════════════════════════════════
  Widget _buildQuiz(BuildContext context) {
    final question = _questions[_currentIndex];
    final progressValue = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1829),
        elevation: 0,
        title: Text('اختبار ${widget.levelId}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => _showExitDialog(context)),
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 12, right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFFF8F00).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Text('⭐ ', style: TextStyle(fontSize: 14)),
              Text('$_score/$_passingScore', style: TextStyle(color: _score >= _passingScore ? const Color(0xFF0D9B5C) : const Color(0xFFFF8F00), fontWeight: FontWeight.bold, fontSize: 14)),
            ]),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Progress
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF8F00)),
                ),
              ),
              const SizedBox(height: 6),
              Text('${_currentIndex + 1} / ${_questions.length}', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.3))),

              const SizedBox(height: 28),

              // Question
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                ),
                child: Text(
                  question.question,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4),
                ),
              ),

              const SizedBox(height: 24),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: question.options.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedOption == index;
                    final isCorrectOption = index == question.correctIndex;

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
                            Expanded(child: Text(question.options[index], style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textColor))),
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
                      _currentIndex < _questions.length - 1 ? 'السؤال التالي ➜' : 'إنهاء الاختبار',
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
  Widget _buildResult(BuildContext context) {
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
                  // Trophy animation
                  AnimatedBuilder(
                    animation: _chestOpenAnimation,
                    builder: (context, child) => Transform.scale(
                      scale: 0.5 + (_chestOpenAnimation.value * 0.5),
                      child: Opacity(opacity: _chestOpenAnimation.value, child: child),
                    ),
                    child: SizedBox(
                      width: 200, height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 90)),
                          ...List.generate(8, (i) {
                            final angle = (i / 8) * 2 * math.pi;
                            return AnimatedBuilder(
                              animation: _sparkleController,
                              builder: (context, child) {
                                final progress = (_sparkleController.value + i / 8) % 1.0;
                                final radius = 60 + progress * 40;
                                return Positioned(
                                  left: 100 + radius * math.cos(angle + progress * math.pi),
                                  top: 100 + radius * math.sin(angle + progress * math.pi),
                                  child: Opacity(opacity: 1 - progress, child: const Text('✨', style: TextStyle(fontSize: 16))),
                                );
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text('مبروك! 🎉', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFFFFB800))),
                  const SizedBox(height: 8),
                  Text(
                    'اجتزت اختبار ${LessonData.levelName(widget.levelId)}!',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                  const SizedBox(height: 20),

                  // Score
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8F00).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFF8F00).withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      children: [
                        Text('$_score / ${_questions.length}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFFFFB800))),
                        Text('إجابة صحيحة', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.5))),
                        const SizedBox(height: 10),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('⭐', style: TextStyle(fontSize: 20)),
                            SizedBox(width: 4),
                            Text('+100 XP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFFB800))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Failed
                  const Text('😔', style: TextStyle(fontSize: 70)),
                  const SizedBox(height: 20),
                  const Text('لم تنجح هذه المرة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF1F2937)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🦅', style: TextStyle(fontSize: 24)),
                        SizedBox(width: 8),
                        Text('لا تحزن! حاول مرة ثانية! 💪', style: TextStyle(fontSize: 14, color: Color(0xFFFFB800), fontWeight: FontWeight.w600)),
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
                        Text('$_score / ${_questions.length}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
                        Text('تحتاج $_passingScore للنجاح', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.4))),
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
                      backgroundColor: _passed ? const Color(0xFF0D9B5C) : const Color(0xFF1F2937),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(_passed ? 'المتابعة 🚀' : 'العودة للمراجعة', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                    child: const Text('إعادة الاختبار 🔄', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFFFFB800))),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111827),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('هل تريد الخروج؟', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        content: Text('سيضيع تقدمك', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إكمال', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0D9B5C)))),
          TextButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context); }, child: const Text('خروج', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
