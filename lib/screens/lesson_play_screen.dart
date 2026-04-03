import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../l10n/app_localizations.dart';
import '../models/lesson.dart';
import '../models/word.dart';
import '../data/lesson_data.dart';
import 'quiz_screen.dart';

class LessonPlayScreen extends StatefulWidget {
  final Lesson lesson;
  const LessonPlayScreen({super.key, required this.lesson});
  @override
  State<LessonPlayScreen> createState() => _LessonPlayScreenState();
}

class _LessonPlayScreenState extends State<LessonPlayScreen>
    with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _currentIndex = 0;
  bool _showArabic = false, _isPlaying = false;
  List<Word> _words = [];
  late AnimationController _fadeController, _bounceController;
  late Animation<double> _fadeAnimation, _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _words = LessonData.lessonWords[widget.lesson.id] ?? [];
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _fadeController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _playAudio() async {
    if (_isPlaying) return;
    try {
      setState(() => _isPlaying = true);
      _bounceController.forward().then((_) => _bounceController.reverse());
      await _audioPlayer.setAsset(
        'assets/audio/${_words[_currentIndex].audioFile}.wav',
      );
      await _audioPlayer.play();
      setState(() => _isPlaying = false);
    } catch (_) {
      setState(() => _isPlaying = false);
    }
  }

  void _next() {
    if (_currentIndex < _words.length - 1) {
      _fadeController.reverse().then((_) {
        setState(() {
          _currentIndex++;
          _showArabic = false;
        });
        _fadeController.forward();
      });
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (c, a, s) =>
              QuizScreen(lesson: widget.lesson, words: _words),
          transitionsBuilder: (c, a, s, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: a, curve: Curves.easeInOut)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  void _previous() {
    if (_currentIndex > 0) {
      _fadeController.reverse().then((_) {
        setState(() {
          _currentIndex--;
          _showArabic = false;
        });
        _fadeController.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (_words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.lesson.titleAr)),
        body: Center(child: Text(t.noContent)),
      );
    }
    final word = _words[_currentIndex];
    final progress = (_currentIndex + 1) / _words.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF1A1A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${_currentIndex + 1} / ${_words.length}',
          style: const TextStyle(color: Color(0xFF888888), fontSize: 16),
        ),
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
                builder: (c, v, _) => LinearProgressIndicator(
                  value: v,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF1B6B4A),
                  ),
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 8,
                ),
              ),
            ),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 40,
                          horizontal: 24,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1B6B4A).withValues(alpha: 0.05),
                              const Color(0xFF1B6B4A).withValues(alpha: 0.02),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(
                              0xFF1B6B4A,
                            ).withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              word.english,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                word.pronunciation,
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[500],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      ScaleTransition(
                        scale: _bounceAnimation,
                        child: GestureDetector(
                          onTap: _playAudio,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: _isPlaying
                                  ? const Color(0xFF2E8B5E)
                                  : const Color(0xFF1B6B4A),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF1B6B4A,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              _isPlaying ? Icons.graphic_eq : Icons.volume_up,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      GestureDetector(
                        onTap: () => setState(() => _showArabic = !_showArabic),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: _showArabic
                                ? const Color(0xFFE8F5EE)
                                : const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _showArabic
                                  ? const Color(0xFF1B6B4A)
                                  : Colors.grey[300]!,
                              width: _showArabic ? 2 : 1,
                            ),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _showArabic ? word.arabic : t.tapToTranslate,
                              key: ValueKey(_showArabic),
                              style: TextStyle(
                                fontSize: _showArabic ? 28 : 16,
                                fontWeight: _showArabic
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _showArabic
                                    ? const Color(0xFF1B6B4A)
                                    : Colors.grey[500],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Row(
                children: [
                  if (_currentIndex > 0)
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: OutlinedButton.icon(
                          onPressed: _previous,
                          icon: const Icon(Icons.arrow_back_ios, size: 16),
                          label: Text(
                            t.previous,
                            style: const TextStyle(fontSize: 18),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF1B6B4A),
                            side: const BorderSide(color: Color(0xFF1B6B4A)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_currentIndex > 0) const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B6B4A),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentIndex < _words.length - 1
                                  ? t.next
                                  : t.startExamEmoji,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_currentIndex < _words.length - 1) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_ios, size: 16),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
