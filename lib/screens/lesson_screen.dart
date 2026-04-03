import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../l10n/app_localizations.dart';
import '../data/lesson_data.dart';
import '../models/lesson.dart';
import '../services/game_service.dart';

class LessonScreen extends StatefulWidget {
  final String levelId; final int lessonIndex; final Lesson lesson;
  const LessonScreen({super.key, required this.levelId, required this.lessonIndex, required this.lesson});
  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with SingleTickerProviderStateMixin {
  int _currentStep = 0; int? _selectedOption; bool _answered = false, _isCorrect = false, _lessonComplete = false, _questionRevealed = false;
  int _correctCount = 0;
  final TextEditingController _typeController = TextEditingController();
  late AnimationController _animController; late Animation<double> _fadeAnimation;
  late List<LessonContent> _shuffledContent;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final GameService _gameService = GameService();

  @override
  void initState() {
    super.initState();
    _shuffledContent = List<LessonContent>.from(LessonData.contentForLesson(widget.lesson.id))..shuffle();
    _animController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _animController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoPlayAudio());
  }

  @override
  void dispose() { _animController.dispose(); _audioPlayer.dispose(); _typeController.dispose(); super.dispose(); }

  List<LessonContent> get _content => _shuffledContent;
  bool get _hasContent => _content.isNotEmpty;

  Future<void> _autoPlayAudio() async {
    if (!_hasContent) return; final c = _content[_currentStep]; if (c.audioFile == null) return;
    try { await _audioPlayer.stop();
      String p = 'assets/audio/${c.audioFile}';
      if (c.audioFile!.startsWith('q_A2_')) p = 'assets/audio_a2/${c.audioFile}';
      else if (c.audioFile!.startsWith('q_B1_')) p = 'assets/audio_b1/${c.audioFile}';
      await _audioPlayer.setAsset(p); await _audioPlayer.play(); } catch (_) {}
  }

  Future<void> _replayAudio() async { try { await _audioPlayer.stop(); await _audioPlayer.seek(Duration.zero); await _audioPlayer.play(); } catch (_) {} }
  void _revealQuestion() => setState(() => _questionRevealed = true);

  void _selectOption(int i) { if (_answered) return;
    setState(() { _selectedOption = i; _answered = true; _isCorrect = i == _content[_currentStep].correctIndex; if (_isCorrect) _correctCount++; _questionRevealed = true; }); }

  void _submitTrueFalse(bool v) { if (_answered) return;
    setState(() { _answered = true; _isCorrect = v == _content[_currentStep].trueFalseAnswer; if (_isCorrect) _correctCount++; _questionRevealed = true; }); }

  void _submitTypedAnswer() { if (_answered) return;
    final typed = _typeController.text.trim().toLowerCase(); final correct = (_content[_currentStep].correctText ?? '').toLowerCase();
    setState(() { _answered = true; _isCorrect = typed == correct; if (_isCorrect) _correctCount++; _questionRevealed = true; }); }

  void _nextStep() { _audioPlayer.stop();
    if (_currentStep < _content.length - 1) { _animController.reset();
      setState(() { _currentStep++; _selectedOption = null; _answered = false; _isCorrect = false; _questionRevealed = false; _typeController.clear(); });
      _animController.forward(); Future.delayed(const Duration(milliseconds: 300), () => _autoPlayAudio());
    } else _completeLesson(); }

  Future<void> _completeLesson() async {
    await _gameService.completeLesson(widget.lesson.id); await _gameService.addXP(15); await _gameService.addWordsLearned(_correctCount);
    setState(() => _lessonComplete = true); }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (_lessonComplete) return _buildCompletionScreen(context, t);
    if (!_hasContent) return _buildPlaceholder(context, t);
    final c = _content[_currentStep]; final hasAudio = c.audioFile != null;

