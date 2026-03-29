import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../data/lesson_data.dart';
import '../models/lesson.dart';
import '../services/game_service.dart';

class LessonScreen extends StatefulWidget {
  final String levelId;
  final int lessonIndex;
  final Lesson lesson;

  const LessonScreen({
    super.key,
    required this.levelId,
    required this.lessonIndex,
    required this.lesson,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _isCorrect = false;
  int _correctCount = 0;
  bool _lessonComplete = false;
  bool _questionRevealed = false;
  final TextEditingController _typeController = TextEditingController();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late List<LessonContent> _shuffledContent;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final GameService _gameService = GameService();

  @override
  void initState() {
    super.initState();
    _shuffledContent = List<LessonContent>.from(
        LessonData.contentForLesson(widget.lesson.id))..shuffle();

    _animController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) => _autoPlayAudio());
  }

  @override
  void dispose() {
    _animController.dispose();
    _audioPlayer.dispose();
    _typeController.dispose();
    super.dispose();
  }

  List<LessonContent> get _content => _shuffledContent;
  bool get _hasContent => _content.isNotEmpty;

  Future<void> _autoPlayAudio() async {
    if (!_hasContent) return;
    final content = _content[_currentStep];
    if (content.audioFile == null) return;
    try {
      await _audioPlayer.stop();
      String audioPath = 'assets/audio/${content.audioFile}';
      if (content.audioFile!.startsWith('q_A2_')) {
        audioPath = 'assets/audio_a2/${content.audioFile}';
      } else if (content.audioFile!.startsWith('q_B1_')) {
        audioPath = 'assets/audio_b1/${content.audioFile}';
      }
      await _audioPlayer.setAsset(audioPath);
      await _audioPlayer.play();
    } catch (e) {}
  }

