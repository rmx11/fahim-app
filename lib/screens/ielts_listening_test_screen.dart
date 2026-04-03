import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';
import '../l10n/app_localizations.dart';
import '../data/ielts_data.dart';
import '../services/game_service.dart';
import 'exam_result_screen.dart';

class IeltsListeningTestScreen extends StatefulWidget {
  const IeltsListeningTestScreen({super.key});
  @override
  State<IeltsListeningTestScreen> createState() =>
      _IeltsListeningTestScreenState();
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
  int _currentSection = 1, _timeLeft = 1800;
  Timer? _timer;
  final Map<int, String> _answers = {};
  final Map<int, TextEditingController> _fillControllers = {};
  late TabController _tabController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false, _audioLoaded = false, _audioError = false;
  Duration _position = Duration.zero, _duration = Duration.zero;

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
        _loadAudio(_tabController.index + 1);
      }
    });
    for (final q in ieltsListeningQuestions) {
      if (q.type == 'fill_blank')
        _fillControllers[q.id] = TextEditingController();
    }
    _audioPlayer.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _audioPlayer.durationStream.listen((d) {
      if (mounted && d != null) setState(() => _duration = d);
    });
    _audioPlayer.playerStateStream.listen((s) {
      if (mounted) {
        setState(() => _isPlaying = s.playing);
        if (s.processingState == ProcessingState.completed) {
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

  Future<void> _loadAudio(int section) async {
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
    } catch (_) {
      setState(() {
        _audioError = true;
        _audioLoaded = false;
      });
    }
  }

  void _start() {
    setState(() => _started = true);
    _loadAudio(1);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0)
        setState(() => _timeLeft--);
      else {
        t.cancel();
        _submit();
      }
    });
  }

  void _togglePlay() async {
    if (!_audioLoaded) return;
    _isPlaying ? await _audioPlayer.pause() : await _audioPlayer.play();
  }

  void _seekTo(double v) {
    if (!_audioLoaded || _duration == Duration.zero) return;
    _audioPlayer.seek(
      Duration(milliseconds: (v * _duration.inMilliseconds).toInt()),
    );
  }

  void _rewind10() {
    if (!_audioLoaded) return;
    final p = _position - const Duration(seconds: 10);
    _audioPlayer.seek(p < Duration.zero ? Duration.zero : p);
  }

  void _forward10() {
    if (!_audioLoaded) return;
    final p = _position + const Duration(seconds: 10);
    _audioPlayer.seek(p > _duration ? _duration : p);
  }

  void _answer(int id, String a) => setState(() => _answers[id] = a);

  void _submit() {
    _timer?.cancel();
    _audioPlayer.stop();
    int correct = 0;
    for (final q in ieltsListeningQuestions) {
      final a = _answers[q.id];
      if (a == null) continue;
      if (q.type == 'fill_blank') {
        if (a.trim().toLowerCase() == q.correctAnswer.trim().toLowerCase())
          correct++;
      } else {
        if (a == q.correctAnswer) correct++;
      }
    }
    GameService().addXP(correct * 5);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExamResultScreen(
          title: 'IELTS Listening Test',
          score: correct,
          total: 60,
          timeSpent: 1800 - _timeLeft,
          examType: 'ielts_listening',
        ),
      ),
    );
  }

  String _fmt(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
  String _fmtDur(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
  List<IeltsListeningQuestion> get _sectionQ => ieltsListeningQuestions
      .where((q) => q.section == _currentSection)
      .toList();
  int get _answered => _answers.length;

  String _sectionTitle(int s, AppLocalizations t) => [
    '',
    t.dailyConversation,
    t.campusTour,
    t.academicDiscussion,
    t.lecture,
  ][s];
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

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    if (!_started) return _buildStart(t);
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white70),
          onPressed: () => _exitDialog(t),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 18,
              color: _timeLeft < 300 ? _red : Colors.white70,
            ),
            const SizedBox(width: 6),
            Text(
              _fmt(_timeLeft),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _timeLeft < 300 ? _red : Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_answered/60',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _green,
                  ),
                ),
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
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          tabs: List.generate(4, (i) => Tab(text: '${t.section} ${i + 1}')),
        ),
      ),
      body: Column(
        children: [
          _buildAudioPlayer(t),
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
                        Text(
                          _sectionTitle(_currentSection, t),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _sectionDesc(_currentSection),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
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
              itemBuilder: (_, i) => _qCard(_sectionQ[i], t),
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
                  onPressed: () => _submitDialog(t),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    '${t.submitExam} ($_answered/60)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioPlayer(AppLocalizations t) {
    final progress = _duration.inMilliseconds > 0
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
              GestureDetector(
                onTap: _rewind10,
                child: Icon(
                  Icons.replay_10_rounded,
                  color: _audioLoaded
                      ? Colors.white70
                      : Colors.white.withValues(alpha: 0.15),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: _audioLoaded
                        ? const LinearGradient(
                            colors: [_green, Color(0xFF34D399)],
                          )
                        : LinearGradient(
                            colors: [
                              _green.withValues(alpha: 0.3),
                              const Color(0xFF34D399).withValues(alpha: 0.3),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _audioError
                      ? const Icon(
                          Icons.error_outline,
                          color: Colors.white,
                          size: 26,
                        )
                      : !_audioLoaded
                      ? const SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _forward10,
                child: Icon(
                  Icons.forward_10_rounded,
                  color: _audioLoaded
                      ? Colors.white70
                      : Colors.white.withValues(alpha: 0.15),
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _audioError
                      ? t.audioNotFound
                      : 'Section $_currentSection Audio',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _audioError
                        ? _red
                        : Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Icon(
                Icons.volume_up_rounded,
                size: 20,
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                Text(
                  _fmtDur(_position),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                Text(
                  _fmtDur(_duration),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qCard(IeltsListeningQuestion q, AppLocalizations t) {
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
            color: ua != null ? _green.withValues(alpha: 0.4) : _border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _badge(_typeLabel(q.type), _typeColor(q.type)),
                if (q.audioHint != null) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.headphones,
                    size: 14,
                    color: _green.withValues(alpha: 0.6),
                  ),
                ],
                const Spacer(),
                Text(
                  'Q${q.id}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              q.questionText,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.5,
              ),
            ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: sel
                            ? _green.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? _green : _border,
                          width: sel ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            sel
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: sel ? _green : Colors.white24,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              opt,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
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
                  hintText: t.writeYourAnswer,
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: _border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _green),
                  ),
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
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
    ),
  );
  Color _typeColor(String t) {
    switch (t) {
      case 'true_false_ng':
        return _red;
      case 'mcq':
        return _blue;
      case 'fill_blank':
        return _green;
      default:
        return Colors.grey;
    }
  }

  String _typeLabel(String t) {
    switch (t) {
      case 'true_false_ng':
        return 'T / F / NG';
      case 'mcq':
        return 'MCQ';
      case 'fill_blank':
        return 'Fill Blank';
      default:
        return t;
    }
  }

  Widget _buildStart(AppLocalizations t) {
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
              children: [
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_green, Color(0xFF047857)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _green.withValues(alpha: 0.4),
                        blurRadius: 30,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.headphones_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'IELTS Listening Test',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  t.ieltsListening,
                  style: const TextStyle(
                    fontSize: 18,
                    color: _green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      _info(Icons.surround_sound_outlined, t.audioSections),
                      _info(Icons.help_outline, t.sixtyQuestions),
                      _info(Icons.timer_outlined, t.thirtyMinutes),
                      _info(Icons.trending_up, t.progressiveDifficulty),
                      Divider(color: _border),
                      _info(Icons.headphones, t.connectHeadphones),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _start,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      t.startTestHeadphones,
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

  Widget _info(IconData ic, String txt) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(ic, size: 20, color: _green),
        const SizedBox(width: 12),
        Text(txt, style: const TextStyle(fontSize: 14, color: Colors.white)),
      ],
    ),
  );

  void _exitDialog(AppLocalizations t) =>
      _dialog(t.exitExam, t.loseAllAnswers, () {
        _timer?.cancel();
        _audioPlayer.stop();
        Navigator.of(context).pop();
      }, t);

  void _submitDialog(AppLocalizations t) => showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t.submitExamQ,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          t.answeredOf(_answered.toString(), '60'),
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.review, style: const TextStyle(color: _green)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _submit();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              t.submit,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _dialog(
    String title,
    String msg,
    VoidCallback onExit,
    AppLocalizations t,
  ) => showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: _card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        content: Text(
          msg,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.continueBtn, style: const TextStyle(color: _green)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              onExit();
            },
            child: Text(t.leave, style: const TextStyle(color: _red)),
          ),
        ],
      ),
    ),
  );
}