    return Scaffold(backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F1829), elevation: 0, centerTitle: true,
        title: Text('${_currentStep + 1} / ${_content.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => _showExitDialog(context, t)),
        actions: [Container(margin: const EdgeInsets.only(left: 12, right: 8), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFF0D9B5C).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
          child: Row(children: [const Text('✅ ', style: TextStyle(fontSize: 14)),
            Text('$_correctCount', style: const TextStyle(color: Color(0xFF0D9B5C), fontWeight: FontWeight.bold, fontSize: 16))]))]),
      body: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 20), child: Column(children: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
          value: (_currentStep + 1) / _content.length, minHeight: 6,
          backgroundColor: Colors.white.withValues(alpha: 0.06), valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0D9B5C)))),
        const SizedBox(height: 16),
        FadeTransition(opacity: _fadeAnimation, child: hasAudio ? _buildAudioQuestion(c, t) : _buildTextQuestion(c, t)),
        const SizedBox(height: 16),
        Expanded(child: _buildAnswerArea(c, t)),
        if (_answered) ...[
          if (c.explanation != null) _buildExplanation(c.explanation!),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, height: 52, child: ElevatedButton(onPressed: _nextStep,
            style: ElevatedButton.styleFrom(backgroundColor: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626),
              foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
            child: Text(_currentStep < _content.length - 1 ? (_isCorrect ? t.excellentNext : t.nextArrow) : t.finishLesson,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))))],
      ]))));
  }

  Widget _buildAnswerArea(LessonContent c, AppLocalizations t) {
    switch (c.type) { case 'trueFalse': return _buildTrueFalseArea(c, t); case 'typeAnswer': return _buildTypeAnswerArea(c, t); default: return _buildMultipleChoiceArea(c); } }

  Widget _buildTrueFalseArea(LessonContent c, AppLocalizations t) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Row(children: [
        Expanded(child: _tfBtn(true, t.trueAnswer, c)),
        const SizedBox(width: 14),
        Expanded(child: _tfBtn(false, t.falseAnswer, c)),
      ]),
      if (_answered) ...[const SizedBox(height: 20),
        Container(width: double.infinity, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: (_isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626)).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14), border: Border.all(color: (_isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626)).withValues(alpha: 0.2))),
          child: Text(_isCorrect ? t.correctAnswerMsg : '${t.theCorrectAnswer} ${c.trueFalseAnswer! ? t.trueAnswer : t.falseAnswer}',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
              color: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626))))],
    ]);
  }

  Widget _tfBtn(bool v, String label, LessonContent c) {
    Color bg = const Color(0xFF111827), border = const Color(0xFF1F2937);
    if (_answered) { if (v == c.trueFalseAnswer) { bg = const Color(0xFF0D9B5C).withValues(alpha: 0.15); border = const Color(0xFF0D9B5C); }
      else { bg = const Color(0xFFDC2626).withValues(alpha: 0.08); } }
    return GestureDetector(onTap: () => _submitTrueFalse(v), child: AnimatedContainer(duration: const Duration(milliseconds: 250), height: 100,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: border, width: 2)),
      child: Center(child: Text(label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
        color: !_answered ? Colors.white : (v == c.trueFalseAnswer ? const Color(0xFF0D9B5C) : Colors.white.withValues(alpha: 0.3)))))));
  }

  Widget _buildTypeAnswerArea(LessonContent c, AppLocalizations t) {
    return Column(children: [
      Container(decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _answered ? (_isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626)) : const Color(0xFF1F2937), width: _answered ? 2 : 1)),
        child: TextField(controller: _typeController, enabled: !_answered, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
          enableSuggestions: false, autocorrect: false, style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600),
          decoration: InputDecoration(hintText: t.writeAnswer, hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 16),
            border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18)), onSubmitted: (_) => _submitTypedAnswer())),
      const SizedBox(height: 14),
      if (!_answered) SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
        onPressed: _typeController.text.trim().isEmpty ? null : _submitTypedAnswer,
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF1F2937), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 0),
        child: Text(t.checkAnswer, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)))),
      if (_answered) Container(width: double.infinity, padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: (_isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626)).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14), border: Border.all(color: (_isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626)).withValues(alpha: 0.2))),
        child: Column(children: [
          Text(_isCorrect ? t.correctEmoji : t.wrongEmoji, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
            color: _isCorrect ? const Color(0xFF0D9B5C) : const Color(0xFFDC2626))),
          if (!_isCorrect) ...[const SizedBox(height: 6),
            Text('${t.theCorrectAnswer} ${c.correctText}', style: const TextStyle(fontSize: 15, color: Color(0xFF0D9B5C), fontWeight: FontWeight.w600))],
        ])),
    ]);
  }

  Widget _buildMultipleChoiceArea(LessonContent c) {
    return ListView.builder(itemCount: c.options.length, itemBuilder: (_, i) {
      final isC = i == c.correctIndex; Color bg, bdr, txt; IconData? icon;
      if (!_answered) { bg = const Color(0xFF111827); bdr = const Color(0xFF1F2937); txt = Colors.white; }
      else if (isC) { bg = const Color(0xFF0D9B5C).withValues(alpha: 0.12); bdr = const Color(0xFF0D9B5C); txt = const Color(0xFF0D9B5C); icon = Icons.check_circle_rounded; }
      else if (_selectedOption == i && !isC) { bg = const Color(0xFFDC2626).withValues(alpha: 0.08); bdr = const Color(0xFFDC2626); txt = const Color(0xFFDC2626); icon = Icons.cancel_rounded; }
      else { bg = const Color(0xFF111827); bdr = const Color(0xFF1F2937).withValues(alpha: 0.5); txt = Colors.white.withValues(alpha: 0.25); }
      return GestureDetector(onTap: () => _selectOption(i), child: AnimatedContainer(duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: bg, border: Border.all(color: bdr, width: 1.5), borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Container(width: 28, height: 28, decoration: BoxDecoration(
            color: _answered && icon != null ? bdr.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(8)),
            child: Center(child: _answered && icon != null ? Icon(icon, color: txt, size: 18)
                : Text(String.fromCharCode(65 + i), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: txt.withValues(alpha: 0.5))))),
          const SizedBox(width: 12),
          Expanded(child: Text(c.options[i], style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: txt))),
        ])));
    });
  }

  Widget _buildAudioQuestion(LessonContent c, AppLocalizations t) {
    return Column(children: [_typeBadge(c.type, t), const SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        GestureDetector(onTap: _replayAudio, child: Container(width: 60, height: 60,
          decoration: BoxDecoration(color: const Color(0xFF0D9B5C), shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: const Color(0xFF0D9B5C).withValues(alpha: 0.3), blurRadius: 14, offset: const Offset(0, 4))]),
          child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 28))),
        const SizedBox(width: 14),
        GestureDetector(onTap: () async { try { await _audioPlayer.setSpeed(0.7); await _audioPlayer.stop(); await _audioPlayer.seek(Duration.zero);
          await _audioPlayer.play(); await Future.delayed(const Duration(seconds: 3)); await _audioPlayer.setSpeed(1.0); } catch (_) {} },
          child: Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFF111827), shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0D9B5C).withValues(alpha: 0.25))),
            child: const Icon(Icons.slow_motion_video_rounded, color: Color(0xFF0D9B5C), size: 20))),
      ]),
      const SizedBox(height: 6),
      Text(t.listenAndChoose, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.25))),
      const SizedBox(height: 10),
      if (_questionRevealed || _answered) Container(width: double.infinity, padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06))),
        child: Text(c.question, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: 0.6), height: 1.3)))
      else GestureDetector(onTap: _revealQuestion, child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.visibility_outlined, size: 14, color: Colors.white.withValues(alpha: 0.25)), const SizedBox(width: 6),
          Text(t.showQuestion, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.25)))]))),
    ]);
  }

  Widget _buildTextQuestion(LessonContent c, AppLocalizations t) {
    return Column(children: [_typeBadge(c.type, t), const SizedBox(height: 14),
      Container(width: double.infinity, padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06))),
        child: Text(c.question, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white, height: 1.4)))]);
  }

  Widget _typeBadge(String type, AppLocalizations t) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(14)),
      child: Text(_getTypeLabel(type, t), style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.35))));
  }

  Widget _buildExplanation(String text) {
    return Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF0D9B5C).withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF0D9B5C).withValues(alpha: 0.15))),
      child: Row(children: [const Text('💡', style: TextStyle(fontSize: 16)), const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))))]));
  }

  String _getTypeLabel(String type, AppLocalizations t) {
    switch (type) { case 'fill': return t.typeFill; case 'correct': return t.typeCorrect; case 'situation': return t.typeSituation;
      case 'meaning': return t.typeMeaning; case 'error': return t.typeError; case 'trueFalse': return t.typeTrueFalse;
      case 'typeAnswer': return t.typeWrite; default: return t.typeQuestion; } }

  Widget _buildCompletionScreen(BuildContext context, AppLocalizations t) {
    final pct = (_correctCount / _content.length * 100).round();
    final stars = pct >= 90 ? 3 : (pct >= 70 ? 2 : (pct >= 50 ? 1 : 0));
    return Scaffold(backgroundColor: const Color(0xFF080E1A), body: SafeArea(child: Center(child: Padding(
      padding: const EdgeInsets.all(32), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0), duration: Duration(milliseconds: 600 + (i * 300)), curve: Curves.elasticOut,
          builder: (c, v, _) => Transform.scale(scale: v, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(i < stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 50,
              color: i < stars ? const Color(0xFFFFB800) : Colors.white.withValues(alpha: 0.12))))))),
        const SizedBox(height: 24),
        Text(pct >= 50 ? '🎉' : '💪', style: const TextStyle(fontSize: 60)),
        const SizedBox(height: 16),
        Text(pct >= 80 ? t.excellent : pct >= 50 ? t.wellDone : t.tryAgain,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 24),
        Row(children: [
          _statBox('📊', '$pct%', t.percentage), const SizedBox(width: 12),
          _statBox('✅', '$_correctCount/${_content.length}', t.correctLabel), const SizedBox(width: 12),
          _statBox('⭐', '+15', 'XP'),
        ]),
        const SizedBox(height: 40),
        SizedBox(width: double.infinity, height: 54, child: ElevatedButton(onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9B5C), foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 0),
          child: Text(t.goBack, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
      ])))));
  }

  Widget _statBox(String emoji, String value, String label) {
    return Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: const Color(0xFF111827), borderRadius: BorderRadius.circular(16)),
      child: Column(children: [Text(emoji, style: const TextStyle(fontSize: 22)), const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0D9B5C))),
        const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.4)))])));
  }

  Widget _buildPlaceholder(BuildContext context, AppLocalizations t) {
    return Scaffold(backgroundColor: const Color(0xFF080E1A),
      appBar: AppBar(backgroundColor: const Color(0xFF0F1829)),
      body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('🛠️', style: TextStyle(fontSize: 60)), const SizedBox(height: 16),
        Text(t.comingSoon, style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9B5C)),
          child: Text(t.back, style: const TextStyle(color: Colors.white))),
      ])));
  }

  void _showExitDialog(BuildContext context, AppLocalizations t) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF111827), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(t.wantToExit, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      content: Text(t.progressLost, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.5))),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.continueLesson, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0D9B5C)))),
        TextButton(onPressed: () { Navigator.pop(ctx); Navigator.pop(context); }, child: Text(t.leave, style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w600))),
      ]));
  }
}