  Future<void> _replayAudio() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.play();
    } catch (e) {}
  }

  void _revealQuestion() => setState(() => _questionRevealed = true);

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      _answered = true;
      _isCorrect = index == _content[_currentStep].correctIndex;
      if (_isCorrect) _correctCount++;
      _questionRevealed = true;
    });
  }

  void _submitTrueFalse(bool value) {
    if (_answered) return;
    final content = _content[_currentStep];
    setState(() {
      _answered = true;
      _isCorrect = value == content.trueFalseAnswer;
      if (_isCorrect) _correctCount++;
      _questionRevealed = true;
    });
  }

  void _submitTypedAnswer() {
    if (_answered) return;
    final content = _content[_currentStep];
    final typed = _typeController.text.trim().toLowerCase();
    final correct = (content.correctText ?? '').toLowerCase();
    setState(() {
      _answered = true;
      _isCorrect = typed == correct;
      if (_isCorrect) _correctCount++;
      _questionRevealed = true;
    });
  }

  void _nextStep() {
    _audioPlayer.stop();
    if (_currentStep < _content.length - 1) {
      _animController.reset();
      setState(() {
        _currentStep++;
        _selectedOption = null;
        _answered = false;
        _isCorrect = false;
        _questionRevealed = false;
        _typeController.clear();
      });
      _animController.forward();
      Future.delayed(const Duration(milliseconds: 300), () => _autoPlayAudio());
    } else {
      _completeLesson();
    }
  }

  Future<void> _completeLesson() async {
    await _gameService.completeLesson(widget.lesson.id);
    await _gameService.addXP(15);
    await _gameService.addWordsLearned(_correctCount);
    setState(() => _lessonComplete = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_lessonComplete) return _buildCompletionScreen(context);
    if (!_hasContent) return _buildPlaceholder(context);

    final content = _content[_currentStep];
    final progressValue = (_currentStep + 1) / _content.length;
    final hasAudio = content.audioFile != null;

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F1829),
        elevation: 0,
        title: Text('${_currentStep + 1} / ${_content.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => _showExitDialog(context)),
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 12, right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFF0D9B5C).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Text('✅ ', style: TextStyle(fontSize: 14)),
              Text('$_correctCount', style: const TextStyle(color: Color(0xFF0D9B5C), fontWeight: FontWeight.bold, fontSize: 16)),
            ]),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0D9B5C)),
                ),
              ),
              const SizedBox(height: 16),
              FadeTransition(
                opacity: _fadeAnimation,
                child: hasAudio ? _buildAudioQuestion(content) : _buildTextQuestion(content),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildAnswerArea(content)),
              if (_answered) ...[
                if (content.explanation != null) _buildExplanation(content.explanation!),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      _currentStep < _content.length - 1
                          ? (_isCorrect ? 'ممتاز! التالي ➜' : 'التالي ➜')
                          : 'إنهاء الدرس',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnswerArea(LessonContent content) {
    switch (content.type) {
      case 'trueFalse':
        return _buildTrueFalseArea(content);
      case 'typeAnswer':
        return _buildTypeAnswerArea(content);
      default:
        return _buildMultipleChoiceArea(content);
    }
  }

  Widget _buildTrueFalseArea(LessonContent content) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Expanded(child: _trueFalseButton(true, '✅ صح', content)),
            const SizedBox(width: 14),
            Expanded(child: _trueFalseButton(false, '❌ غلط', content)),
          ],
        ),
        if (_answered) ...[
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _isCorrect
                  ? const Color(0xFF0D9B5C).withValues(alpha: 0.1)
                  : const Color(0xFFDC2626).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isCorrect
                    ? const Color(0xFF0D9B5C).withValues(alpha: 0.2)
                    : const Color(0xFFDC2626).withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              _isCorrect ? 'إجابة صحيحة! 🎉' : 'الإجابة الصحيحة: ${content.trueFalseAnswer! ? "صح ✅" : "غلط ❌"}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _trueFalseButton(bool value, String label, LessonContent content) {
    Color bg;
    Color border;

    if (!_answered) {
      bg = const Color(0xFF111827);
      border = const Color(0xFF1F2937);
    } else if (value == content.trueFalseAnswer) {
      bg = const Color(0xFF0D9B5C).withValues(alpha: 0.15);
      border = const Color(0xFF0D9B5C);
    } else {
      bg = const Color(0xFFDC2626).withValues(alpha: 0.08);
      border = const Color(0xFF1F2937);
    }

    return GestureDetector(
      onTap: () => _submitTrueFalse(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 100,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 2),
        ),
        child: Center(
          child: Text(label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: !_answered ? Colors.white : (value == content.trueFalseAnswer ? const Color(0xFF0D9B5C) : Colors.white.withValues(alpha: 0.3)))),
        ),
      ),
    );
  }

  Widget _buildTypeAnswerArea(LessonContent content) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _answered
                  ? (_isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626))
                  : const Color(0xFF1F2937),
              width: _answered ? 2 : 1,
            ),
          ),
          child: TextField(
            controller: _typeController,
            enabled: !_answered,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            enableSuggestions: false,
            autocorrect: false,
            style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'اكتب الإجابة...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 16),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            ),
            onSubmitted: (_) => _submitTypedAnswer(),
          ),
        ),
        const SizedBox(height: 14),
        if (!_answered)
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _typeController.text.trim().isEmpty ? null : _submitTypedAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF1F2937),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: const Text('تحقق ✓', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        if (_answered) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _isCorrect
                  ? const Color(0xFF0D9B5C).withValues(alpha: 0.1)
                  : const Color(0xFFDC2626).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isCorrect
                    ? const Color(0xFF0D9B5C).withValues(alpha: 0.2)
                    : const Color(0xFFDC2626).withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              children: [
                Text(
                  _isCorrect ? '🎉 صحيح!' : '❌ غلط!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626),
                  ),
                ),
                if (!_isCorrect) ...[
                  const SizedBox(height: 6),
                  Text(
                    'الإجابة الصحيحة: ${content.correctText}',
                    style: const TextStyle(fontSize: 15, color: Color(0xFF0D9B5C), fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildMultipleChoiceArea(LessonContent content) {
    return ListView.builder(
      itemCount: content.options.length,
      itemBuilder: (context, index) {
        final isCorrectOption = index == content.correctIndex;

        Color bgColor;
        Color borderColor;
        Color textColor;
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
        } else if (_selectedOption == index && !isCorrectOption) {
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
          onTap: () => _selectOption(index),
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
                    color: _answered && icon != null ? borderColor.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: _answered && icon != null
                        ? Icon(icon, color: textColor, size: 18)
                        : Text(String.fromCharCode(65 + index), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor.withValues(alpha: 0.5))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(content.options[index], style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textColor))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAudioQuestion(LessonContent content) {
    return Column(
      children: [
        _typeBadge(content.type),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _replayAudio,
              child: Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D9B5C),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: const Color(0xFF0D9B5C).withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 4))],
                ),
                child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 28),
              ),
            ),
            const SizedBox(width: 14),
            GestureDetector(
              onTap: () async {
                try {
                  await _audioPlayer.setSpeed(0.7);
                  await _audioPlayer.stop();
                  await _audioPlayer.seek(Duration.zero);
                  await _audioPlayer.play();
                  await Future.delayed(const Duration(seconds: 3));
                  await _audioPlayer.setSpeed(1.0);
                } catch (e) {}
              },
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0D9B5C).withValues(alpha: 0.25)),
                ),
                child: const Icon(Icons.slow_motion_video_rounded, color: Color(0xFF0D9B5C), size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('اسمع واختر 🎧', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.25))),
        const SizedBox(height: 10),
        if (_questionRevealed || _answered)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Text(content.question, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.6), height: 1.3)),
          )
        else
          GestureDetector(
            onTap: _revealQuestion,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.visibility_outlined, size: 14, color: Colors.white.withValues(alpha: 0.25)),
                  const SizedBox(width: 6),
                  Text('اعرض السؤال', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.25))),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTextQuestion(LessonContent content) {
    return Column(
      children: [
        _typeBadge(content.type),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Text(content.question, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4)),
        ),
      ],
    );
  }

  Widget _typeBadge(String type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(14)),
      child: Text(_getTypeLabel(type), style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.35))),
    );
  }

  Widget _buildExplanation(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D9B5C).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF0D9B5C).withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          const Text('💡', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6)))),
        ],
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'fill': return '✏️ أكمل الفراغ';
      case 'correct': return '✅ اختر الصحيحة';
      case 'situation': return '🎭 وش تقول؟';
      case 'meaning': return '📖 معنى الكلمة';
      case 'error': return '🔍 صحح الغلط';
      case 'trueFalse': return '⚡ صح أو غلط';
      case 'typeAnswer': return '⌨️ اكتب الإجابة';
      default: return '❓ سؤال';
    }
  }

  Widget _buildCompletionScreen(BuildContext context) {
    final pct = (_correctCount / _content.length * 100).round();
    final stars = pct >= 90 ? 3 : (pct >= 70 ? 2 : (pct >= 50 ? 1 : 0));

    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) => TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 600 + (i * 300)),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) => Transform.scale(
                      scale: value,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                          size: 50,
                          color: i < stars ? const Color(0xFFFFB800) : Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  )),
                ),
                const SizedBox(height: 24),
                Text(pct >= 50 ? '🎉' : '💪', style: const TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  pct >= 80 ? 'ممتاز!' : pct >= 50 ? 'أحسنت!' : 'حاول مرة ثانية',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _statBox('📊', '$pct%', 'النسبة'),
                    const SizedBox(width: 12),
                    _statBox('✅', '$_correctCount/${_content.length}', 'صحيح'),
                    const SizedBox(width: 12),
                    _statBox('⭐', '+15', 'XP'),
                  ],
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D9B5C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text('الرجوع 🏠', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D9B5C))),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.4))),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F1829)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🛠️', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            const Text('قريباً', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9B5C)),
              child: const Text('رجوع', style: TextStyle(color: Colors.white)),
            ),
          ],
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
