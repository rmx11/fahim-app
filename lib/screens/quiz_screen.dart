import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../l10n/app_localizations.dart';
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
  final AudioPlayer _ap = AudioPlayer();
  final GameService _gs = GameService();
  final Random _rng = Random();
  int _cur = 0, _correct = 0, _total = 0;
  String? _sel;
  bool _ans = false, _done = false;
  List<Map<String, dynamic>> _questions = [];
  late AnimationController _shakeC, _scaleC, _slideC;
  late Animation<double> _shakeA, _scaleA;

  @override
  void initState() {
    super.initState();
    _gen();
    _shakeC = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeA = Tween<double>(
      begin: 0,
      end: 10,
    ).animate(CurvedAnimation(parent: _shakeC, curve: Curves.elasticIn));
    _scaleC = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _scaleA = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(parent: _scaleC, curve: Curves.elasticOut));
    _slideC = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _ap.dispose();
    _shakeC.dispose();
    _scaleC.dispose();
    _slideC.dispose();
    super.dispose();
  }

  void _gen() {
    final words = List<Word>.from(widget.words)..shuffle(_rng);
    for (var w in words) {
      final wr = widget.words.where((x) => x.english != w.english).toList()
        ..shuffle(_rng);
      final opts = [w.arabic, ...wr.take(3).map((x) => x.arabic)]
        ..shuffle(_rng);
      _questions.add({
        'type': 'en_to_ar',
        'question': w.english,
        'correct': w.arabic,
        'options': opts,
        'audioFile': w.audioFile,
      });
      final wr2 = widget.words.where((x) => x.arabic != w.arabic).toList()
        ..shuffle(_rng);
      final opts2 = [w.english, ...wr2.take(3).map((x) => x.english)]
        ..shuffle(_rng);
      _questions.add({
        'type': 'ar_to_en',
        'question': w.arabic,
        'correct': w.english,
        'options': opts2,
        'audioFile': w.audioFile,
      });
    }
    _questions.shuffle(_rng);
    _total = _questions.length > 10 ? 10 : _questions.length;
    _questions = _questions.take(_total).toList();
  }

  void _check(String a) {
    if (_ans) return;
    final ok = a == _questions[_cur]['correct'];
    setState(() {
      _sel = a;
      _ans = true;
      if (ok) {
        _correct++;
        _scaleC.forward().then((_) => _scaleC.reverse());
      } else
        _shakeC.forward().then((_) => _shakeC.reset());
    });
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (_cur < _total - 1)
        setState(() {
          _cur++;
          _sel = null;
          _ans = false;
        });
      else
        _finish();
    });
  }

  Future<void> _finish() async {
    await _gs.addXP(_correct * 10);
    await _gs.addWordsLearned(widget.words.length);
    await _gs.completeLesson(widget.lesson.id);
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (_done) return _result(t);
    final q = _questions[_cur];
    final p = (_cur + 1) / _total;
    final enAr = q['type'] == 'en_to_ar';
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
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_cur + 1}',
              style: const TextStyle(
                color: Color(0xFF1B6B4A),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              ' / $_total',
              style: const TextStyle(color: Color(0xFF888888), fontSize: 16),
            ),
          ],
        ),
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
                const Text('✅ ', style: TextStyle(fontSize: 14)),
                Text(
                  '$_correct',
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
                tween: Tween(begin: 0, end: p),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                builder: (_, v, __) => LinearProgressIndicator(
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
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        enAr ? t.whatDoesItMean : t.whatInEnglish,
                        style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                      ),
                    ),
                    const SizedBox(height: 20),
                    AnimatedBuilder(
                      animation: _shakeA,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(
                          _shakeC.isAnimating
                              ? sin(_shakeA.value * pi * 3) * 5
                              : 0,
                          0,
                        ),
                        child: child,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 24,
                          horizontal: 20,
                        ),
                        decoration: BoxDecoration(
                          color: _ans
                              ? (_sel == q['correct']
                                    ? const Color(0xFFE8F5EE)
                                    : const Color(0xFFFFEBEE))
                              : const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _ans
                                ? (_sel == q['correct']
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
                            if (enAr) ...[
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: () async {
                                  try {
                                    await _ap.setAsset(
                                      'assets/audio/${q['audioFile']}.wav',
                                    );
                                    await _ap.play();
                                  } catch (_) {}
                                },
                                icon: const Icon(
                                  Icons.volume_up,
                                  color: Color(0xFF1B6B4A),
                                  size: 28,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ...List.generate((q['options'] as List).length, (i) {
                      final opt = q['options'][i] as String;
                      final isC = opt == q['correct'];
                      final isSel = opt == _sel;
                      Color bg = Colors.white,
                          bdr = Colors.grey[300]!,
                          txt = const Color(0xFF1A1A1A);
                      IconData? icon;
                      if (_ans) {
                        if (isC) {
                          bg = const Color(0xFFE8F5EE);
                          bdr = const Color(0xFF1B6B4A);
                          txt = const Color(0xFF1B6B4A);
                          icon = Icons.check_circle_rounded;
                        } else if (isSel && !isC) {
                          bg = const Color(0xFFFFEBEE);
                          bdr = Colors.red;
                          txt = Colors.red;
                          icon = Icons.cancel_rounded;
                        }
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: OutlinedButton(
                            onPressed: () => _check(opt),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: bg,
                              side: BorderSide(color: bdr, width: 2),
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
                                    child: Icon(icon, color: txt, size: 22),
                                  ),
                                Text(
                                  opt,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: txt,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _result(AppLocalizations t) {
    final pct = (_correct / _total * 100).round();
    final xp = _correct * 10;
    final passed = pct >= 60;
    final stars = pct >= 90 ? 3 : (pct >= 70 ? 2 : (pct >= 60 ? 1 : 0));
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 600 + (i * 300)),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) => Transform.scale(
                      scale: v,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 60,
                          color: i < stars
                              ? const Color(0xFFFFB800)
                              : Colors.grey[300],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(passed ? '🎉' : '💪', style: const TextStyle(fontSize: 70)),
              const SizedBox(height: 20),
              Text(
                passed ? t.wellDone : t.tryAgain,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                passed
                    ? t.completedLessonSuccess(widget.lesson.titleEn)
                    : t.needToReview,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  _statCard('💯', '$pct%', t.percentage),
                  const SizedBox(width: 12),
                  _statCard('✅', '$_correct/$_total', t.correctLabel),
                  const SizedBox(width: 12),
                  _statCard('⭐', '+$xp', 'XP'),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B6B4A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    t.backToMain,
                    style: const TextStyle(
                      fontSize: 18,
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

  Widget _statCard(String e, String v, String l) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(e, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            v,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B6B4A),
            ),
          ),
          const SizedBox(height: 4),
          Text(l, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ],
      ),
    ),
  );
}
