// ============================================================
// Fahim App — IELTS Listening Test Screen
// Location: lib/screens/ielts_listening_test_screen.dart
// يستخدم just_audio مثل باقي التطبيق
// ════════════════════════════════════════════════════════════
// الملفات المطلوبة في assets/audio_ielts/:
//   section1.wav  ← محادثة يومية (Library Registration)
//   section2.wav  ← جولة جامعية (Campus Tour)
//   section3.wav  ← نقاش أكاديمي (Research Project)
//   section4.wav  ← محاضرة (Psychology of Decision-Making)
// ════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';
import '../data/ielts_data.dart';
import '../services/game_service.dart';
import 'exam_result_screen.dart';

class IeltsListeningTestScreen extends StatefulWidget {
  const IeltsListeningTestScreen({super.key});

  @override
  State<IeltsListeningTestScreen> createState() => _IeltsListeningTestScreenState();
}

class _IeltsListeningTestScreenState extends State<IeltsListeningTestScreen>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF080E1A);
  static const _card = Color(0xFF111827);
  static const _border = Color(0xFF1F2937);
  static const _green = Color(0xFF0D9B5C);
  static const _blue = Color(0xFF1565C0);
  static const _red = Color(0xFFDC2626);

  bool _started = false;
  int _currentSection = 1;
  int _timeLeft = 1800; // 30 دقيقة
  Timer? _timer;

  final Map<int, String> _answers = {};
  final Map<int, TextEditingController> _fillControllers = {};
  late TabController _tabController;

  // ── Audio (just_audio) ──
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _audioLoaded = false;
  bool _audioError = false;

  // مسارات الملفات الصوتية لكل قسم
  static const _audioFiles = {
    1: 'assets/audio_ielts/section1.wav',
    2: 'assets/audio_ielts/section2.wav',
    3: 'assets/audio_ielts/section3.wav',
    4: 'assets/audio_ielts/section4.wav',
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _currentSection = _tabController.index + 1);
        _loadSectionAudio(_tabController.index + 1);
      }
    });

    // تهيئة controllers لأسئلة fill_blank
    for (final q in ieltsListeningQuestions) {
      if (q.type == 'fill_blank') {
        _fillControllers[q.id] = TextEditingController();
      }
    }

    // استمع لحالة المشغل
    _audioPlayer.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });
    _audioPlayer.durationStream.listen((dur) {
      if (mounted && dur != null) setState(() => _duration = dur);
    });
    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state.playing);
        if (state.processingState == ProcessingState.completed) {
          setState(() {
            _isPlaying = false;
            _position = Duration.zero;
          });
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.pause();
        }
      }
    });
  }

  /// تحميل صوت القسم
  Future<void> _loadSectionAudio(int section) async {
    try {
      setState(() {
        _audioLoaded = false;
        _audioError = false;
        _position = Duration.zero;
        _duration = Duration.zero;
      });

      await _audioPlayer.stop();
      await _audioPlayer.setAsset(_audioFiles[section]!);

      setState(() => _audioLoaded = true);
    } catch (e) {
      debugPrint('خطأ تحميل الصوت: $e');
      setState(() {
        _audioError = true;
        _audioLoaded = false;
      });
    }
  }

  void _start() {
    setState(() => _started = true);
    _loadSectionAudio(1);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        t.cancel();
        _submit();
      }
    });
  }

  void _togglePlay() async {
    if (!_audioLoaded) return;
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  void _seekTo(double value) {
    if (!_audioLoaded || _duration == Duration.zero) return;
    final pos = Duration(milliseconds: (value * _duration.inMilliseconds).toInt());
    _audioPlayer.seek(pos);
  }

  void _rewind10() {
    if (!_audioLoaded) return;
    final newPos = _position - const Duration(seconds: 10);
    _audioPlayer.seek(newPos < Duration.zero ? Duration.zero : newPos);
  }

  void _forward10() {
    if (!_audioLoaded) return;
    final newPos = _position + const Duration(seconds: 10);
    _audioPlayer.seek(newPos > _duration ? _duration : newPos);
  }

  void _answer(int qId, String ans) => setState(() => _answers[qId] = ans);

  void _submit() {
    _timer?.cancel();
    _audioPlayer.stop();

    int correct = 0;
    for (final q in ieltsListeningQuestions) {
      final ua = _answers[q.id];
      if (ua == null) continue;
      if (q.type == 'fill_blank') {
        if (ua.trim().toLowerCase() == q.correctAnswer.trim().toLowerCase()) correct++;
      } else if (q.type == 'mcq') {
        if (ua == q.correctAnswer) correct++;
      } else {
        if (ua == q.correctAnswer) correct++;
      }
    }

    GameService().addXP(correct * 5);
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ExamResultScreen(
        title: 'IELTS Listening Test',
        score: correct,
        total: 60,
        timeSpent: 1800 - _timeLeft,
        examType: 'ielts_listening',
      ),
    ));
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  String _fmtDur(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  List<IeltsListeningQuestion> get _sectionQ =>
      ieltsListeningQuestions.where((q) => q.section == _currentSection).toList();

  int get _answered => _answers.length;

  String _sectionTitle(int s) =>
      ['', 'محادثة يومية', 'جولة جامعية', 'نقاش أكاديمي', 'محاضرة'][s];

  String _sectionDesc(int s) => [
    '',
    'Everyday Conversation — Library Registration',
    'Monologue — University Campus Tour',
    'Academic Discussion — Research Project',
    'Academic Lecture — Psychology of Decision-Making',
  ][s];

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    _tabController.dispose();
    for (final c in _fillControllers.values) c.dispose();
    super.dispose();
  }

  // ═══════════════════════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    if (!_started) return _buildStart();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: _exitDialog,
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined,
                size: 18, color: _timeLeft < 300 ? _red : Colors.white70),
            const SizedBox(width: 6),
            Text(_fmt(_timeLeft),
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _timeLeft < 300 ? _red : Colors.white)),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$_answered/60',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600, color: _green)),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: _green,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white38,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'القسم 1'),
            Tab(text: 'القسم 2'),
            Tab(text: 'القسم 3'),
            Tab(text: 'القسم 4'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildAudioPlayer(),

          Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: _green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_sectionTitle(_currentSection),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        Text(_sectionDesc(_currentSection),
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.4))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: _sectionQ.length,
              itemBuilder: (_, i) => _qCard(_sectionQ[i]),
            ),
          ),

          Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('تسليم الاختبار ($_answered/60)',
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // AUDIO PLAYER
  // ═══════════════════════════════════════════════════════════

  Widget _buildAudioPlayer() {
    final progress = (_duration.inMilliseconds > 0)
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Rewind 10s
              GestureDetector(
                onTap: _rewind10,
                child: Icon(Icons.replay_10_rounded,
                    color: _audioLoaded
                        ? Colors.white70
                        : Colors.white.withValues(alpha: 0.15),
                    size: 26),
              ),
              const SizedBox(width: 12),

              // Play / Pause
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: _audioLoaded
                        ? const LinearGradient(colors: [_green, Color(0xFF34D399)])
                        : LinearGradient(colors: [
                      _green.withValues(alpha: 0.3),
                      const Color(0xFF34D399).withValues(alpha: 0.3),
                    ]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _audioError
                      ? const Icon(Icons.error_outline, color: Colors.white, size: 26)
                      : !_audioLoaded
                      ? const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                      : Icon(
                      _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26),
                ),
              ),
              const SizedBox(width: 12),

              // Forward 10s
              GestureDetector(
                onTap: _forward10,
                child: Icon(Icons.forward_10_rounded,
                    color: _audioLoaded
                        ? Colors.white70
                        : Colors.white.withValues(alpha: 0.15),
                    size: 26),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _audioError
                          ? 'ملف الصوت غير موجود'
                          : 'Section $_currentSection Audio',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _audioError ? _red : Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    if (_audioError)
                      Text(
                        _audioFiles[_currentSection]!,
                        style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.25)),
                      ),
                  ],
                ),
              ),

              Icon(Icons.volume_up_rounded,
                  size: 20, color: Colors.white.withValues(alpha: 0.2)),
            ],
          ),

          const SizedBox(height: 10),

          // Seek bar
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: _green,
              inactiveTrackColor: _border,
              thumbColor: _green,
              overlayColor: _green.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: progress.clamp(0.0, 1.0),
              onChanged: _audioLoaded ? _seekTo : null,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmtDur(_position),
                    style: TextStyle(
                        fontSize: 11, color: Colors.white.withValues(alpha: 0.35))),
                Text(_fmtDur(_duration),
                    style: TextStyle(
                        fontSize: 11, color: Colors.white.withValues(alpha: 0.35))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // QUESTION CARD
  // ═══════════════════════════════════════════════════════════

  Widget _qCard(IeltsListeningQuestion q) {
    final ua = _answers[q.id];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: ua != null ? _green.withValues(alpha: 0.4) : _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _badge(_typeLabel(q.type), _typeColor(q.type)),
                if (q.audioHint != null) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.headphones, size: 14,
                      color: _green.withValues(alpha: 0.6)),
                ],
                const Spacer(),
                Text('Q${q.id}',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.3))),
              ],
            ),
            const SizedBox(height: 10),
            Text(q.questionText,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    height: 1.5)),
            const SizedBox(height: 10),

            if (q.type == 'mcq' || q.type == 'true_false_ng')
              ...q.options!.map((opt) {
                final key = q.type == 'mcq' ? opt.substring(0, 1) : opt;
                final sel = ua == key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _answer(q.id, key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: sel ? _green.withValues(alpha: 0.12) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: sel ? _green : _border, width: sel ? 2 : 1),
                      ),
                      child: Row(
                        children: [
                          Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                              size: 18, color: sel ? _green : Colors.white24),
                          const SizedBox(width: 8),
                          Expanded(child: Text(opt,
                              style: const TextStyle(fontSize: 13, color: Colors.white))),
                        ],
                      ),
                    ),
                  ),
                );
              }),

            if (q.type == 'fill_blank')
              TextField(
                controller: _fillControllers[q.id],
                onChanged: (v) => _answer(q.id, v),
                textDirection: TextDirection.ltr,
                enableSuggestions: false,
                autocorrect: false,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'اكتب إجابتك...',
                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.25)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _border)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: _border)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _green)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6)),
    child: Text(text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
  );

  Color _typeColor(String t) {
    switch (t) {
      case 'true_false_ng': return _red;
      case 'mcq': return _blue;
      case 'fill_blank': return _green;
      default: return Colors.grey;
    }
  }

  String _typeLabel(String t) {
    switch (t) {
      case 'true_false_ng': return 'T / F / NG';
      case 'mcq': return 'MCQ';
      case 'fill_blank': return 'Fill Blank';
      default: return t;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // START SCREEN
  // ═══════════════════════════════════════════════════════════

  Widget _buildStart() {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
          backgroundColor: _bg, elevation: 0,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white70),
              onPressed: () => Navigator.of(context).pop())),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [_green, Color(0xFF047857)]),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(
                        color: _green.withValues(alpha: 0.4), blurRadius: 30)]),
                child: const Icon(Icons.headphones_rounded,
                    color: Colors.white, size: 52),
              ),
              const SizedBox(height: 28),
              const Text('IELTS Listening Test',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700,
                      color: Colors.white)),
              const SizedBox(height: 8),
              const Text('اختبار الاستماع',
                  style: TextStyle(fontSize: 18, color: _green,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: _card, borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border)),
                child: Column(children: [
                  _info(Icons.surround_sound_outlined, '4 أقسام صوتية'),
                  _info(Icons.help_outline, '60 سؤال'),
                  _info(Icons.timer_outlined, '30 دقيقة'),
                  _info(Icons.trending_up, 'صعوبة تصاعدية'),
                  Divider(color: _border),
                  _info(Icons.headphones, 'تأكد من وصل السماعات'),
                ]),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  onPressed: _start,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18))),
                  child: const Text('ابدأ الاختبار 🎧',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _info(IconData ic, String t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      Icon(ic, size: 20, color: _green),
      const SizedBox(width: 12),
      Text(t, style: const TextStyle(fontSize: 14, color: Colors.white)),
    ]),
  );

  // ═══════════════════════════════════════════════════════════
  // DIALOGS
  // ═══════════════════════════════════════════════════════════

  void _exitDialog() => _dialog('الخروج من الاختبار؟', 'سيتم فقدان جميع إجاباتك.', () {
    _timer?.cancel();
    _audioPlayer.stop();
    Navigator.of(context).pop();
  });

  void _submitDialog() => showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسليم الاختبار؟',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        content: Text('أجبت على $_answered من 60 سؤال.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('مراجعة', style: TextStyle(color: _green))),
          ElevatedButton(
            onPressed: () { Navigator.of(ctx).pop(); _submit(); },
            style: ElevatedButton.styleFrom(backgroundColor: _green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('تسليم',
                style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ],
      ),
    ),
  );

  void _dialog(String title, String msg, VoidCallback onExit) => showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        content: Text(msg,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('متابعة', style: TextStyle(color: _green))),
          TextButton(
              onPressed: () { Navigator.of(ctx).pop(); onExit(); },
              child: const Text('خروج', style: TextStyle(color: _red))),
        ],
      ),
    ),
  );
}
