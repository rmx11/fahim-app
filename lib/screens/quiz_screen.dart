import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/lesson.dart';
import '../models/word.dart';
import '../services/game_service.dart';

class QuizScreen extends StatefulWidget {
  final Lesson lesson;
  final List<Word> words;
  const QuizScreen({super.key, required this.lesson, required this.words});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final GameService _gameService = GameService();
  final Random _random = Random();

  int _currentQuestion = 0;
  int _correctAnswers = 0;
  int _totalQuestions = 0;
  String? _selectedAnswer;
  bool _answered = false;
  bool _quizFinished = false;
  List<Map<String, dynamic>> _questions = [];

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _generateQuestions();

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(0, 0))
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _shakeController.dispose();
    _scaleController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _generateQuestions() {
    final words = List<Word>.from(widget.words);
    words.shuffle(_random);

    for (var word in words) {
      final wrongAnswers = widget.words.where((w) => w.english != word.english).toList();
      wrongAnswers.shuffle(_random);
      final options = [word.arabic, ...wrongAnswers.take(3).map((w) => w.arabic)];
      options.shuffle(_random);

      _questions.add({
        'type': 'en_to_ar',
        'question': word.english,
        'correct': word.arabic,
        'options': options,
        'audioFile': word.audioFile,
      });

      final wrongAnswers2 = widget.words.where((w) => w.arabic != word.arabic).toList();
      wrongAnswers2.shuffle(_random);
      final options2 = [word.english, ...wrongAnswers2.take(3).map((w) => w.english)];
      options2.shuffle(_random);

      _questions.add({
        'type': 'ar_to_en',
        'question': word.arabic,
        'correct': word.english,
        'options': options2,
        'audioFile': word.audioFile,
      });
    }

    _questions.shuffle(_random);
    _totalQuestions = _questions.length > 10 ? 10 : _questions.length;
    _questions = _questions.take(_totalQuestions).toList();
  }

  Future<void> _playAudio(String audioFile) async {
    try {
      await _audioPlayer.setAsset('assets/audio/$audioFile.wav');
      await _audioPlayer.play();
    } catch (e) {
      // ignore
    }
  }

  void _checkAnswer(String answer) {
    if (_answered) return;

    final isCorrect = answer == _questions[_currentQuestion]['correct'];

    setState(() {
      _selectedAnswer = answer;
      _answered = true;
      if (isCorrect) {
        _correctAnswers++;
        _scaleController.forward().then((_) => _scaleController.reverse());
      } else {
        _shakeController.forward().then((_) => _shakeController.reset());
      }
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_currentQuestion < _totalQuestions - 1) {
        setState(() {
          _currentQuestion++;
          _selectedAnswer = null;
          _answered = false;
        });
      } else {
        _finishQuiz();
      }
    });
  }

  Future<void> _finishQuiz() async {
    final xpEarned = _correctAnswers * 10;
    await _gameService.addXP(xpEarned);
    await _gameService.addWordsLearned(widget.words.length);
    await _gameService.completeLesson(widget.lesson.id);
    setState(() => _quizFinished = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_quizFinished) return _buildResultScreen();

    final q = _questions[_currentQuestion];
    final progress = (_currentQuestion + 1) / _totalQuestions;
    final isEnToAr = q['type'] == 'en_to_ar';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_currentQuestion + 1}',
              style: const TextStyle(color: Color(0xFF1B6B4A), fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              ' / $_totalQuestions',
              style: const TextStyle(color: Color(0xFF888888), fontSize: 16),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('\u2705 ', style: TextStyle(fontSize: 14)),
                Text(
                  '$_correctAnswers',
                  style: const TextStyle(
                    color: Color(0xFF1B6B4A),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1B6B4A)),
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 8,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    // Question type label
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isEnToAr
                            ? '\u0648\u0634 \u0645\u0639\u0646\u0649 \u0647\u0627\u0644\u0643\u0644\u0645\u0629\u061F'
                            : '\u0648\u0634 \u0627\u0644\u0643\u0644\u0645\u0629 \u0628\u0627\u0644\u0625\u0646\u062C\u0644\u064A\u0632\u064A\u061F',
                        style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Question word with animation
                    AnimatedBuilder(
                      animation: _shakeAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            _shakeController.isAnimating
                                ? sin(_shakeAnimation.value * pi * 3) * 5
                                : 0,
                            0,
                          ),
                          child: child,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                        decoration: BoxDecoration(
                          color: _answered
                              ? (_selectedAnswer == q['correct']
                              ? const Color(0xFFE8F5EE)
                              : const Color(0xFFFFEBEE))
                              : const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _answered
                                ? (_selectedAnswer == q['correct']
                                ? const Color(0xFF1B6B4A)
                                : Colors.red)
                                : Colors.grey[200]!,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                q['question'],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                            ),
                            if (isEnToAr) ...[
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: () => _playAudio(q['audioFile']),
                                icon: const Icon(Icons.volume_up, color: Color(0xFF1B6B4A), size: 28),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Options
                    ...List.generate(
                      (q['options'] as List).length,
                          (index) {
                        final option = q['options'][index] as String;
                        final isCorrect = option == q['correct'];
                        final isSelected = option == _selectedAnswer;

                        Color bgColor = Colors.white;
                        Color borderColor = Colors.grey[300]!;
                        Color textColor = const Color(0xFF1A1A1A);
                        IconData? icon;

                        if (_answered) {
                          if (isCorrect) {
                            bgColor = const Color(0xFFE8F5EE);
                            borderColor = const Color(0xFF1B6B4A);
                            textColor = const Color(0xFF1B6B4A);
                            icon = Icons.check_circle_rounded;
                          } else if (isSelected && !isCorrect) {
                            bgColor = const Color(0xFFFFEBEE);
                            borderColor = Colors.red;
                            textColor = Colors.red;
                            icon = Icons.cancel_rounded;
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            child: SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: OutlinedButton(
                                onPressed: () => _checkAnswer(option),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: bgColor,
                                  side: BorderSide(color: borderColor, width: 2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (icon != null)
                                      Padding(
                                        padding: const EdgeInsets.only(right: 10),
                                        child: Icon(icon, color: textColor, size: 22),
                                      ),
                                    Text(
                                      option,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final percentage = (_correctAnswers / _totalQuestions * 100).round();
    final xpEarned = _correctAnswers * 10;
    final passed = percentage >= 60;
    final stars = percentage >= 90 ? 3 : (percentage >= 70 ? 2 : (percentage >= 60 ? 1 : 0));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Stars
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 600 + (index * 300)),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            index < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                            size: 60,
                            color: index < stars ? const Color(0xFFFFB800) : Colors.grey[300],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 24),

              // Emoji
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Text(
                  passed ? '\u{1F389}' : '\u{1F4AA}',
                  style: const TextStyle(fontSize: 70),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                passed ? '\u0623\u062D\u0633\u0646\u062A!' : '\u062D\u0627\u0648\u0644 \u0645\u0631\u0629 \u062B\u0627\u0646\u064A\u0629',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                passed
                    ? '\u0623\u0643\u0645\u0644\u062A \u062F\u0631\u0633 "${widget.lesson.titleEn}" \u0628\u0646\u062C\u0627\u062D!'
                    : '\u062A\u062D\u062A\u0627\u062C \u062A\u0631\u0627\u062C\u0639 \u0627\u0644\u0643\u0644\u0645\u0627\u062A',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),

              // Stats cards
              Row(
                children: [
                  _statCard('\u{1F4AF}', '$percentage%', '\u0627\u0644\u0646\u0633\u0628\u0629'),
                  const SizedBox(width: 12),
                  _statCard('\u2705', '$_correctAnswers/$_totalQuestions', '\u0635\u062D\u064A\u062D'),
                  const SizedBox(width: 12),
                  _statCard('\u2B50', '+$xpEarned', 'XP'),
                ],
              ),
              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B6B4A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    '\u0627\u0644\u0631\u062C\u0648\u0639 \u0644\u0644\u0631\u0626\u064A\u0633\u064A\u0629 \u{1F3E0}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B6B4A),
              ),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }
}
